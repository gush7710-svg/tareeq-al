import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

import 'core.dart';
import 'prayer.dart';

/// تنبيهات صلاة محلية مجدولة على الجهاز.
/// الصوت هو صوت تنبيه الجهاز الافتراضي: لم يُضمَّن أذان كامل لعدم توفر
/// ملف موثّق الرخصة الحرة حتى الآن (انظر SOURCES.md).
class PrayerNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// طلب إذن الإشعارات والمنبّه الدقيق. يرجع رسالة عربية عند الرفض أو null عند النجاح.
  static Future<String?> requestPermissions() async {
    await init();
    final granted = await _android?.requestNotificationsPermission();
    if (granted == false) {
      return 'لم يتم منح إذن الإشعارات، فلن تصلك تنبيهات الصلاة. يمكنك تفعيله من إعدادات التطبيق.';
    }
    final canExact = await _android?.canScheduleExactNotifications();
    if (canExact == false) {
      await _android?.requestExactAlarmsPermission();
      final after = await _android?.canScheduleExactNotifications();
      if (after == false) {
        return 'إذن المنبّه الدقيق غير مفعّل، فقد يتأخر التنبيه قليلًا بسبب توفير البطارية. '
            'فعّله من إعدادات الهاتف: التطبيقات ← زاد المسلم ← المنبّهات والتذكيرات.';
      }
    }
    return null;
  }

  /// جدولة تنبيهات الصلوات الخمس لليوم والغد (بدون الشروق).
  static Future<int> schedule(AppState state) async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    if (!state.notificationsEnabled) return 0;
    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    final mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times',
        'مواقيت الصلاة',
        channelDescription: 'تنبيه عند دخول وقت كل صلاة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    var id = 100;
    var scheduled = 0;
    final nowUtc = DateTime.now().toUtc();
    for (var dayOffset = 0; dayOffset <= 1; dayOffset++) {
      final day = computePrayerDay(
          state, DateTime.now().add(Duration(days: dayOffset)));
      for (final (name, instant) in day.instants) {
        if (name == 'الشروق') continue;
        if (!instant.isAfter(nowUtc)) continue;
        await _plugin.zonedSchedule(
          id: id++,
          title: 'حان وقت صلاة $name',
          body: 'حي على الصلاة — ${state.cityName}',
          scheduledDate: tz.TZDateTime.from(instant, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: mode,
        );
        scheduled++;
      }
    }
    return scheduled;
  }

  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAllPendingNotifications();
  }
}

class NotificationsSettingsSection extends StatelessWidget {
  final AppState state;
  const NotificationsSettingsSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: const Text('تنبيه عند دخول وقت الصلاة'),
            subtitle: const Text(
                'تنبيه محلي بصوت الجهاز الافتراضي (لا يوجد أذان كامل مضمّن بعد لعدم توفر ملف موثّق الرخصة)'),
            value: state.notificationsEnabled,
            onChanged: (v) async {
              if (v) {
                final message =
                    await PrayerNotifications.requestPermissions();
                // لا نحفظ التفعيل إذا رفض المستخدم إذن الإشعارات نفسه.
                // أما رفض المنبّه الدقيق فيسمح بالجدولة غير الدقيقة مع توضيح ذلك.
                if (message != null && message.startsWith('لم يتم منح إذن الإشعارات')) {
                  state.setNotifications(false);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                  return;
                }
                state.setNotifications(true);
                final count = await PrayerNotifications.schedule(state);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(message ??
                        'تم تفعيل التنبيهات وجدولة $count تنبيهًا لليوم والغد')));
              } else {
                state.setNotifications(false);
                await PrayerNotifications.cancelAll();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إيقاف تنبيهات الصلاة')));
              }
            },
          ),
          if (state.notificationsEnabled)
            TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة جدولة التنبيهات الآن'),
              onPressed: () async {
                final count = await PrayerNotifications.schedule(state);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('تمت جدولة $count تنبيهًا لليوم والغد')));
              },
            ),
        ],
      ),
    );
  }
}
