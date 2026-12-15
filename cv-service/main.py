# main.py — Luvia CV servisi (gerçek FashionCLIP + renk analizi)
from io import BytesIO

import requests
import torch
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from PIL import Image, ImageOps
from transformers import CLIPModel, CLIPProcessor
import uuid
import firebase_admin
from transformers import SegformerImageProcessor, AutoModelForSemanticSegmentation
import torch.nn.functional as F
import numpy as np
from concurrent.futures import ThreadPoolExecutor
import time
from scipy import ndimage
from firebase_admin import credentials, storage
from rembg import remove
from PIL import Image, ImageFilter

app = FastAPI(title="Luvia CV Service")
SEG_MODEL_ID = "mattmdjaga/segformer_b2_clothes"
MODEL_ID = "patrickjohncyh/fashion-clip"
TEMPLATE = "a photo of {}"
LOW_CONF = 0.45
CLOSE_GAP = 0.15

# ── Model bir kez yüklenir (servis açılışında, her istekte değil) ──
print("[i] FashionCLIP yükleniyor...")
_model = CLIPModel.from_pretrained(MODEL_ID)
_processor = CLIPProcessor.from_pretrained(MODEL_ID)
_model.eval()
print("[i] Model hazır.")

print("[i] Segmentasyon modeli yükleniyor...")
_seg_model = AutoModelForSemanticSegmentation.from_pretrained(SEG_MODEL_ID)
_seg_processor = SegformerImageProcessor.from_pretrained(SEG_MODEL_ID)
_seg_model.eval()
print("[i] Segmentasyon modeli hazır.")

# seg sınıf id -> (görünen ad, alt-kategori sözlüğü | None, tür)
SEG_PLAN = {
    4:  ("Upper", None, "clothing"),
    6:  ("Lower", None, "clothing"),
    5:  ("Skirt", None, "clothing"),
    7:  ("Dress", None, "clothing"),
    1:  ("Hat",   None, "accessory"),
    16: ("Bag",   None, "accessory"),
}
SHOE_IDS = (9, 10)
MIN_PART_FRAC = 0.003

# ── Firebase Admin başlat (bir kez) ──
BUCKET_NAME = "kombinv1.firebasestorage.app"   # kendi bucket'ın
_cred = credentials.Certificate("firebase-key.json")
firebase_admin.initialize_app(_cred, {"storageBucket": BUCKET_NAME})
_bucket = storage.bucket()
print("[i] Firebase Storage bağlı.")

