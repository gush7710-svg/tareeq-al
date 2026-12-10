import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'package:flutter/services.dart';

import 'core.dart';
import 'prayer.dart';

/// تنبيهات الصلاة ومشغل الأذان. الإشعار ينبه عند دخول الوقت؛
/// الضغط عليه يفتح التطبيق ويشغّل تسجيل الأذان كاملًا بالصوت المختار.
/// التشغيل التلقائي الكامل فوق شاشة القفل يحتاج خدمة Android أمامية مستقلة.
class PrayerNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static final AudioPlayer _adhanPlayer = AudioPlayer();
  static const MethodChannel _nativeAdhan = MethodChannel('com.tareeqalhuda/adhan');
  static String selectedVoiceId = 'adam_cc0';

  static const voices = <AdhanVoice>[
    AdhanVoice(
      id: 'adam_cc0', name: 'أذان هادئ – آدم سيناغدا',
      url: 'https://commons.wikimedia.org/wiki/Special:Redirect/file/Beautiful_adhan.ogg',
      license: 'CC0 1.0',
      source: 'https://commons.wikimedia.org/wiki/File:Beautiful_adhan.ogg',
      credit: 'Adam-synagda',
    ),
    AdhanVoice(
      id: 'aishatu_cc0', name: 'أذان بصوت مؤذن – عائشة',
      url: 'https://commons.wikimedia.org/wiki/Special:Redirect/file/Adhan.ogg',
      license: 'CC0 1.0',
      source: 'https://commons.wikimedia.org/wiki/File:Adhan.ogg',
      credit: 'Aishatu98',
    ),
    AdhanVoice(
      id: 'sabah_pd', name: 'أذان صباح فخري',
      url: 'https://commons.wikimedia.org/wiki/Special:Redirect/file/Call_to_prayer_by_Sabah_Fakhry.mp3',
      license: 'Public Domain Mark (حسب صفحة الملف)',
      source: 'https://commons.wikimedia.org/wiki/File:Call_to_prayer_by_Sabah_Fakhry.mp3',
      credit: 'Sabah Fakhri',
    ),
  ];

  static AdhanVoice get selectedVoice => voices.firstWhere(
      (v) => v.id == selectedVoiceId, orElse: () => voices.first);

  static Future<void> loadVoice() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('adhanVoiceId');
    if (id != null && voices.any((v) => v.id == id)) selectedVoiceId = id;
  }

  static Future<void> chooseVoice(String id) async {
    if (!voices.any((v) => v.id == id)) return;
    selectedVoiceId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('adhanVoiceId', id);
  }

  static Future<void> previewSelectedVoice() async {
    await _adhanPlayer.stop();
    await _adhanPlayer.setUrl(selectedVoice.url);
    unawaited(_adhanPlayer.play());
  }

  static Future<void> stopPreview() => _adhanPlayer.stop();

  static Future<void> playSelectedAdhan() async {
    await _adhanPlayer.stop();
    await _adhanPlayer.setUrl(selectedVoice.url);
    unawaited(_adhanPlayer.play());
  }


  static Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    await loadVoice();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == 'play_adhan') {
          unawaited(playSelectedAdhan());
        }
      },
    );
    _initialized = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true &&
        launch?.notificationResponse?.payload == 'play_adhan') {
      unawaited(playSelectedAdhan());
    }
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
    if (!state.notificationsEnabled) {
      await cancelAutomaticAdhan();
      return 0;
    }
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
          id++, 'حان وقت صلاة $name', 'حان وقت الصلاة في ${state.cityName}. اضغط هنا لتشغيل الأذان بصوت ${selectedVoice.name}.',
          tz.TZDateTime.from(instant, tz.UTC), details,
          androidScheduleMode: mode, payload: 'play_adhan');
        scheduled++;
      }
    }
    // Native Android AlarmManager + foreground service starts the selected adhan
    // even when Flutter is closed. Android integration files are supplied separately.
    await _scheduleAutomaticAdhan(state, nowUtc);
    return scheduled;
  }

  static Future<void> _scheduleAutomaticAdhan(AppState state, DateTime nowUtc) async {
    final alarms = <Map<String, Object>>[];
    for (var dayOffset = 0; dayOffset <= 1; dayOffset++) {
      final day = computePrayerDay(state, DateTime.now().add(Duration(days: dayOffset)));
      for (final (name, instant) in day.instants) {
        if (name == 'الشروق' || !instant.isAfter(nowUtc)) continue;
        alarms.add({'id': 1000 + alarms.length, 'time': instant.millisecondsSinceEpoch,
          'name': name, 'url': selectedVoice.url});
      }
    }
    try {
      await _nativeAdhan.invokeMethod('scheduleAdhan', {'alarms': alarms});
    } on PlatformException catch (e) {
      debugPrint('Native automatic adhan scheduling failed: ${e.message}');
    } on MissingPluginException {
      debugPrint('Native adhan integration is not installed yet.');
    }
  }

  static Future<void> cancelAutomaticAdhan() async {
    try { await _nativeAdhan.invokeMethod('cancelAdhan'); }
    on MissingPluginException { /* Android project not generated yet. */ }
    on PlatformException catch (e) { debugPrint('Cancel adhan failed: ${e.message}'); }
  }

  static Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    await cancelAutomaticAdhan();
  }
}

