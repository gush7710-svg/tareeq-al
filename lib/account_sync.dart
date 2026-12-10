import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firebase-backed account and device backup. Requires Firebase project setup.
class AccountSync {
  static bool firebaseReady = false;
  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static User? get user => _auth.currentUser;
  static Stream<User?> get authChanges => _auth.authStateChanges();

  static Future<UserCredential> emailSignIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  static Future<UserCredential> emailRegister(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password);
    await credential.user?.sendEmailVerification();
    return credential;
  }

  static Future<void> resendVerificationEmail() async {
    final current = user;
    if (current == null) throw Exception('سجّل الدخول أولًا');
    await current.reload();
    await _auth.currentUser?.sendEmailVerification();
  }

  static Future<bool> refreshEmailVerification() async {
    await user?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  static Future<void> sendReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<UserCredential> googleSignIn() async {
    final google = await GoogleSignIn().signIn();
    if (google == null) throw Exception('تم إلغاء تسجيل الدخول');
    final tokens = await google.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    return _auth.signInWithCredential(credential);
  }

  static Future<void> verifyPhone({required String phone,
    required void Function(String verificationId) codeSent,
    required void Function(String message) failed}) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) => failed(e.message ?? 'تعذر إرسال رمز التحقق'),
      codeSent: (id, _) => codeSent(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  static Future<void> confirmPhoneCode(String verificationId, String code) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId, smsCode: code.trim());
    await _auth.signInWithCredential(credential);
  }

  /// Uploads app preferences only; never uploads audio, contacts or location history.
  static Future<void> backup() async {
    final current = user;
    if (current == null) throw Exception('سجّل الدخول أولًا');
    final prefs = await SharedPreferences.getInstance();
    final values = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      final value = prefs.get(key);
      if (value is String || value is bool || value is int || value is double || value is List<String>) {
        values[key] = value;
      }
    }
    // Firestore documents are limited to 1 MiB. Keep a safety margin.
    final encoded = jsonEncode(values);
    if (utf8.encode(encoded).length > 700 * 1024) {
      throw Exception('حجم النسخة الاحتياطية كبير. قلّل البيانات المحفوظة ثم حاول مرة أخرى.');
    }
    await _db.collection('user_backups').doc(current.uid).set({
      'updatedAt': FieldValue.serverTimestamp(),
      'appData': values,
      'schemaVersion': 1,
    }, SetOptions(merge: true));
  }

  /// Restores a cloud snapshot to this device. Existing local values are replaced by cloud values.
  static Future<bool> restore() async {
    final current = user;
    if (current == null) throw Exception('سجّل الدخول أولًا');
    final snapshot = await _db.collection('user_backups').doc(current.uid).get();
    if (!snapshot.exists) return false;
    final raw = snapshot.data()?['appData'];
    if (raw is! Map) return false;
    final prefs = await SharedPreferences.getInstance();
    for (final entry in raw.entries) {
      final key = entry.key.toString();
      final value = entry.value;
      if (value is String) await prefs.setString(key, value);
      else if (value is bool) await prefs.setBool(key, value);
      else if (value is int) await prefs.setInt(key, value);
      else if (value is num) await prefs.setDouble(key, value.toDouble());
      else if (value is List) await prefs.setStringList(key, value.map((e) => e.toString()).toList());
    }
    return true;
  }

  static Future<void> signOut() async {
    try { await GoogleSignIn().signOut(); } catch (_) {}
    await _auth.signOut();
  }
}
