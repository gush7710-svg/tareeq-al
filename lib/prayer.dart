import 'dart:async';
import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_device_compass/flutter_device_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'core.dart';
import 'notifications.dart';

bool _tzReady = false;
void ensureTimeZones() {
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
}

CalculationParameters paramsFor(String method, bool hanafi) {
  final CalculationParameters p = switch (method) {
    'muslimWorldLeague' => CalculationMethodParameters.muslimWorldLeague(),
    'ummAlQura' => CalculationMethodParameters.ummAlQura(),
    'karachi' => CalculationMethodParameters.karachi(),
    'northAmerica' => CalculationMethodParameters.northAmerica(),
    'kuwait' => CalculationMethodParameters.kuwait(),
    'qatar' => CalculationMethodParameters.qatar(),
    'dubai' => CalculationMethodParameters.dubai(),
    'turkiye' => CalculationMethodParameters.turkiye(),
    _ => CalculationMethodParameters.egyptian(),
  };
  p.madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
  return p;
}

class PrayerDay {
  final List<(String, DateTime)> times; // الاسم، الوقت المحلي للعرض
  final List<(String, DateTime)> instants; // الاسم، اللحظة الفعلية UTC
  PrayerDay(this.times, this.instants);

  (String, DateTime, DateTime)? nextPrayer(DateTime nowUtc) {
    for (var i = 0; i < instants.length; i++) {
      if (instants[i].$2.isAfter(nowUtc)) {
        return (instants[i].$1, instants[i].$2, times[i].$2);
      }
    }
    return null;
  }
}

/// حساب مواقيت يوم معين محليًا بالكامل (بدون إنترنت) بمكتبة adhan_dart.
/// المدن المصرية تُعرض بتوقيت Africa/Cairo، وموقع GPS بتوقيت الجهاز.
PrayerDay computePrayerDay(AppState state, DateTime date) {
  ensureTimeZones();
  final coords = Coordinates(state.lat, state.lng);
  final pt = PrayerTimes(
    coordinates: coords,
    date: DateTime(date.year, date.month, date.day),
    calculationParameters: paramsFor(state.method, state.hanafiAsr),
  );
  final raw = <(String, DateTime)>[
    ('الفجر', pt.fajr),
    ('الشروق', pt.sunrise),
    ('الظهر', pt.dhuhr),
    ('العصر', pt.asr),
    ('المغرب', pt.maghrib),
    ('العشاء', pt.isha),
  ];
  final cairo = tz.getLocation('Africa/Cairo');
  final display = raw.map((e) {
    final utc = e.$2.toUtc();
    final local = state.usingGps
        ? utc.toLocal()
        : tz.TZDateTime.from(utc, cairo);
    return (e.$1, DateTime(local.year, local.month, local.day, local.hour,
        local.minute, local.second));
  }).toList();
  final instants = raw.map((e) => (e.$1, e.$2.toUtc())).toList();
  return PrayerDay(display, instants);
}

/// مواقيت اليوم مع معالجة ما بعد العشاء (فجر الغد).
(String, DateTime, DateTime) nextPrayerInfo(AppState state) {
  final nowUtc = DateTime.now().toUtc();
  final today = computePrayerDay(state, DateTime.now());
  final next = today.nextPrayer(nowUtc);
  if (next != null) return next;
  final tomorrow =
      computePrayerDay(state, DateTime.now().add(const Duration(days: 1)));
  final fajr = tomorrow.instants.first;
  return (fajr.$1, fajr.$2, tomorrow.times.first.$2);
}

Future<String?> useGpsLocation(AppState state) async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return 'خدمة الموقع مقفولة في الهاتف. فعّلها من الإعدادات أو اختر مدينتك يدويًا.';
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied) {
    return 'لم يتم منح إذن الموقع. يمكنك اختيار مدينتك يدويًا.';
  }
  if (permission == LocationPermission.deniedForever) {
    return 'إذن الموقع مرفوض نهائيًا. فعّله من إعدادات التطبيق أو اختر مدينتك يدويًا.';
  }
  try {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
    state.setGpsLocation(pos.latitude, pos.longitude);
    return null;
  } catch (_) {
    return 'تعذّر تحديد الموقع الآن. جرّب مرة أخرى أو اختر مدينتك يدويًا.';
  }
}

