// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

/// Metotlar başarılıysa null, değilse Firebase hata kodunu döner.
/// Kodun ekrandaki metni: utils/auth_errors.dart
class AuthService {
  final _auth = FirebaseAuth.instance;

  // Giriş yapmış kullanıcı (yoksa null)
  User? get currentUser => _auth.currentUser;

  // Kullanıcı misafir mi (anonim mi)?
  bool get isGuest => _auth.currentUser?.isAnonymous ?? false;

  // Giriş durumu değişimini dinle (giriş/çıkış)
  Stream<User?> get authState => _auth.authStateChanges();

  // Misafir (anonim) giriş — uygulama ilk açıldığında çağrılır
  Future<String?> signInAnonymously() async {
    try {
      await _auth.signInAnonymously();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Firebase Auth hesabını sil
  Future<String?> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'user-not-found';
      await user.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Kayıt ol
  // Eğer kullanıcı MİSAFİR ise: anonim hesabı gerçek hesaba YÜKSELT (userId korunur, veriler kalır)
  // Değilse: normal yeni hesap oluştur
  Future<String?> signUp(String email, String password) async {
    try {
      final user = _auth.currentUser;
      if (user != null && user.isAnonymous) {
        // Misafir → gerçek hesaba yükselt (linkleme). userId AYNI kalır.
        final credential = EmailAuthProvider.credential(
          email: email,
          password: password,
        );
        await user.linkWithCredential(credential);
      } else {
        // Normal kayıt
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Giriş yap
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Şifremi unuttum — sıfırlama e-postası gönder
  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Çıkış
  Future<void> signOut() => _auth.signOut();
}
