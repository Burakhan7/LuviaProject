// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingDay => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get guestMode =>
      'Misafir olarak geziyorsun. Hesap açarsan kıyafetlerin saklanır.';

  @override
  String guestItemsWarn(int count) {
    return '$count parçan var. Kaybolmamaları için hesap oluştur.';
  }

  @override
  String guestItemsCollected(int count) {
    return '$count parçan var. Kaybolmamaları için hesap oluştur.';
  }

  @override
  String get signUpOrLogin => 'Kaydol veya Giriş Yap';

  @override
  String get whatToWear => 'Bugün ne giysek?';

  @override
  String get recentlyAdded => 'Son Eklenenler';

  @override
  String todayWithCity(String city) {
    return 'Bugün · $city';
  }

  @override
  String get today => 'Bugün';

  @override
  String get weatherBasedSuggestion => 'Hava durumuna göre öneri';

  @override
  String get grantPermission => 'İzin Ver';

  @override
  String get locationServiceOff =>
      'Konum servisin kapalı. Aç, günün havasına göre kombin önerelim.';

  @override
  String get locationPermissionAsk =>
      'Konum izni ver, günün gidişatına göre sana kombin önerelim.';

  @override
  String get todayOutfit => 'Bugünün Kombini';

  @override
  String get todayOutfitDesc =>
      'Bugün için gardırobuna özel bir kombin hazırladık';

  @override
  String get seeTodayOutfit => 'Bugünün Kombinini Gör';

  @override
  String get addMoreClothes => 'Kombin oluşturmak için daha fazla kıyafet ekle';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get todayOutfitReady => 'Bugünün kombini hazır';

  @override
  String get boughtSomethingNew => 'Yeni bir şey mi aldın?';

  @override
  String get addToWardrobe => 'Dolabına ekle, kombinlerde çıksın';

  @override
  String get total => 'Toplam';

  @override
  String get upper => 'Üst';

  @override
  String get lower => 'Alt';

  @override
  String get shoes => 'Ayakkabı';

  @override
  String get noClothesYet => 'Henüz kıyafet eklemedin';

  @override
  String get kaydolVeyaGiris => 'Kaydol veya giriş yap';

  @override
  String get bugunNeGiysek => 'Bugün ne giysek?';

  @override
  String get sonEklenenler => 'Son eklenenler';

  @override
  String get havaDurumunaGore => 'Havaya göre öneri';

  @override
  String get izinVer => 'İzin ver';

  @override
  String get bugununKombini => 'Bugünün kombini';

  @override
  String get bugunIcinGardirobuna =>
      'Bugün için gardırobuna özel bir kombin hazırladık';

  @override
  String get bugununKombininiGor => 'Kombini göster';

  @override
  String get kombinOlusturmakIcin =>
      'Kombin oluşturmak için daha fazla kıyafet ekle';

  @override
  String get bugununKombiniHazir => 'Bugünün kombini hazır';

  @override
  String get yeniBirSey => 'Yeni bir şey mi aldın?';

  @override
  String get dolabinaEkleKombinlerde => 'Dolabına ekle, kombinlerde çıksın';

  @override
  String get henuzKiyafetEklemedin => 'Henüz kıyafet eklemedin';

  @override
  String get birKiyafeteCift =>
      'Bir kıyafete çift dokunarak kombin önerilerine dahil/hariç edebilirsin ✨';

  @override
  String get silmekIcinKiyafete => 'Silmek için kıyafete uzun bas 🗑️';

  @override
  String get cokFazlaFotograf => 'Çok fazla fotoğraf';

  @override
  String get duzenle => 'Düzenle';

  @override
  String get stilKumasKalip =>
      'Stil, kumaş, kalıp, desen... senin için ayarlandı.';

  @override
  String get guncellendi => 'Güncellendi';

  @override
  String get gardirobum => 'Gardırobum';

  @override
  String get gardirobunBos => 'Gardırobun boş';

  @override
  String get ilkKiyafetiniEkle =>
      'Bir kıyafetinin ya da üzerindekilerin fotoğrafını çek, arka planı biz temizleyelim.';

  @override
  String get fotografEkle => 'Fotoğraf ekle';

  @override
  String get musaitDegil => 'Kombinlerde yok';

  @override
  String get buBaglamIcin =>
      'Bu seçimler için önerilerimiz bu kadar. Başka bir ortam ya da mevsim dene.';

  @override
  String get konumIzni => 'Konum izni';

  @override
  String get ayarlariAc => 'Ayarları aç';

  @override
  String get kombinOner => 'Kombin öner';

  @override
  String get kombininHazirOlsun => 'Kombinin hazır olsun';

  @override
  String get buBaglamaUygun => 'Bu seçimlere uygun kombin bulamadık.';

  @override
  String get degerlendirmeIcinEn =>
      'Değerlendirme için en az 2 parça seçili olmalı.';

  @override
  String get kombinStudyosu => 'Kombin stüdyosu';

  @override
  String get degerlendir => 'Değerlendir';

  @override
  String get buKategorideParca => 'Bu kategoride parça yok';

  @override
  String get cikisYap => 'Çıkış yap';

  @override
  String get hesabindanCikmakIstedigine =>
      'Hesabından çıkmak istediğine emin misin?';

  @override
  String get vazgec => 'Vazgeç';

  @override
  String get hesabimiSil => 'Hesabımı sil';

  @override
  String get hesabinVeTum =>
      'Hesabın ve tüm kıyafetlerin kalıcı olarak silinecek. ';

  @override
  String get guvenlikIcinCikis =>
      'Güvenlik için çıkış yapıp tekrar giriş yaptıktan sonra hesabını silebilirsin.';

  @override
  String get gardirobun => 'Gardırobun';

  @override
  String get renkPaletin => 'Renklerin';

  @override
  String get dilLanguage => 'Dil';

  @override
  String get turkce => 'Türkçe';

  @override
  String get cikisYap2 => 'Çıkış yap';

  @override
  String get luviaV => 'Luvia v1.0';

  @override
  String get todayShort => 'Bugün';

  @override
  String get addSingleTitle => 'Tek parça';

  @override
  String get addSingleSubtitle => 'Bir kıyafetin fotoğrafı';

  @override
  String get captureOutfitTitle => 'Boydan';

  @override
  String get captureOutfitSubtitle => 'Üzerindekileri ayrı ayrı ekler';

  @override
  String get gallery => 'Galeri';

  @override
  String get cameraTutorial =>
      'Kıyafetlerini buradan ekle.\nTek seferde 3 boydan ya da 5 tek parça fotoğraf seçebilirsin.';

  @override
  String get capture => 'Çek';

  @override
  String get delete => 'Sil';

  @override
  String tooManyPhotosContent(int count) {
    return 'En fazla $count fotoğraf seçebilirsin. Lütfen tekrar seç.';
  }

  @override
  String get useWeather => 'Hava durumunu kullan';

  @override
  String get season => 'Mevsim';

  @override
  String get environment => 'Ortam';

  @override
  String get colorPreference => 'Renk';

  @override
  String get stylePreference => 'Stil';

  @override
  String get selectSeasonEnv =>
      'Mevsim ve ortamı seç,\ngardırobuna göre sana özel kombin oluşturalım.';

  @override
  String get hintColorHarmony => 'Renk uyumu';

  @override
  String get hintSeasonAppropriate => 'Mevsime uygun';

  @override
  String get hintPersonalized => 'Sana özel';

  @override
  String get seasonSummer => 'Yaz';

  @override
  String get seasonWinter => 'Kış';

  @override
  String get seasonMid => 'Ara mevsim';

  @override
  String get seasonAll => 'Tüm mevsimler';

  @override
  String get formalityHome => 'Ev';

  @override
  String get formalityCasual => 'Günlük';

  @override
  String get formalitySmart => 'Şık günlük';

  @override
  String get formalityBusiness => 'İş';

  @override
  String get formalityFormal => 'Resmi';

  @override
  String get styleSporty => 'Sportif';

  @override
  String get styleStreet => 'Sokak';

  @override
  String get styleClassic => 'Klasik';

  @override
  String get styleMinimal => 'Minimal';

  @override
  String get styleBohemian => 'Bohem';

  @override
  String get styleSurprise => 'Sürpriz';

  @override
  String get colorBlack => 'Siyah';

  @override
  String get colorWhite => 'Beyaz';

  @override
  String get colorGray => 'Gri';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorBurgundy => 'Bordo';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorNavy => 'Lacivert';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorPink => 'Pembe';

  @override
  String get colorBrown => 'Kahverengi';

  @override
  String get colorBeige => 'Bej';

  @override
  String get colorCream => 'Krem';

  @override
  String get colorKhaki => 'Haki';

  @override
  String get colorTurquoise => 'Turkuaz';

  @override
  String get createOutfit => 'Kombin oluştur';

  @override
  String get suggestAnother => 'Başka öner';

  @override
  String get ok => 'Tamam';

  @override
  String noItemInCategory(String slot) {
    return 'Bu kategoride parça yok: $slot';
  }

  @override
  String get filterAccessory => 'Aksesuar';

  @override
  String get filterJewelry => 'Takı';

  @override
  String get adviceNoLower =>
      'Alt giyimin yok. Pantolon ya da etek ekleyince kombin çeşitliliğin artar.';

  @override
  String get adviceMoreUpper =>
      'Daha fazla üst giyim eklersen kombin seçeneklerin katlanır.';

  @override
  String get filterDress => 'Elbise';

  @override
  String get adviceNoShoes =>
      'Ayakkabın yok. Bir çift ekle, kombinlerin tamamlansın.';

  @override
  String get adviceNoUpper =>
      'Hiç üst giyimin yok. Birkaç tişört ya da gömlek ekle, kombinler oluşsun.';

  @override
  String get adviceBalanced =>
      'Gardırobun dengeli. Farklı renkler eklersen seçeneklerin artar.';

  @override
  String get adviceEmpty =>
      'Gardırobun boş. Birkaç kıyafet ekleyince kombin önerebiliriz.';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navWardrobe => 'Gardırop';

  @override
  String get navOutfits => 'Kombin';

  @override
  String get navStudio => 'Stüdyo';

  @override
  String get navProfile => 'Profil';

  @override
  String get welcomeBack => 'Tekrar hoş geldin';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get login => 'Giriş yap';

  @override
  String get register => 'Kayıt ol';

  @override
  String get noAccountRegister => 'Hesabın yok mu? Kayıt ol';

  @override
  String get haveAccountLogin => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get secureAccountDesc =>
      'Hesabını güvene al, kıyafetlerin kaybolmasın';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get enterEmailFirst =>
      'Önce e-posta adresini gir, sonra \"Şifremi unuttum\"a bas.';

  @override
  String get emailPasswordRequired => 'E-posta ve şifre gerekli';

  @override
  String get addClothesFirst => 'Önce gardırobuna birkaç kıyafet ekle.';

  @override
  String memberItemCount(int count) {
    return '$count parça · Luvia üyesi';
  }

  @override
  String get filterAll => 'Tümü';

  @override
  String noItemInFilter(String filter) {
    return 'Bu kategoride henüz parça yok: $filter';
  }

  @override
  String get slotMorning => 'Sabah-öğle';

  @override
  String get slotAfternoon => 'Öğleden sonra';

  @override
  String get slotEvening => 'Akşam üstü';

  @override
  String get slotNight => 'Akşam';

  @override
  String get weatherClear => 'açık';

  @override
  String get weatherCloudy => 'bulutlu';

  @override
  String get weatherRainy => 'yağmurlu';

  @override
  String get weatherSnowy => 'karlı';

  @override
  String get weatherStorm => 'fırtınalı';

  @override
  String get tipUmbrellaJacket => 'Şemsiye ve ceket alabilirsin.';

  @override
  String get tipUmbrella => 'Şemsiye alabilirsin.';

  @override
  String get tipHeavy => 'Kalın giyin.';

  @override
  String get tipLightJacket => 'Hafif bir ceket iyi olur.';

  @override
  String get tipLight => 'Hafif giyin.';

  @override
  String get tipNice => 'Güzel bir hava.';

  @override
  String get catTShirt => 'Tişört';

  @override
  String get catShirt => 'Gömlek';

  @override
  String get catSweater => 'Kazak';

  @override
  String get catHoodie => 'Kapüşonlu';

  @override
  String get catCardigan => 'Hırka';

  @override
  String get catJacket => 'Ceket';

  @override
  String get catCoat => 'Mont';

  @override
  String get catBlazer => 'Blazer';

  @override
  String get catJeans => 'Kot pantolon';

  @override
  String get catPants => 'Pantolon';

  @override
  String get catShorts => 'Şort';

  @override
  String get catSkirt => 'Etek';

  @override
  String get catDress => 'Elbise';

  @override
  String get catSweatpants => 'Eşofman altı';

  @override
  String get catSneakers => 'Spor ayakkabı';

  @override
  String get catBoots => 'Bot';

  @override
  String get catHeels => 'Topuklu';

  @override
  String get catSandals => 'Sandalet';

  @override
  String get catHat => 'Şapka';

  @override
  String get catBag => 'Çanta';

  @override
  String get catNecklace => 'Kolye';

  @override
  String get catEarrings => 'Küpe';

  @override
  String get catRing => 'Yüzük';

  @override
  String get catBracelet => 'Bileklik';

  @override
  String get catWatch => 'Saat';

  @override
  String get catBrooch => 'Broş';

  @override
  String get errGeneric =>
      'Bir şeyler ters gitti. İnternetini kontrol edip tekrar dene.';

  @override
  String get save => 'Kaydet';

  @override
  String get category => 'Kategori';

  @override
  String get color => 'Renk';

  @override
  String get anyOption => 'Fark etmez';

  @override
  String get skip => 'Geç';

  @override
  String get seeAll => 'Tümünü gör';

  @override
  String get addItem => 'Ekle';

  @override
  String get close => 'Kapat';

  @override
  String get refresh => 'Yenile';

  @override
  String get itemAdded => 'Gardırobuna eklendi';

  @override
  String get itemDeleted => 'Silindi';

  @override
  String get deleteItemTitle => 'Bu parça silinsin mi?';

  @override
  String deleteItemBody(String item) {
    return '$item gardırobundan kalıcı olarak silinecek.';
  }

  @override
  String bulkProgress(int current, int total) {
    return 'Kıyafetler ekleniyor: $current/$total';
  }

  @override
  String bulkDone(int count) {
    return '$count fotoğraf eklendi';
  }

  @override
  String bulkPartial(int count, int failed) {
    return '$count fotoğraf eklendi, $failed tanesi eklenemedi';
  }

  @override
  String get uploadingItem => 'Fotoğraf işleniyor';

  @override
  String get useInOutfits => 'Kombinlerde kullan';

  @override
  String get useInOutfitsHint => 'Kirlideyse ya da ödünç verdiysen kapat.';

  @override
  String get layeredNote => 'Katmanlı parça olarak algılandı';

  @override
  String get cardTip =>
      'Düzenlemek, kombinlerden çıkarmak ya da silmek için kıyafete dokun.';

  @override
  String get dailyError => 'Bugünün kombini yüklenemedi.';

  @override
  String get dailyPrompt =>
      'Havaya ve gardırobuna göre bugün için bir kombin seçelim.';

  @override
  String matchPercent(int score) {
    return '%$score uyum';
  }

  @override
  String weatherOn(int temp, String season) {
    return '$temp°, $season';
  }

  @override
  String get weatherHint => 'Mevsimi havaya göre seçer';

  @override
  String get locErrServiceOff =>
      'Konum servisi kapalı. Telefonunun konumunu açıp tekrar dene.';

  @override
  String get locErrForever =>
      'Konum izni kapalı. Ayarlardan izin verebilirsin.';

  @override
  String get locErrDenied => 'Havaya göre öneri için konum izni gerekiyor.';

  @override
  String get locErrUnknown => 'Konumun alınamadı. Biraz sonra tekrar dene.';

  @override
  String pickSlot(String slot) {
    return '$slot seç';
  }

  @override
  String get studioSeparates => 'Üst ve alt';

  @override
  String get scoreGreat => 'Çok iyi bir kombin';

  @override
  String get scoreOk => 'Fena değil';

  @override
  String get scoreLow => 'Biraz daha çalışmak lazım';

  @override
  String get studioEmpty =>
      'Stüdyoda kombin kurmak için önce gardırobuna birkaç parça ekle.';

  @override
  String get goToWardrobe => 'Gardıroba git';

  @override
  String get removeItem => 'Kaldır';

  @override
  String get guestName => 'Misafir';

  @override
  String pieceCount(int count) {
    return '$count parça';
  }

  @override
  String get resetSent => 'Şifre sıfırlama bağlantısını e-postana gönderdik.';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get deleteAccountFailed =>
      'Hesabın silinemedi. Biraz sonra tekrar dene.';

  @override
  String rainChance(int percent) {
    return '%$percent';
  }

  @override
  String get authWeakPassword => 'Şifre çok zayıf, en az 6 karakter olmalı.';

  @override
  String get authEmailInUse =>
      'Bu e-posta zaten kullanılıyor. Giriş yapmayı dene.';

  @override
  String get authInvalidEmail => 'Bu e-posta adresi geçerli değil.';

  @override
  String get authUserNotFound => 'Bu e-postayla kayıtlı bir hesap yok.';

  @override
  String get authWrongPassword => 'E-posta ya da şifre hatalı.';

  @override
  String get authTooManyRequests =>
      'Çok fazla deneme yapıldı. Biraz sonra tekrar dene.';

  @override
  String get appearance => 'Görünüm';

  @override
  String get themeSystem => 'Telefonla aynı';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';
}
