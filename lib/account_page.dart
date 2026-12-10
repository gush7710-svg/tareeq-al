import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'account_sync.dart';
import 'core.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _verificationId;
  bool _busy = false;
  String _message = '';

  @override
  void dispose() {
    _email.dispose(); _password.dispose(); _phone.dispose(); _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() { _busy = true; _message = ''; });
    try { await action(); if (mounted && _message.isEmpty) setState(() => _message = 'تمت العملية بنجاح'); }
    catch (e) { if (mounted) setState(() => _message = _friendlyError(e)); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  String _friendlyError(Object error) {
    final raw = error.toString();
    if (raw.contains('email-already-in-use')) return 'هذا البريد مسجل بالفعل. جرّب تسجيل الدخول.';
    if (raw.contains('invalid-email')) return 'صيغة البريد الإلكتروني غير صحيحة.';
    if (raw.contains('weak-password')) return 'كلمة المرور ضعيفة؛ استخدم 6 أحرف على الأقل.';
    if (raw.contains('user-not-found') || raw.contains('wrong-password') || raw.contains('invalid-credential')) return 'البريد أو كلمة المرور غير صحيحة.';
    if (raw.contains('network-request-failed')) return 'تحقق من اتصال الإنترنت وحاول مرة أخرى.';
    if (raw.contains('too-many-requests')) return 'محاولات كثيرة. انتظر قليلًا ثم حاول.';
    if (raw.contains('operation-not-allowed')) return 'طريقة الدخول هذه غير مفعّلة في إعدادات Firebase.';
    return raw.replaceFirst('Exception: ', '');
  }

  Future<void> _emailAction(bool create) async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _message = 'اكتب بريدًا إلكترونيًا صحيحًا.');
      return;
    }
    if (password.length < 6) {
      setState(() => _message = 'كلمة المرور يجب ألا تقل عن 6 أحرف.');
      return;
    }
    await _run(() async {
      if (create) {
        await AccountSync.emailRegister(email, password);
        if (mounted) setState(() => _message = 'أنشأنا الحساب وأرسلنا رسالة تحقق إلى بريدك. افتح الرسالة ثم سجّل الدخول.');
        await AccountSync.signOut();
      } else {
        await AccountSync.emailSignIn(email, password);
        await AccountSync.restore();
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حسابك ومزامنة بياناتك')),
    body: !AccountSync.firebaseReady
      ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('واجهة الحساب جاهزة، لكن لم يتم ربط Firebase بعد. يلزم إضافة ملف إعداد Firebase الخاص بالتطبيق وتفعيل Google والبريد والهاتف وCloud Firestore.', textAlign: TextAlign.center)))
      : StreamBuilder<User?>(
      stream: AccountSync.authChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user != null) return _signedIn(user);
        return ListView(padding: const EdgeInsets.all(20), children: [
          const Icon(Icons.cloud_sync_outlined, size: 66, color: forest),
          const SizedBox(height: 10),
          const Text('احفظ رحلتك مع طريق الهدى', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: forest)),
          const SizedBox(height: 8),
          const Text('سجّل الدخول لاستعادة موضع القراءة والأذكار والعلامات والإعدادات عند تغيير الهاتف أو إعادة تثبيت التطبيق.', textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(onPressed: _busy ? null : () => _run(() async { await AccountSync.googleSignIn(); await AccountSync.restore(); }),
            icon: const Icon(Icons.account_circle_outlined), label: const Text('المتابعة باستخدام Google')),
          const SizedBox(height: 18),
          TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور (6 أحرف على الأقل)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          Row(children: [Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _emailAction(false), child: const Text('تسجيل الدخول'))), const SizedBox(width: 10), Expanded(child: FilledButton(onPressed: _busy ? null : () => _emailAction(true), child: const Text('إنشاء حساب')))]),
          TextButton(onPressed: _busy ? null : () {
            if (_email.text.trim().isEmpty) { setState(() => _message = 'اكتب بريدك أولًا لإرسال رابط الاستعادة.'); return; }
            _run(() => AccountSync.sendReset(_email.text));
          }, child: const Text('نسيت كلمة المرور؟')),
          const Divider(height: 30),
          TextField(controller: _phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'رقم الهاتف بصيغة دولية مثل +201xxxxxxxxx', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _busy ? null : () => _run(() async { await AccountSync.verifyPhone(phone: _phone.text.trim(), codeSent: (id) { if (mounted) setState(() => _verificationId = id); }, failed: (m) { if (mounted) setState(() => _message = m); }); }), child: const Text('إرسال كود التحقق')),
          if (_verificationId != null) ...[
            TextField(controller: _code, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'كود التحقق')),
            FilledButton(onPressed: _busy ? null : () => _run(() async { await AccountSync.confirmPhoneCode(_verificationId!, _code.text); await AccountSync.restore(); }), child: const Text('تأكيد الرقم')),
          ],
          if (_busy) const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
          if (_message.isNotEmpty) Padding(padding: const EdgeInsets.all(8), child: Text(_message, textAlign: TextAlign.center)),
          const Text('إنشاء الحساب يرسل رسالة تحقق للبريد. يلزم فتحها قبل استخدام الحساب. يجب إعداد Firebase وتفعيل طرق الدخول وFirestore قبل التشغيل الفعلي.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]);
      },
    ),
  );

  Widget _signedIn(User user) => ListView(padding: const EdgeInsets.all(20), children: [
    const Icon(Icons.verified_user_outlined, size: 62, color: forest),
    const SizedBox(height: 12),
    Text(user.displayName ?? user.email ?? user.phoneNumber ?? 'حساب طريق الهدى', textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
    if (user.email != null) Text(user.email!, textAlign: TextAlign.center),
    if (user.email != null && !user.emailVerified) ...[
      const SizedBox(height: 8),
      const Text('لم يتم تأكيد البريد الإلكتروني بعد.', textAlign: TextAlign.center, style: TextStyle(color: Colors.orange)),
      OutlinedButton(onPressed: _busy ? null : () => _run(AccountSync.resendVerificationEmail), child: const Text('إعادة إرسال رسالة التحقق')),
      OutlinedButton(onPressed: _busy ? null : () => _run(() async {
        final verified = await AccountSync.refreshEmailVerification();
        if (mounted) setState(() => _message = verified ? 'تم تأكيد البريد الإلكتروني.' : 'لم يتم التأكيد بعد. افتح رسالة التحقق ثم أعد المحاولة.');
      }), child: const Text('تحققت من البريد')) ,
    ],
    const SizedBox(height: 20),
    FilledButton.icon(onPressed: _busy ? null : () => _run(AccountSync.backup), icon: const Icon(Icons.cloud_upload_outlined), label: const Text('حفظ نسخة احتياطية الآن')),
    OutlinedButton.icon(onPressed: _busy ? null : () => _run(() async { final ok = await AccountSync.restore(); if (mounted) setState(() => _message = ok ? 'تم استرجاع بياناتك. أعد فتح التطبيق لتحديث كل الشاشات.' : 'لا توجد نسخة احتياطية لهذا الحساب بعد.'); }), icon: const Icon(Icons.cloud_download_outlined), label: const Text('استرجاع النسخة الاحتياطية')),
    OutlinedButton.icon(onPressed: _busy ? null : () => _run(AccountSync.signOut), icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')),
    if (_busy) const Center(child: CircularProgressIndicator()),
    if (_message.isNotEmpty) Text(_message, textAlign: TextAlign.center),
    const SizedBox(height: 12),
    const Text('يتم حفظ تفضيلات التطبيق وبيانات التقدم فقط. لا يتم رفع الصوت أو سجل الموقع.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
  ]);
}