# ── Etiketler: prompt -> .NET ENUM İSMİ (birebir eşleşmeli!) ──
# Her kategori için birkaç tarif; skorları ortalanır (classify).
# Dikkat: İngilizcede "long-sleeve shirt" her uzun kollu üstü kapsar. Tek tarif o olunca
# kazak ve sweatshirt'ler "Shirt" (uygulamada "Gömlek") çıkıyordu. Gömlek artık
# yakalı/düğmeli olarak tarif ediliyor, sweatshirt kazağa, sadece kapüşonlu Hoodie'ye gidiyor.
CATEGORY_PROMPTS = {
    "TShirt":     ["a t-shirt", "a short-sleeve t-shirt", "a short-sleeve polo shirt"],
    "Shirt":      ["a button-up shirt with a collar", "a button-down dress shirt", "a woven collared shirt"],
    "Sweater":    ["a sweater", "a knit sweater or jumper", "a crewneck sweatshirt",
                   "a long-sleeve knit top", "a turtleneck or half-zip sweater"],
    "Hoodie":     ["a hoodie with a hood", "a hooded sweatshirt"],
    "Cardigan":   ["a cardigan", "an open-front knit cardigan with buttons"],
    "Jacket":     ["a jacket", "a zip-up jacket"],
    "Coat":       ["a coat", "a long winter coat"],
    "Blazer":     ["a blazer", "a tailored suit jacket"],
    "Jeans":      ["jeans", "denim jeans"],
    "Pants":      ["trousers or pants", "chino pants", "tailored trousers"],
    "Shorts":     ["shorts"],
    "Skirt":      ["a skirt"],
    "Dress":      ["a dress"],
    "Sweatpants": ["sweatpants", "jogger sweatpants with an elastic waist"],
    "Sneakers":   ["a pair of sneakers", "sneakers"],
    "Boots":      ["a pair of boots", "ankle boots", "leather boots"],
    "Heels":      ["a pair of high heels"],
    "Sandals":    ["a pair of sandals", "flip-flops or slippers"],
    "Hat":        ["a hat or cap"],
    "Bag":        ["a bag or handbag", "a backpack"],
    "Necklace":   ["a necklace", "a chain necklace"],
    "Earrings":   ["a pair of small earrings", "earrings jewelry"],
    "Ring":       ["a ring"],
    "Bracelet":   ["a bracelet"],
    "Watch":      ["a wristwatch"],
    "Brooch":     ["a brooch"],
}
CATEGORY = {p: label for label, ps in CATEGORY_PROMPTS.items() for p in ps}
STYLE = {
    "a casual everyday clothing item": "Casual", "a streetwear fashion item": "Streetwear",
    "a classic elegant clothing item": "Classic", "an athletic sporty clothing item": "Sporty",
    "a minimalist clean clothing item": "Minimal", "a bohemian style clothing item": "Bohemian",
}
FORMALITY = {
    "loungewear worn at home": "Loungewear", "casual everyday clothing": "Casual",
    "smart casual clothing": "SmartCasual", "business formal clothing": "Business",
    "elegant formal evening wear": "Formal",
}
SEASON = {
    "lightweight clothing for hot summer weather": "Summer",
    "warm heavy clothing for cold winter weather": "Winter",
    "mid-season clothing for mild weather": "MidSeason",
}
# Kategoriye göre mevsim: tek değer sabittir, küme ise CLIP sadece onların arasından seçer.
# (Eskiden CLIP üç seçenekten serbest seçiyordu; trençkota "yaz" diyebiliyordu.)
SEASON_BY_CATEGORY = {
    "TShirt": "Summer", "Shorts": "Summer", "Sandals": "Summer",
    "Boots": "Winter",
    "Jeans": "AllSeason", "Pants": "AllSeason", "Skirt": "AllSeason", "Sweatpants": "AllSeason",
    "Sneakers": "AllSeason", "Heels": "AllSeason",
    "Coat": {"Winter", "MidSeason"}, "Jacket": {"Winter", "MidSeason"},
    "Sweater": {"Winter", "MidSeason"}, "Hoodie": {"Winter", "MidSeason"}, "Cardigan": {"Winter", "MidSeason"},
    # Gömlek/blazer: kumaşa göre (keten -> yaz), describe() içinde
    "Dress": {"Summer", "MidSeason", "Winter"},
}
# Takının rengi pikselden değil malzemesinden: ince zincirde kesilen alan çoğunlukla zemin olur
JEWELRY_COLOR = {"Gold": "Yellow", "Silver": "Gray", "RoseGold": "Pink", "Pearl": "White"}
PATTERN = {
    "solid color clothing with no pattern": "Solid", "striped clothing": "Striped",
    "plaid or checkered clothing": "Plaid", "floral patterned clothing": "Floral",
    "clothing with a graphic print": "Graphic",
}
MATERIAL = {
    "denim clothing": "Denim", "leather clothing": "Leather",
    "knitted wool clothing": "KnitWool", "cotton clothing": "Cotton", "linen clothing": "Linen",
}
FIT = {
    "slim fit tight clothing": "Slim", "regular fit clothing": "Regular",
    "oversized loose baggy clothing": "Oversized",
}
JEWELRY_TYPE = {
    "a pendant necklace": "Pendant", "a chain necklace": "Chain", "a choker necklace": "Choker",
    "hoop earrings": "Hoop", "stud earrings": "Stud", "a bangle bracelet": "Bangle", "a cuff bracelet": "Cuff",
}
JEWELRY_MATERIAL = {
    "gold jewelry": "Gold", "silver jewelry": "Silver", "rose gold jewelry": "RoseGold",
    "pearl jewelry": "Pearl", "gemstone jewelry": "Gemstone", "beaded jewelry": "Beaded",
}

