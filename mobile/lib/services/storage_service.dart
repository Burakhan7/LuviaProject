// lib/services/storage_service.dart
import 'dart:math';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final _picker = ImagePicker();
  static final _rand = Random.secure();

  /// Galeriden foto seçtirir, Firebase Storage'a yükler, download URL döndürür.
  /// Kullanıcı iptal ederse null döner.
  Future<String?> pickAndUpload({required ImageSource source}) async {
    final XFile? picked = await _picker.pickImage(
      source: source, // ← parametreyi kullan, sabit değil
      // maxWidth: 1600, // çok yüksek çözünürlük, neredeyse ham kalite
      // imageQuality: 92, // gözle ham'dan ayırt edilemez
    );
    if (picked == null) return null;

    return uploadBytes(await picked.readAsBytes());
  }

  // Çoklu foto seç — limit aşılırsa null döner (çağıran popup gösterir)
  Future<List<XFile>?> pickMultiple({required int maxCount}) async {
    final List<XFile> picked = await _picker.pickMultiImage(
      // maxWidth: 2000, // çok yüksek çözünürlük, neredeyse ham kalite
      // imageQuality: 95, // gözle ham'dan ayırt edilemez
    );

    if (picked.isEmpty) return []; // hiç seçmedi (iptal) → boş liste

    if (picked.length > maxCount) {
      return null; // limit aşıldı → null (çağıran uyaracak)
    }

    return picked; // uygun sayıda → listeyi dön
  }

  // Byte'ları Firebase'e yükle, URL döndür (çoklu yükleme için — seçim ayrı yapılır).
  // Dosya kullanıcının kendi klasörüne gider; Storage kuralı sadece sahibine izin verir.
  // Orijinal, CV analizi bitince sunucuda silinir.
  Future<String> uploadBytes(Uint8List bytes) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Oturum yok');
    final name =
        '${DateTime.now().millisecondsSinceEpoch}_${_rand.nextInt(1 << 32)}';
    final ref = FirebaseStorage.instance.ref('users/$uid/uploads/$name.png');
    await ref.putData(bytes, SettableMetadata(contentType: 'image/png'));
    return await ref.getDownloadURL();
  }
}
