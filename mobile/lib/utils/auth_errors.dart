import '../l10n/app_localizations.dart';

extension AuthErrors on AppLocalizations {
  /// Firebase hata kodunu kullanıcıya gösterilecek metne çevirir.
  String authError(String code) => switch (code) {
    'weak-password' => authWeakPassword,
    'email-already-in-use' || 'credential-already-in-use' => authEmailInUse,
    'invalid-email' => authInvalidEmail,
    'user-not-found' => authUserNotFound,
    'wrong-password' || 'invalid-credential' => authWrongPassword,
    'too-many-requests' => authTooManyRequests,
    'requires-recent-login' => guvenlikIcinCikis,
    _ => errGeneric,
  };
}