PART_ATTRS = {
    "clothing": [("Style", STYLE), ("Formality", FORMALITY), ("Season", SEASON),
                 ("Pattern", PATTERN), ("Material", MATERIAL), ("Fit", FIT)],
    "shoes":    [("Style", STYLE), ("Season", SEASON), ("Material", MATERIAL)],
    "accessory":[("Style", STYLE), ("Material", MATERIAL)],
    "jewelry":  [("JewelryType", JEWELRY_TYPE), ("JewelryMaterial", JEWELRY_MATERIAL), ("Style", STYLE)],
}
SHOE_LABELS = {"Sneakers", "Boots", "Heels", "Sandals"}
ACCESSORY_LABELS = {"Hat", "Bag"}
JEWELRY_LABELS = {"Necklace", "Earrings", "Ring", "Bracelet", "Watch", "Brooch"}
# Üst giyimin katmanlı olup olmadığını tespit (sadece clothing/üst için sorulur)
LAYERING = {
    "a jacket or cardigan worn over another top": "layered",
    "a single top worn alone": "single",
}

def kind_for(cat):
    if cat in SHOE_LABELS: return "shoes"
    if cat in JEWELRY_LABELS: return "jewelry"
    if cat in ACCESSORY_LABELS: return "accessory"
    return "clothing"


# ── İstek/yanıt sözleşmesi ──
class AnalyzeRequest(BaseModel):
    imageUrl: str


class AnalyzeResponse(BaseModel):
    category: str
    color: str
    processedImageUrl: str | None = None
    isLayered: bool = False  
    style: str | None = None
    formality: str | None = None
    season: str | None = None
    pattern: str | None = None
    material: str | None = None
    fit: str | None = None
    jewelryType: str | None = None
    jewelryMaterial: str | None = None
    lowConfidenceFields: list[str] = []


def download_image(url: str) -> Image.Image:
    try:
        resp = requests.get(url, timeout=15)
        resp.raise_for_status()
        img = Image.open(BytesIO(resp.content))
        img = ImageOps.exif_transpose(img)
        return img.convert("RGB")
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Görüntü indirilemedi: {e}")


def classify(img, prompt_to_label, extra_img=None, allowed=None):
    """Bir attribute grubunu sınıflandır: (en iyi etiket, olasılık, kararsız_mı).
    extra_img verilirse iki görselin olasılıkları ortalanır (kesilmiş + orijinal foto).
    allowed verilirse sadece o etiketler arasından seçilir."""
    if allowed is not None:
        prompt_to_label = {p: l for p, l in prompt_to_label.items() if l in allowed}
    prompts = [TEMPLATE.format(p) for p in prompt_to_label]
    images = [img] if extra_img is None else [img, extra_img]
    inputs = _processor(text=prompts, images=images, return_tensors="pt", padding=True)
    with torch.no_grad():
        logits = _model(**inputs).logits_per_image          # (görsel, tarif)
    # Her etiket en iyi eşleşen tarifiyle temsil edilir (zayıf bir tarif etiketi aşağı çekmesin)
    labels = list(dict.fromkeys(prompt_to_label.values()))
    owner = torch.tensor([labels.index(l) for l in prompt_to_label.values()])
    per_label = torch.stack([logits[:, owner == i].max(dim=1).values for i in range(len(labels))], dim=1)
    probs = per_label.softmax(dim=1).mean(dim=0).tolist()
    ranked = sorted(zip(labels, probs), key=lambda x: -x[1])
    (l1, p1), (_, p2) = ranked[0], ranked[1]
    low = p1 < LOW_CONF or (p1 - p2) < CLOSE_GAP
    return l1, p1, low


