import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core.dart';
import 'prayer.dart';
import 'quran.dart';

class KhatmaPage extends StatelessWidget {
  final AppState state;
  const KhatmaPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الختمة والورد اليومي')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final progress = khatmaProgress(state.highestGlobalAyah);
          final days =
              daysToFinishKhatma(state.highestGlobalAyah, state.dailyGoalAyahs);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(Icons.auto_stories, size: 56, color: forest),
              const SizedBox(height: 12),
              Text(
                'وصلت إلى الآية ${state.highestGlobalAyah} من 6236',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                minHeight: 14,
                color: forest,
                backgroundColor: gold.withValues(alpha: 0.25),
              ),
              const SizedBox(height: 8),
              Text('نسبة إتمام الختمة: ${(progress * 100).toStringAsFixed(1)}٪',
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.today, color: forest),
                  title: Text(
                      'ورد اليوم: قرأت ${state.todayReadAyahs} من ${state.dailyGoalAyahs} آية'),
                  subtitle: Text(state.todayReadAyahs >= state.dailyGoalAyahs
                      ? 'أتممت ورد اليوم، تقبّل الله ✓'
                      : 'بقي ${state.dailyGoalAyahs - state.todayReadAyahs} آية لإتمام ورد اليوم'),
                ),
              ),
              const SizedBox(height: 12),
              const Text('الهدف اليومي (عدد الآيات):'),
              Wrap(
                spacing: 8,
                children: [
                  for (final g in [5, 10, 20, 50, 100, 200])
                    ChoiceChip(
                      label: Text('$g'),
                      selected: state.dailyGoalAyahs == g,
                      onSelected: (_) => state.setDailyGoal(g),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(days == 0
                  ? 'أتممت الختمة بحمد الله، أو حدّد هدفًا يوميًا لحساب المدة.'
                  : 'بهذا الهدف تُنهي الختمة خلال $days يومًا تقريبًا بإذن الله.'),
              const SizedBox(height: 20),
              const Text(
                'كيف يُحسب التقدم؟ عندما تضغط «أتممتها» عند آية في المصحف، تُحسب ضمن ورد اليوم، ويتقدّم مؤشر الختمة إلى أبعد آية وصلت لها.',
                style: TextStyle(height: 1.7, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('بدء ختمة جديدة (تصفير المؤشر)'),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('بدء ختمة جديدة؟'),
                      content: const Text(
                          'سيُصفَّر مؤشر الختمة فقط، ولن تُحذف علاماتك أو آياتك المحفوظة.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('إلغاء')),
                        FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('نعم، ابدأ من جديد')),
                      ],
                    ),
                  );
                  if (ok == true) state.resetKhatma();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// مراجعة الحفظ والتسميع: إخفاء تدريجي لكلمات الآية وتعليم المحفوظ.
class MemorizationPage extends StatefulWidget {
  final AppState state;
  const MemorizationPage({super.key, required this.state});
  @override
  State<MemorizationPage> createState() => _MemorizationPageState();
}

class _MemorizationPageState extends State<MemorizationPage> {
  int _surahNumber = 112;
  int _ayahIndex = 0;
  double _hideRatio = 0; // 0 ظاهر كامل، 1 مخفي كامل

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة الحفظ والتسميع')),
      body: FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snapshot.data!;
          final surah = surahs[_surahNumber - 1];
          if (_ayahIndex >= surah.ayahs.length) _ayahIndex = 0;
          final ayah = surah.ayahs[_ayahIndex];
          final words = ayah.text.split(' ');
          final hiddenCount = (words.length * _hideRatio).round();
          final display = [
            for (var i = 0; i < words.length; i++)
              i < hiddenCount ? '……' : words[i]
          ].join(' ');
          final memorized =
              state.memorized.contains('${surah.number}:${ayah.numberInSurah}');
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<int>(
                initialValue: _surahNumber,
                decoration: const InputDecoration(
                    labelText: 'السورة', border: OutlineInputBorder()),
                items: [
                  for (final s in surahs)
                    DropdownMenuItem(
                        value: s.number, child: Text('${s.number}. ${s.name}'))
                ],
                onChanged: (v) => setState(() {
                  _surahNumber = v ?? 112;
                  _ayahIndex = 0;
                  _hideRatio = 0;
                }),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'الآية السابقة',
                    onPressed: _ayahIndex > 0
                        ? () => setState(() {
                              _ayahIndex--;
                              _hideRatio = 0;
                            })
                        : null,
                  ),
                  Text('الآية ${ayah.numberInSurah} من ${surah.ayahs.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'الآية التالية',
                    onPressed: _ayahIndex < surah.ayahs.length - 1
                        ? () => setState(() {
                              _ayahIndex++;
                              _hideRatio = 0;
                            })
                        : null,
                  ),
                ],
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(display,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, height: 1.9)),
                ),
              ),
              const SizedBox(height: 16),
              const Text('إخفاء الكلمات تدريجيًا للتسميع من الذاكرة:'),
              Slider(
                value: _hideRatio,
                divisions: 4,
                label: '${(_hideRatio * 100).round()}٪ مخفي',
                onChanged: (v) => setState(() => _hideRatio = v),
              ),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(
                      onPressed: () => setState(() => _hideRatio = 0),
                      child: const Text('إظهار الكل')),
                  OutlinedButton(
                      onPressed: () => setState(() => _hideRatio = 0.5),
                      child: const Text('إخفاء النصف')),
                  OutlinedButton(
                      onPressed: () => setState(() => _hideRatio = 1),
                      child: const Text('إخفاء الكل')),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: memorized ? Colors.green : forest),
                icon: Icon(memorized ? Icons.check_circle : Icons.school),
                label: Text(memorized
                    ? 'هذه الآية محفوظة ✓ (اضغط للإلغاء)'
                    : 'تعليم الآية كمحفوظة'),
                onPressed: () =>
                    state.toggleMemorized(surah.number, ayah.numberInSurah),
              ),
              const SizedBox(height: 10),
              Text('مجموع الآيات المعلَّمة كمحفوظة: ${state.memorized.length}',
                  textAlign: TextAlign.center),
            ],
          );
        },
      ),
    );
  }
}