class PrayerTimesCard extends StatefulWidget {
  final AppState state;
  const PrayerTimesCard({super.key, required this.state});
  @override
  State<PrayerTimesCard> createState() => _PrayerTimesCardState();
}

class _PrayerTimesCardState extends State<PrayerTimesCard> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final day = computePrayerDay(state, DateTime.now());
    final next = nextPrayerInfo(state);
    final countdown = next.$2.difference(DateTime.now().toUtc());
    return Card(
      color: forest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.access_time, color: goldSoft),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('مواقيت الصلاة — ${state.cityName}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: 'إعدادات الصلاة',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PrayerSettingsPage(state: state),
                    ),
                  ),
                  icon: const Icon(Icons.tune, color: goldSoft),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'الصلاة القادمة: ${next.$1} ${formatTime12(next.$3)} (${formatCountdown(countdown)})',
              style: const TextStyle(color: goldSoft, fontSize: 15),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: day.times.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                mainAxisExtent: 62,
              ),
              itemBuilder: (context, index) {
                final t = day.times[index];
                final selected = t.$1 == next.$1;
                return Container(
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFF53623C) : Colors.white.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: selected ? goldSoft : Colors.white.withValues(alpha: .06)),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(t.$1, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 3),
                    Text(formatTime12(t.$2), style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w800, fontSize: 14)),
                  ]),
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              'طريقة الحساب: ${calculationMethods[state.method] ?? state.method} — حساب فلكي محلي بدون إنترنت',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}


class PrayerSettingsPage extends StatefulWidget {
  final AppState state;
  const PrayerSettingsPage({super.key, required this.state});

  @override
  State<PrayerSettingsPage> createState() => _PrayerSettingsPageState();
}

class _PrayerSettingsPageState extends State<PrayerSettingsPage> {
  String _query = '';
  bool _locating = false;

  Future<void> _setGps() async {
    setState(() => _locating = true);
    final error = await useGpsLocation(widget.state);
    if (!mounted) return;
    setState(() => _locating = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error ?? 'تم تحديث موقعك وحساب المواقيت من جديد.'),
    ));
  }

  void _chooseCity() async {
    final selected = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, updateSheet) {
          final cities = egyptCities
              .where((c) => c.name.contains(_query.trim()))
              .toList();
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16, right: 16, top: 4,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * .65,
                child: Column(
                  children: [
                    const Text('اختر مدينتك', style: TextStyle(
                      fontSize: 19, fontWeight: FontWeight.bold, color: forest)),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'ابحث عن محافظة أو مدينة',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => updateSheet(() => _query = v),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cities.length,
                        itemBuilder: (_, i) => ListTile(
                          leading: const Icon(Icons.location_city, color: forest),
                          title: Text(cities[i].name),
                          trailing: widget.state.cityName == cities[i].name
                              ? const Icon(Icons.check_circle, color: forest)
                              : null,
                          onTap: () => Navigator.pop(sheetContext, cities[i]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    _query = '';
    if (selected != null) widget.state.setCity(selected);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات مواقيت الصلاة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('موقع حساب الصلاة', style: TextStyle(
                  color: forest, fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('الموقع الحالي: ${state.cityName}', style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: OutlinedButton.icon(
                  onPressed: _locating ? null : _chooseCity,
                  icon: const Icon(Icons.location_city),
                  label: const Text('اختيار المدينة يدويًا'),
                )),
                SizedBox(width: double.infinity, child: FilledButton.icon(
                  onPressed: _locating ? null : _setGps,
                  icon: _locating
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location),
                  label: Text(_locating ? 'جارٍ تحديد الموقع…' : 'استخدام موقعي الحالي'),
                )),
                const Text('لن يتم استخدام موقعك إلا بعد منح إذن الهاتف.',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('طريقة حساب المواقيت', style: TextStyle(
                color: forest, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: calculationMethods.containsKey(state.method) ? state.method : 'egyptian',
                isExpanded: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: calculationMethods.entries.map((e) => DropdownMenuItem(
                  value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis),
                )).toList(),
                onChanged: (v) { if (v != null) state.setMethod(v); },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('حساب العصر بالمذهب الحنفي'),
                subtitle: const Text('أوقفه للحساب الشافعي والمالكي والحنبلي.'),
                value: state.hanafiAsr,
                onChanged: state.setHanafi,
              ),
            ]),
          )),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(12),
            child: NotificationsSettingsSection(state: state),
          )),
          const SizedBox(height: 12),
          const Card(child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'المواقيت تُحسب فلكيًا على الجهاز. قد تختلف دقائق قليلة حسب الإحداثيات الدقيقة والجهة المحلية المعتمدة؛ راجع تقويم مسجدك عند الحاجة.',
              style: TextStyle(height: 1.7),
            ),
          )),
        ],
      ),
    );
  }
}