class AdhanVoice {
  final String id;
  final String name;
  final String url;
  final String license;
  final String source;
  final String credit;
  const AdhanVoice({required this.id, required this.name, required this.url,
    required this.license, required this.source, required this.credit});
}

class NotificationsSettingsSection extends StatefulWidget {
  final AppState state;
  const NotificationsSettingsSection({super.key, required this.state});

  @override
  State<NotificationsSettingsSection> createState() =>
      _NotificationsSettingsSectionState();
}

class _NotificationsSettingsSectionState extends State<NotificationsSettingsSection> {
  bool _previewing = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    PrayerNotifications.loadVoice().then((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _preview() async {
    if (_previewing) {
      await PrayerNotifications.stopPreview();
      if (mounted) setState(() => _previewing = false);
      return;
    }
    setState(() => _busy = true);
    try {
      await PrayerNotifications.previewSelectedVoice();
      if (mounted) setState(() => _previewing = true);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر تشغيل المعاينة. تحقق من اتصال الإنترنت.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('صوت الأذان', style: TextStyle(
            color: forest, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: PrayerNotifications.selectedVoiceId,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.record_voice_over)),
            items: PrayerNotifications.voices.map((v) => DropdownMenuItem(
              value: v.id, child: Text(v.name, overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (id) async {
              if (id == null) return;
              await PrayerNotifications.stopPreview();
              await PrayerNotifications.chooseVoice(id);
              if (mounted) setState(() {});
              if (state.notificationsEnabled) {
                await PrayerNotifications.schedule(state);
              }
            },
          ),
          const SizedBox(height: 6),
          Text('الترخيص: ${PrayerNotifications.selectedVoice.license} — ${PrayerNotifications.selectedVoice.credit}',
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
          TextButton.icon(
            onPressed: _busy ? null : _preview,
            icon: Icon(_previewing ? Icons.stop : Icons.play_arrow),
            label: Text(_previewing ? 'تشغيل المعاينة…' : 'استمع إلى صوت الأذان'),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('تنبيه عند دخول وقت الصلاة'),
            subtitle: const Text('تنبيه مع محاولة تشغيل الأذان تلقائيًا حتى عند إغلاق التطبيق (بعد إضافة ملفات Android ومنح الأذونات).'),
            value: state.notificationsEnabled,
            onChanged: (v) async {
              if (v) {
                final message = await PrayerNotifications.requestPermissions();
                if (message != null && message.startsWith('لم يتم منح إذن الإشعارات')) {
                  state.setNotifications(false);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  return;
                }
                state.setNotifications(true);
                final count = await PrayerNotifications.schedule(state);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
                  message ?? 'تم تفعيل التنبيهات وجدولة $count موعدًا لليوم والغد. التشغيل التلقائي يتطلب دمج ملفات Android المرفقة ومنح أذوناتها.')));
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
          const SizedBox(height: 4),
          const Text('التشغيل التلقائي يعتمد على دمج ملفات Android المرفقة، ومنح إذن المنبّه الدقيق والإشعارات. قد تقيّد بعض الهواتف التشغيل بسبب إعدادات البطارية.',
            style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.5)),
          const SizedBox(height: 8),
          const Text('مصادر التسجيلات وتراخيصها:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          for (final voice in PrayerNotifications.voices)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: SelectableText('${voice.credit} — ${voice.license}\n${voice.source}',
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ),
        ],
      ),
    );
  }
}
