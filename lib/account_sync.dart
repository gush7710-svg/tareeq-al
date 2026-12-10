/// Account sync is not activated yet.
///
/// The Firebase / Google sign-in packages were removed because the account
/// feature is not wired up (no Firebase project config) and the
/// google_sign_in_android library crashed the release lint step.
/// Every action reports honestly that accounts are not available yet;
/// nothing is faked and no credentials are stored.
class AccountSync {
  static const bool firebaseReady = false;

  static const String _notReadyMessage =
      'الحسابات والمزامنة غير مفعّلة بعد. بياناتك محفوظة على هاتفك فقط.';

  static Never _notReady() => throw Exception(_notReadyMessage);

  static Future<void> emailSignIn(String email, String password) async =>
      _notReady();

  static Future<void> emailRegister(String email, String password) async =>
      _notReady();

  static Future<void> resendVerificationEmail() async => _notReady();

  static Future<bool> refreshEmailVerification() async => false;

  static Future<void> sendReset(String email) async => _notReady();

  static Future<void> googleSignIn() async => _notReady();

  static Future<void> verifyPhone({
    required String phone,
    required void Function(String verificationId) codeSent,
    required void Function(String message) failed,
  }) async =>
      failed(_notReadyMessage);

  static Future<void> confirmPhoneCode(
          String verificationId, String code) async =>
      _notReady();

  static Future<void> backup() async => _notReady();

  static Future<bool> restore() async => false;

  static Future<void> signOut() async {}
}