@app.get("/health")
def health():
    return {"status": "ok"}

def remove_background(img: Image.Image) -> Image.Image:
    """Arka planı siler, RGBA (şeffaf) döndürür."""
    return remove(img).convert("RGBA")


def upload_to_storage(img: Image.Image) -> str:
    """İşlenmiş görüntüyü Firebase Storage'a yükler, erişilebilir URL döndürür."""
    buffer = BytesIO()
    img.save(buffer, format="PNG")
    buffer.seek(0)

    blob = _bucket.blob(f"processed/{uuid.uuid4()}.png")
    blob.upload_from_file(buffer, content_type="image/png")

    # make_public yerine imzalı URL (uniform bucket access ile de çalışır)
    from datetime import timedelta
    url = blob.generate_signed_url(expiration=timedelta(days=365), method="GET")
    return url

@app.post("/analyze", response_model=AnalyzeResponse)
def analyze(req: AnalyzeRequest):
    img = download_image(req.imageUrl)

    # 1) Arka planı sil (Cutout oluştur)
    try:
        print(">>> Arka plan siliniyor...")
        cutout = remove_background(img)
    except Exception as e:
        print(f">>> Arka plan silme hatası: {e}")
        cutout = img.convert("RGBA")

    # 2) Kategori, renk ve öznitelikler
    result = describe(cutout, original=img, context_img=img)

    # 3) Storage'a yükle
    try:
        print(">>> Storage'a yükleniyor...")
        result["processedImageUrl"] = upload_to_storage(cutout)
        print(f">>> Yüklendi: {result['processedImageUrl']}")
    except Exception as e:
        print(f">>> HATA: {e}")
        result["processedImageUrl"] = None

    return AnalyzeResponse(**result)

def segment(img):
    inputs = _seg_processor(images=img, return_tensors="pt")
    with torch.no_grad():
        logits = _seg_model(**inputs).logits
    up = F.interpolate(logits, size=(img.height, img.width), mode="bilinear", align_corners=False)
    return up.argmax(dim=1)[0].cpu().numpy()


def cutout_from_mask(img: Image.Image, mask: np.ndarray, pad: int = 6):
    """Segmentasyon maskesine göre kıyafeti kesip şeffaf RGBA döndürür."""
    # 1. Maske boyutunu orijinal görselin boyutuna eşitle (Güvenlik adımı)
    if mask.shape != (img.height, img.width):
        mask_img = Image.fromarray(mask.astype("uint8") * 255, mode="L")
        mask_img = mask_img.resize(img.size, resample=Image.NEAREST)
        mask = np.array(mask_img) > 128

    ys, xs = np.where(mask)
    if len(ys) == 0:
        return None

    h, w = mask.shape
    y0 = max(0, int(ys.min()) - pad)
    y1 = min(h, int(ys.max()) + 1 + pad)
    x0 = max(0, int(xs.min()) - pad)
    x1 = min(w, int(xs.max()) + 1 + pad)

    rgba = img.convert("RGBA")
    
    # Maskeyi Alpha kanalına dönüştür ve hafif yumuşat
    alpha = Image.fromarray((mask.astype("uint8") * 255), mode="L")
    alpha = alpha.filter(ImageFilter.GaussianBlur(0.8))
    rgba.putalpha(alpha)

    # Sadece kıyafetin olduğu alana crop uygula
    return rgba.crop((x0, y0, x1, y1))


