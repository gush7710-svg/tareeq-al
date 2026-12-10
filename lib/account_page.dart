import 'package:flutter/material.dart';

/// Accounts are not activated yet, so this page says so plainly instead of
/// showing sign-in forms that cannot work.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حسابك ومزامنة بياناتك')),
        body: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined, size: 66),
                SizedBox(height: 16),
                Text(
                  'الحسابات والمزامنة غير مفعّلة بعد.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'بياناتك وتقدمك محفوظان على هاتفك فقط في الوقت الحالي، '
                  'ولن يتم رفع أي شيء أو طلب كلمة مرور منك.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
}