/// آية يومية مختارة آليًا من نص المصحف المضمّن، وتتغير مع اليوم.
class DailyAyahPage extends StatelessWidget {
  const DailyAyahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('آية اليوم')),
      body: FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('تعذّر تحميل الآية الآن.'));
          }
          final surahs = snapshot.data!;
          final allAyahs = <(Surah, Ayah)>[
            for (final surah in surahs)
              for (final ayah in surah.ayahs) (surah, ayah),
          ];
          final today = DateTime.now();
          final dayOfYear = today.difference(DateTime(today.year)).inDays;
          final (surah, ayah) = allAyahs[dayOfYear % allAyahs.length];
          final shareText = '${ayah.text}\n\nسورة ${surah.shortName} — الآية ${ayah.numberInSurah}\nمن تطبيق طريق الهدى';
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [forest, forestLight],
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.auto_awesome, color: goldSoft, size: 34),
                    const SizedBox(height: 10),
                    Text(
                      'آية اليوم',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${today.day}/${today.month}/${today.year}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      ayah.text,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Colors.white, fontSize: 27, height: 2.0),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'سورة ${surah.shortName} • الآية ${ayah.numberInSurah}',
                      style: const TextStyle(
                        color: goldSoft, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'تذكرة يومية من القرآن الكريم. يمكنك نسخ الآية ومشاركتها، '
                'والرجوع إلى المصحف لقراءة سياقها وما قبلها وما بعدها.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.8),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: forest),
                icon: const Icon(Icons.copy),
                label: const Text('نسخ الآية'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: shareText));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ الآية ومصدرها.')));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final AppState state;
  final VoidCallback? onPrayerSettingsChanged;
  final Widget? notificationsSection;
  const SettingsPage(
      {super.key,
      required this.state,
      this.onPrayerSettingsChanged,
      this.notificationsSection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _SectionTitle('الموقع ومواقيت الصلاة'),
            ListTile(
              leading: const Icon(Icons.location_city, color: forest),
              title: Text('المدينة: ${state.cityName}'),
              subtitle: Text(
                  'الإحداثيات: ${state.lat.toStringAsFixed(4)}، ${state.lng.toStringAsFixed(4)}'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => _pickCity(context),
            ),
            ListTile(
              leading: const Icon(Icons.my_location, color: forest),
              title: const Text('استخدام موقعي الحالي (GPS)'),
              subtitle: const Text('يُطلب إذن الموقع فقط عند الضغط هنا'),
              onTap: () async {
                final error = await useGpsLocation(state);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(error ?? 'تم تحديث موقعك ومواقيت الصلاة')));
                if (error == null) onPrayerSettingsChanged?.call();
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: state.method,
              decoration: const InputDecoration(
                  labelText: 'طريقة حساب المواقيت',
                  border: OutlineInputBorder()),
              items: [
                for (final e in calculationMethods.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value))
              ],
              onChanged: (v) {
                if (v != null) {
                  state.setMethod(v);
                  onPrayerSettingsChanged?.call();
                }
              },
            ),
            SwitchListTile(
              title: const Text('العصر على المذهب الحنفي'),
              subtitle: const Text('مغلق = الجمهور (الشافعي والمالكي والحنبلي)'),
              value: state.hanafiAsr,
              onChanged: (v) {
                state.setHanafi(v);
                onPrayerSettingsChanged?.call();
              },
            ),
            if (notificationsSection != null) ...[
              const Divider(),
              const _SectionTitle('تنبيهات الصلاة'),
              notificationsSection!,
            ],
            const Divider(),
            const _SectionTitle('المظهر والقراءة'),
            SwitchListTile(
              title: const Text('الوضع الليلي'),
              subtitle: const Text('يُحفظ اختيارك على الجهاز'),
              value: state.darkMode,
              onChanged: state.setDarkMode,
            ),
            ListTile(
              leading: const Icon(Icons.format_size, color: forest),
              title: Text(
                  'حجم خط المصحف: ${state.quranFontSize.round()}'),
              subtitle: Slider(
                value: state.quranFontSize,
                min: 18,
                max: 40,
                divisions: 11,
                onChanged: state.setQuranFontSize,
              ),
            ),
            const Divider(),
            const _SectionTitle('بياناتك'),
            ListTile(
              leading: const Icon(Icons.backup, color: forest),
              title: const Text('نسخ احتياطي محلي (تصدير / استيراد)'),
              subtitle: const Text('ملف JSON عبر الحافظة، بدون أي خادم'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => BackupPage(state: state))),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: forest),
              title: const Text('الخصوصية والصلاحيات'),
              subtitle: const Text('لماذا يطلب التطبيق كل صلاحية'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const PrivacyPage())),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: forest),
              title: const Text('عن التطبيق ومصادر البيانات'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const AboutPage())),
            ),
          ],
        ),
      ),
    );
  }

  void _pickCity(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        children: [
          const ListTile(
              title: Text('اختر مدينتك',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          for (final city in egyptCities)
            ListTile(
              title: Text(city.name),
              trailing: state.cityName == city.name && !state.usingGps
                  ? const Icon(Icons.check, color: forest)
                  : null,
              onTap: () {
                state.setCity(city);
                onPrayerSettingsChanged?.call();
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(title,
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.bold, color: forest)),
      );
}

class BackupPage extends StatefulWidget {
  final AppState state;
  const BackupPage({super.key, required this.state});
  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نسخ احتياطي محلي')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'بياناتك (الإعدادات، آخر موضع قراءة، الختمة، الأذكار، السبحة، المحفوظ والعلامات) '
            'محفوظة على جهازك فقط. يمكنك نسخها كنص JSON وحفظه في أي مكان، ثم لصقه هنا لاستعادته على جهاز آخر.',
            style: TextStyle(height: 1.7),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: forest),
            icon: const Icon(Icons.copy),
            label: const Text('نسخ النسخة الاحتياطية إلى الحافظة'),
            onPressed: () async {
              final text =
                  const JsonEncoder.withIndent('  ').convert(widget.state.exportBackup());
              await Clipboard.setData(ClipboardData(text: text));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('نُسخت النسخة الاحتياطية. الصقها في ملف أو رسالة لحفظها.')));
            },
          ),
          const SizedBox(height: 24),
          const Text('استيراد نسخة سابقة:'),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'الصق نص النسخة الاحتياطية (JSON) هنا…',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.restore),
            label: const Text('استيراد واستبدال البيانات الحالية'),
            onPressed: () async {
              final data = await Clipboard.getData(Clipboard.kTextPlain);
              final text = _controller.text.trim().isNotEmpty
                  ? _controller.text.trim()
                  : (data?.text ?? '');
              final ok = widget.state.importBackup(text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? 'تم استيراد بياناتك بنجاح ✓'
                      : 'النص الملصق ليس نسخة احتياطية صالحة من طريق الهدى.')));
            },
          ),
        ],
      ),
    );
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      ('الموقع (GPS)', Icons.location_on_outlined,
          'اختياري تمامًا، ويُطلب فقط عندما تضغط «استخدام موقعي الحالي». يُستخدم لحساب مواقيت الصلاة واتجاه القبلة على جهازك، ولا يُرسل إلى أي خادم. يمكنك دائمًا اختيار مدينتك يدويًا بدلًا منه.'),
      ('الإشعارات — مرحلة ثانية، غير موجودة في هذه النسخة', Icons.notifications_outlined,
          'مخطط لها مستقبلًا لتنبيهك عند دخول وقت الصلاة محليًا دون إنترنت. هذه النسخة لا تطلب إذن الإشعارات.'),
      ('المنبّه الدقيق — مرحلة ثانية، غير موجود في هذه النسخة', Icons.alarm,
          'مخطط له مستقبلًا حتى يصل تنبيه الصلاة في وقته على أندرويد الحديث. هذه النسخة لا تطلب هذا الإذن.'),
      ('الميكروفون — مرحلة ثانية، غير موجود في هذه النسخة', Icons.mic_outlined,
          'مخطط له مستقبلًا اختياريًا لميزة التسميع التجريبية فقط، وهذه النسخة لا تطلب إذن الميكروفون ولا تسجّل صوتك. عند إضافته سيُستخدم فقط عندما تضغط زر الاستماع بنفسك. التطبيق لا يحفظ صوتك ولا يرفعه. تنبيه: خدمة التعرف على الكلام في جهازك (غالبًا من جوجل) قد تعالج الصوت وفق سياستها، وقد تحتاج إنترنت أو حزمة لغة عربية.'),
      ('الإنترنت والتنزيل', Icons.cloud_download_outlined,
          'يُستخدم الإنترنت لبثّ التلاوات وتنزيل السور التي تختارها فقط. تُحفظ التنزيلات داخل مساحة التطبيق على جهازك للاستماع دون إنترنت. لا تُرفع ملفاتك الشخصية إلى خادم.'),
      ('الاهتزاز', Icons.vibration,
          'اهتزاز خفيف عند العدّ في السبحة والأذكار وعند بلوغ الهدف.'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('الخصوصية والصلاحيات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'طريق الهدى لا يحتاج حسابًا. تُحفظ إعداداتك وملفات التلاوة التي تنزّلها محليًا على جهازك. '
            'يُستخدم الإنترنت لبثّ التلاوات وتنزيل السور التي تختارها فقط. الصلاحيات تُطلب عند الحاجة:',
            style: TextStyle(height: 1.7),
          ),
          const SizedBox(height: 12),
          for (final (title, icon, body) in items)
            Card(
              child: ListTile(
                leading: Icon(icon, color: forest),
                title: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(body, style: const TextStyle(height: 1.6)),
              ),
            ),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق والمصادر')),
      body: const ListView(
        padding: EdgeInsets.all(20),
        children: [
          Text('طريق الهدى',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: forest)),
          SizedBox(height: 6),
          Text('رفيقك اليومي للصلاة والقرآن والأذكار',
              textAlign: TextAlign.center),
          SizedBox(height: 20),
          Text('مصادر البيانات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          SizedBox(height: 8),
          Text(
            '• نص القرآن الكريم بالرسم العثماني والتفسير الميسّر: من AlQuran Cloud API '
            '(إصدارا quran-uthmani وar.muyassar)، مضمّنان في التطبيق ويعملان دون إنترنت، '
            'وقد تم التحقق آليًا من 114 سورة و6236 آية.\n'
            '• مواقيت الصلاة: حساب فلكي محلي بمكتبة adhan_dart (منقولة عن Adhan JS)، '
            'والطريقة الافتراضية هي الهيئة المصرية العامة للمساحة.\n'
            '• الأذكار: نصوص مشهورة من حصن المسلم وكتب السنة مع ذكر مصدر كل ذكر، '
            'والنصوص القرآنية فيها مأخوذة من ملف المصحف نفسه.\n'
            '• التلاوات الصوتية ومعلّم التلاوة: مرحلة ثانية مخطط لها وغير موجودة في هذه النسخة. '
            'عند إضافتها ستكون التلاوات بثًّا وتنزيلًا من Islamic Network CDN (AlQuran Cloud) '
            'دون ملفات صوتية مضمّنة، وحقوق التسجيلات لأصحابها والاستماع للاستخدام الشخصي، '
            'وسيكون معلّم التلاوة تجريبيًا لمطابقة الكلمات فقط لا حكمًا على التجويد ولا بديلًا عن معلّم.',
            style: TextStyle(height: 1.8),
          ),
        ],
      ),
    );
  }
}