def describe(cutout, original=None, bg_mask=None, context_img=None):
    """Kesilmiş parçanın kategori, renk ve özniteliklerini çıkarır (yükleme yapmaz).
    original + bg_mask: ışık rengini zeminden düzeltmek için.
    context_img: kategoriyi kesilmiş görselle birlikte değerlendirilecek orijinal foto
                 (ince takılar arka plan silinince kayboluyor)."""
    white = Image.new("RGB", cutout.size, (255, 255, 255))
    white.paste(cutout, mask=cutout.split()[-1])

    category, _, cat_low = classify(white, CATEGORY, extra_img=context_img)
    kind = kind_for(category)
    result = {"category": category, "color": dominant_color_masked(cutout, original, bg_mask)}

    OUTERWEAR = {"Jacket", "Coat", "Cardigan", "Blazer"}
    if category in OUTERWEAR:
        result["isLayered"] = detect_layering(white)

    low_fields = ["Category"] if cat_low else []
    season_rule = SEASON_BY_CATEGORY.get(category)
    for field, group in PART_ATTRS[kind]:
        if field == "Season" and isinstance(season_rule, str):
            result["season"] = season_rule
            continue
        allowed = season_rule if field == "Season" else None
        label, _, low = classify(white, group, extra_img=context_img, allowed=allowed)
        key = field[0].lower() + field[1:]
        result[key] = label
        if low:
            low_fields.append(field)

    if category in ("Shirt", "Blazer"):
        result["season"] = "Summer" if result.get("material") == "Linen" else "MidSeason"

    if kind == "jewelry" and result.get("jewelryMaterial") in JEWELRY_COLOR:
        result["color"] = JEWELRY_COLOR[result["jewelryMaterial"]]

    result["lowConfidenceFields"] = low_fields
    return result


def analyze_part_image(cutout, original, bg_mask):
    """Boydan fotodaki bir parçayı analiz eder. YÜKLEME YAPMAZ — cutout'u da döndürür (sonra paralel yüklenir)."""
    result = describe(cutout, original, bg_mask)
    result["processedImageUrl"] = None  # yükleme sonra paralel yapılacak
    return result, cutout

from skimage.color import rgb2lab


def _kmeans(x, k, iters=12, seed=0):
    rng = np.random.default_rng(seed)
    c = x[rng.choice(len(x), k, replace=False)]
    for _ in range(iters):
        d = ((x[:, None, :] - c[None]) ** 2).sum(-1)
        lab = d.argmin(1)
        for j in range(k):
            if (lab == j).any():
                c[j] = x[lab == j].mean(0)
    return lab

def _dominant_lab(cutout, original=None, cast=True, bg_mask=None):
    """Kıyafetin baskın rengini Lab olarak döndürür (+ arka plan ışık kayması düzeltmesi)."""
    arr = np.asarray(cutout.convert("RGBA"))
    alpha = arr[..., 3]
    mask = ndimage.binary_erosion(alpha > 200, iterations=3)
    if mask.sum() < 200:
        mask = alpha > 128
    rgb = arr[..., :3][mask]
    if len(rgb) < 20:   # neredeyse boş kesim
        return np.array([50.0, 0.0, 0.0]), np.zeros(2), 1.0, None
    rng = np.random.default_rng(0)
    if len(rgb) > 30000:
        rgb = rgb[rng.choice(len(rgb), 30000, replace=False)]
    lab = rgb2lab(rgb[None].astype(np.float64) / 255.0)[0]
    shift = np.zeros(2); bgL = None
    if cast and original is not None:
        bgm = bg_mask if bg_mask is not None else ndimage.binary_dilation(alpha > 20, iterations=12) == 0
        bg = np.asarray(original.convert("RGB"))[bgm]
        if len(bg) > 2000:
            bg = bg[rng.choice(len(bg), min(len(bg), 20000), replace=False)]
            bl = rgb2lab(bg[None].astype(np.float64) / 255.0)[0]
            ab = np.median(bl[:, 1:], 0); c = float(np.hypot(*ab))
            w = float(np.clip((22 - c) / 10, 0, 1))   # renkli zeminde (parke vb.) düzeltme yapma
            shift = ab * w
            bgL = float(np.median(bl[:, 0]))
    # Işık kayması parlaklıkla orantılıdır: koyu kumaşta daha az düzelt
    if shift.any():
        lab[:, 1:] -= shift[None] * np.clip(lab[:, :1] / max(bgL, 30), 0, 1)
    x = lab * np.array([0.5, 1, 1])               # gölge farkını (L) daha az önemse
    k = 4 if len(x) > 400 else 2
    cl = _kmeans(x, k)
    sizes = np.bincount(cl, minlength=k)
    best = sizes.argmax()
    rep = np.median(lab[cl == best], 0)
    return rep, shift, sizes.max() / sizes.sum(), bgL