class QiblaPage extends StatefulWidget {
  final AppState state;
  const QiblaPage({super.key, required this.state});
  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  bool? _hasSensors;

  @override
  void initState() {
    super.initState();
    FlutterCompass.hasSensors.then((v) {
      if (mounted) setState(() => _hasSensors = v);
    }).catchError((_) {
      if (mounted) setState(() => _hasSensors = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bearing = qiblaBearing(state.lat, state.lng);
    return Scaffold(
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('من ${state.cityName}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          Text('زاوية القبلة: ${bearing.toStringAsFixed(1)}° من الشمال',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: forest)),
          const SizedBox(height: 20),
          if (_hasSensors == false)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'هذا الجهاز لا يحتوي على حساس بوصلة (مغناطيسي) أو تعذّرت قراءته. '
                  'استخدم الزاوية المعروضة أعلاه مع أي بوصلة خارجية: اتجه بحيث تكون الزاوية من الشمال باتجاه عقارب الساعة.',
                  style: TextStyle(height: 1.7),
                ),
              ),
            )
          else
            StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                final heading = snapshot.data?.heading;
                if (snapshot.hasError || heading == null) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'جارٍ انتظار قراءة البوصلة… إن لم تظهر، فقد لا يحتوي الجهاز على حساس بوصلة. الزاوية الرقمية أعلاه صحيحة من موقعك.',
                        style: TextStyle(height: 1.7),
                      ),
                    ),
                  );
                }
                final diff = (bearing - heading + 360) % 360;
                final aligned = diff < 5 || diff > 355;
                return Column(
                  children: [
                    SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.rotate(
                            angle: -heading * math.pi / 180,
                            child: Container(
                              width: 260,
                              height: 260,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: gold, width: 3),
                                color: Theme.of(context).cardColor,
                              ),
                              child: const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Positioned(
                                      top: 10,
                                      child: Text('شمال',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: forest))),
                                  Positioned(
                                      bottom: 10, child: Text('جنوب')),
                                  Positioned(right: 10, child: Text('شرق')),
                                  Positioned(left: 10, child: Text('غرب')),
                                ],
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: diff * math.pi / 180,
                            child: Icon(Icons.navigation,
                                size: 90,
                                color: aligned ? Colors.green : gold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      aligned
                          ? 'أنت متجه إلى القبلة الآن بإذن الله'
                          : 'أدر الهاتف حتى يشير السهم للأعلى (الفرق ${diff > 180 ? (360 - diff).toStringAsFixed(0) : diff.toStringAsFixed(0)}°)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: aligned ? Colors.green : null),
                    ),
                    if (snapshot.data?.accuracy != null)
                      Text(
                          'دقة الحساس التقريبية: ±${snapshot.data!.accuracy!.toStringAsFixed(0)}°',
                          style: const TextStyle(color: Colors.grey)),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'تنبيه: البوصلة تتأثر بالمجالات المغناطيسية والمعادن القريبة. '
                'حرّك الهاتف على شكل رقم 8 لمعايرة الحساس، وابتعد عن الحديد والأجهزة الكهربائية.',
                style: TextStyle(height: 1.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