def color_name_lab(lab, bgL=None):
    """Lab -> ColorName. Ton açısı (h), doygunluk (C) ve açıklık (L) ile."""
    L, a, b = (float(v) for v in lab)
    C = float(np.hypot(a, b)); h = float(np.degrees(np.arctan2(b, a)) % 360)
    blue = 215 <= h < 300; green = 100 <= h < 185; warm = 20 <= h < 100
    red = h >= 345 or h < 37
    # Çok koyu: siyah, lacivert, koyu yeşil, koyu kahve, bordo
    if L < 12:
        # Bu kadar koyuda renkli ışık (gün batımı, sarı lamba) siyahı kahve gösterir
        return "Navy" if blue and C >= 8 else "Black"
    if L < 22:
        if blue and C >= 5: return "Navy"
        if 100 <= h < 215 and C >= 6: return "Green"
        if red and C >= 12: return "Burgundy"
        if warm and C >= 7: return "Brown"
        if 300 <= h < 345 and C >= 10: return "Purple"
        return "Black"
    # Renksiz / çok soluk (sıcak ışıkta beyaz hafif sarı görünür)
    if C < 6 or (C < 9 and 20 <= h < 115 and L > 62):
        if L >= 72 or (L >= 55 and bgL is not None and L >= bgL - 8):
            return "Cream" if (L >= 85 and C >= 6.5) else "White"
        return "Gray" if L >= 30 else "Black"
    if blue:
        if L < 20 or (L < 27 and C < 10): return "Navy"
        if h < 232 and C >= 15: return "Turquoise"
        return "Blue"
    if 185 <= h < 215:
        if C >= 20: return "Turquoise"
        return "Blue" if h >= 200 and L > 55 else "Green"
    if green:
        if h < 115 and L >= 55 and C >= 30: return "Yellow"
        return "Green"
    if 300 <= h < 335:
        return "Purple"
    if red or 335 <= h < 345:
        if L < 42 and (h < 30 or h >= 345): return "Burgundy"
        if C >= 45:
            return "Pink" if (L >= 50 and (h < 25 or h >= 335)) else "Red"
        if L >= 55: return "Pink"
        return "Burgundy" if L < 45 else ("Pink" if h >= 335 or h < 15 else "Red")
    # 37..100: kahve, bej, krem, haki, turuncu, sarı
    if h >= 78 and C >= 35 and L >= 55: return "Yellow"
    if h < 72 and C >= 40 and L >= 45: return "Orange"
    if h >= 90 and C >= 10 and L < 80: return "Khaki"
    if L >= 50 and C < 40:
        if L >= 82 and C < 16: return "Cream"
        return "Beige"
    if h >= 85 and C < 30: return "Khaki"
    if L < 55: return "Brown"
    return "Yellow" if h >= 78 else "Orange"


def dominant_color_masked(img: Image.Image, original: Image.Image | None = None, bg_mask=None):
    """Kesilmiş parçanın baskın rengini .NET ColorName adına çevirir.
    Kumaştaki en büyük renk kümesinin ortancasını kullanır (eskiden en aydınlık
    yarının ortalaması alınıyordu; siyah/lacivert açılıp kahve/gri oluyordu)."""
    rep, _, _, bgL = _dominant_lab(img, original, cast=original is not None, bg_mask=bg_mask)
    return color_name_lab(rep, bgL)


class FullbodyResponse(BaseModel):
    items: list[AnalyzeResponse] = []


@app.post("/analyze-fullbody", response_model=FullbodyResponse)
def analyze_fullbody(req: AnalyzeRequest):
    t0 = time.time()
    img = download_image(req.imageUrl)
    t_download = time.time()

    seg = segment(img)
    bg_mask = seg == 0   # kişi dışındaki zemin: ışık rengini düzeltmek için
    min_px = int(MIN_PART_FRAC * seg.shape[0] * seg.shape[1])
    t_segment = time.time()

    # ── AŞAMA 1: Tüm parçaları SIRALI analiz et (yükleme yok), cutout'ları biriktir ──
    results = []   # (result_dict, cutout) listesi

    for cid, (label, _, kind) in SEG_PLAN.items():
        mask = (seg == cid)
        if mask.sum() < min_px:
            continue
        cutout = cutout_from_mask(img, mask)
        if cutout is None:
            continue
        print(f">>> Parça bulundu: {label}")
        results.append(analyze_part_image(cutout, img, bg_mask))

    shoe_mask = np.isin(seg, SHOE_IDS)
    if shoe_mask.sum() >= min_px:
        cutout = cutout_from_mask(img, shoe_mask)
        if cutout is not None:
            print(">>> Parça bulundu: Shoes")
            results.append(analyze_part_image(cutout, img, bg_mask))

    t_analyze = time.time()

    # ── AŞAMA 2: Tüm görselleri PARALEL yükle ──
    def upload_one(cutout):
        try:
            return upload_to_storage(cutout)
        except Exception as e:
            print(f">>> Parça yükleme hatası: {e}")
            return None

    cutouts = [c for (_, c) in results]
    with ThreadPoolExecutor(max_workers=8) as executor:
        urls = list(executor.map(upload_one, cutouts))

    # URL'leri sonuçlara yaz
    items = []
    for (result, _), url in zip(results, urls):
        result["processedImageUrl"] = url
        items.append(AnalyzeResponse(**result))

    t_upload = time.time()

    # ── ÖLÇÜM ──
    print(f">>> SÜRELER: indir={t_download-t0:.1f}s  segment={t_segment-t_download:.1f}s  "
          f"analiz={t_analyze-t_segment:.1f}s  yükle(paralel)={t_upload-t_analyze:.1f}s  "
          f"TOPLAM={t_upload-t0:.1f}s  ({len(items)} parça)")

    return FullbodyResponse(items=items)

def detect_layering(img) -> bool:
    """Üst giyim katmanlı mı (dışta ceket/hırka + altında başka üst)?"""
    label, p1, low = classify(img, LAYERING)
    # 'layered' belirgin şekilde öndeyse katmanlı say (kararsızsa güvenli tarafta: değil)
    return label == "layered" and not low

class DeleteImageRequest(BaseModel):
    imageUrl: str

@app.post("/delete-image")
def delete_image(req: DeleteImageRequest):
    """processed/ altındaki bir görseli Storage'dan siler."""
    try:
        # İmzalı URL'den blob yolunu çıkar: .../processed/<uuid>.png?...
        from urllib.parse import urlparse, unquote
        path = urlparse(req.imageUrl).path          # /kombinv1.../processed/xxx.png
        # bucket adından sonrasını al
        if "/processed/" in path:
            blob_path = "processed/" + path.split("/processed/")[1]
            blob = _bucket.blob(blob_path)
            blob.delete()
            print(f">>> Silindi: {blob_path}")
            return {"deleted": True}
        return {"deleted": False, "reason": "processed/ yolu bulunamadı"}
    except Exception as e:
        print(f">>> Görsel silme hatası: {e}")
        return {"deleted": False, "reason": str(e)}
