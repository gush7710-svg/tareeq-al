import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'adhkar_tasbeeh.dart';
import 'branding_image.dart';
import 'audio.dart';
import 'core.dart';
import 'more.dart';
import 'prayer.dart';
import 'quran.dart';
import 'notifications.dart';
import 'asma_ul_husna.dart';
import 'supplications_hadith.dart';
import 'daily_hadith.dart';
import 'kids.dart';
import 'islamic_library.dart';
import 'nasheed_library.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  await PrayerNotifications.init();
  if (state.notificationsEnabled) {
    await PrayerNotifications.schedule(state);
  }
  runApp(ZadAlMuslimApp(state: state));
}

class ZadAlMuslimApp extends StatelessWidget {
  final AppState state;
  const ZadAlMuslimApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'طريق الهدى',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: cream,
          colorScheme: ColorScheme.fromSeed(
              seedColor: forest, brightness: Brightness.light),
          appBarTheme: const AppBarTheme(
            backgroundColor: forest,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF0C1F1A),
          colorScheme: ColorScheme.fromSeed(
              seedColor: forest, brightness: Brightness.dark),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0E2E26),
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
        themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
        home: SplashGate(state: state),
      ),
    );
  }
}


class SplashGate extends StatefulWidget {
  final AppState state;
  const SplashGate({super.key, required this.state});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _reveal;
  late final Animation<double> _glow;
  bool _showHome = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    _reveal = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _glow = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.35, 1, curve: Curves.easeInOut),
    );
    _controller.forward();
    Future<void>.delayed(const Duration(milliseconds: 2550), () {
      if (mounted) setState(() => _showHome = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showHome) return MainShell(state: widget.state);
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -.22),
              radius: 1.15,
              colors: [Color(0xFF205B49), Color(0xFF0B3027), Color(0xFF061B17)],
              stops: [0, .58, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _HudaPatternPainter(progress: _reveal.value),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 230,
                      height: 245,
                      child: Opacity(
                        opacity: _reveal.value,
                        child: Transform.scale(
                          scale: .92 + (.08 * _reveal.value),
                          child: Image.memory(
                            base64Decode(tareeqAlhudaEmblemBase64),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.mosque,
                                    size: 150, color: Color(0xFFE5C77A)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Opacity(
                      opacity: _reveal.value,
                      child: Transform.translate(
                        offset: Offset(0, 18 * (1 - _reveal.value)),
                        child: Column(
                          children: [
                            const Text(
                              'طريق الهدى',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: Color(0xFFFFF8E8),
                                fontSize: 37,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .2,
                                shadows: [
                                  Shadow(color: Color(0x6658D5A1), blurRadius: 22),
                                ],
                              ),
                            ),
                            const SizedBox(height: 11),
                            Container(
                              width: 94,
                              height: 1.4,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [
                                  Colors.transparent,
                                  Color(0xFFE5C77A),
                                  Colors.transparent,
                                ]),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 13),
                            const Text(
                              'خطوة نور… كل يوم',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: Color(0xFFE8D6A4),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                letterSpacing: .4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 38),
                    Opacity(
                      opacity: _glow.value,
                      child: const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.7,
                          color: Color(0xFFE5C77A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 34,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: _glow.value * .8,
                  child: const Text(
                    'القرآن • الصلاة • الذكر',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      color: Color(0xFFB8CFC3),
                      fontSize: 11,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HudaPatternPainter extends CustomPainter {
  final double progress;
  const _HudaPatternPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7
      ..color = const Color(0xFFE5C77A).withValues(alpha: .10 * progress);
    const step = 46.0;
    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final path = Path()
          ..moveTo(x, y - 12)
          ..lineTo(x + 12, y)
          ..lineTo(x, y + 12)
          ..lineTo(x - 12, y)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawCircle(Offset(x, y), 2.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HudaPatternPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class MainShell extends StatefulWidget {
  final AppState state;
  const MainShell({super.key, required this.state});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pages = [
      HomePage(state: state, goToTab: (i) => setState(() => _selected = i)),
      QuranPage(state: state),
      AdhkarPage(state: state),
      TasbeehPage(state: state),
      MorePage(state: state),
    ];
    return Scaffold(
      body: SafeArea(child: pages[_selected]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (v) => setState(() => _selected = v),
        indicatorColor: gold.withValues(alpha: 0.30),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'القرآن'),
          NavigationDestination(
              icon: Icon(Icons.favorite_outline),
              selectedIcon: Icon(Icons.favorite),
              label: 'الأذكار'),
          NavigationDestination(
              icon: Icon(Icons.fingerprint),
              selectedIcon: Icon(Icons.fingerprint),
              label: 'السبحة'),
          NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz),
              label: 'المزيد'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final AppState state;
  final void Function(int) goToTab;
  const HomePage({super.key, required this.state, required this.goToTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: forest,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('طريق الهدى',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [forest, forestLight],
                  ),
                ),
                child: const Center(
                    child: Icon(Icons.mosque_outlined,
                        size: 68, color: goldSoft)),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              const Text('السلام عليكم ورحمة الله وبركاته',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: forest)),
              const SizedBox(height: 4),
              const Text('اجعل يومك عامرًا بالصلاة والذكر والقرآن'),
              const SizedBox(height: 16),
              PrayerTimesCard(state: state),
              const SizedBox(height: 14),
              _DailyJourneyCard(state: state),
              const SizedBox(height: 18),
              const Text('ابدأ عبادتك',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: forest)),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, constraints) {
                final cols = constraints.maxWidth > 600 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                  children: [
                    _FeatureTile(
                        icon: Icons.auto_awesome,
                        title: 'آية اليوم',
                        subtitle: 'تذكرة قرآنية يومية',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const DailyAyahPage()))),
                    _FeatureTile(
                        icon: Icons.menu_book,
                        title: 'المصحف الشريف',
                        subtitle: 'القرآن كاملًا دون إنترنت',
                        onTap: () => goToTab(1)),
                    _FeatureTile(
                        icon: Icons.favorite,
                        title: 'الأذكار اليومية',
                        subtitle: 'صباح ومساء وبعد الصلاة',
                        onTap: () => goToTab(2)),
                    _FeatureTile(
                        icon: Icons.explore,
                        title: 'اتجاه القبلة',
                        subtitle: 'بوصلة وزاوية دقيقة',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => QiblaPage(state: state)))),
                    _FeatureTile(
                        icon: Icons.fingerprint,
                        title: 'السبحة',
                        subtitle: 'عدّاد يحفظ عددك',
                        onTap: () => goToTab(3)),
                    _FeatureTile(
                        icon: Icons.auto_stories,
                        title: 'الختمة والورد',
                        subtitle: 'تابع تقدمك اليومي',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => KhatmaPage(state: state)))),
                    _FeatureTile(
                        icon: Icons.school,
                        title: 'مراجعة الحفظ',
                        subtitle: 'تسميع وإخفاء تدريجي',
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    MemorizationPage(state: state)))),
                    _FeatureTile(
                        icon: Icons.menu_book_outlined,
                        title: 'المكتبة الإسلامية',
                        subtitle: 'السيرة والقصص والشخصيات',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const IslamicLibraryPage()))),
                    _FeatureTile(
                        icon: Icons.child_care,
                        title: 'ركن الأطفال',
                        subtitle: 'الحروف والتعلم والاختبارات',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KidsPage()))),
                    _FeatureTile(
                        icon: Icons.auto_awesome,
                        title: 'أسماء الله الحسنى',
                        subtitle: 'الأسماء ومعانيها',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AllahNamesPage()))),
                    _FeatureTile(
                        icon: Icons.volunteer_activism,
                        title: 'الأدعية',
                        subtitle: 'أدعية قرآنية مرتبة',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupplicationsPage()))),
                    _FeatureTile(
                        icon: Icons.menu_book,
                        title: 'مكتبة الأحاديث',
                        subtitle: 'أحاديث مصنفة للقراءة',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HadithLibraryPage()))),
                    _FeatureTile(
                        icon: Icons.library_music,
                        title: 'مكتبة الأناشيد',
                        subtitle: 'تصفح الأناشيد المتاحة',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NasheedLibraryPage()))),
                    _FeatureTile(
                        icon: Icons.today,
                        title: 'يومي مع الله',
                        subtitle: 'متابعة يومية للأعمال',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DailyJourneyPage(state: state)))),
                  ],
                );
              }),
              const SizedBox(height: 14),
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => AudioPage(state: state))),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [forest, forestLight],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                    ),
                    child: const Row(children: [
                      CircleAvatar(
                        backgroundColor: Color(0x33FFFFFF),
                        child: Icon(Icons.headphones, color: goldSoft),
                      ),
                      SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('استمع إلى القرآن', style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 3),
                          Text('اختر القارئ والسورة من مكتبة التلاوات',
                            style: TextStyle(color: Color(0xFFDCE9E2), fontSize: 12)),
                        ],
                      )),
                      Icon(Icons.play_circle_fill, color: goldSoft, size: 32),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('وردك اليومي',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: forest)),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.auto_stories, color: forest),
                  title: Text(
                      'قرأت اليوم ${state.todayReadAyahs} من ${state.dailyGoalAyahs} آية'),
                  subtitle: Text(
                      'آخر موضع: سورة ${state.lastSurah} — الآية ${state.lastAyah} • الختمة ${(khatmaProgress(state.highestGlobalAyah) * 100).toStringAsFixed(1)}٪'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => KhatmaPage(state: state))),
                ),
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ],
      ),
    );
  }
}

class _DailyJourneyCard extends StatelessWidget {
  final AppState state;
  const _DailyJourneyCard({required this.state});

  static const items = <(String, String, IconData)>[
    ('fajr', 'الفجر', Icons.wb_twilight),
    ('dhuhr', 'الظهر', Icons.wb_sunny_outlined),
    ('asr', 'العصر', Icons.sunny),
    ('maghrib', 'المغرب', Icons.nights_stay_outlined),
    ('isha', 'العشاء', Icons.nights_stay_outlined),
    ('quran', 'ورد القرآن', Icons.menu_book),
    ('adhkar', 'الأذكار', Icons.favorite_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final done = state.worshipLog.length;
    final progress = done / items.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.volunteer_activism, color: forest),
            const SizedBox(width: 8),
            const Expanded(child: Text('رحلتك اليوم', style: TextStyle(
              color: forest, fontWeight: FontWeight.bold, fontSize: 17))),
            Text('$done/${items.length}', style: const TextStyle(
              color: forest, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
            value: progress, minHeight: 8, backgroundColor: gold.withValues(alpha: .16),
            color: forestLight)),
          const SizedBox(height: 8),
          const Text('علّم ما أنجزته بنفسك؛ هذا سجل شخصي لمتابعة يومك.',
            style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: [
            for (final item in items)
              FilterChip(
                avatar: Icon(item.$3, size: 17,
                  color: state.worshipLog.contains(item.$1) ? Colors.white : forest),
                label: Text(item.$2),
                selected: state.worshipLog.contains(item.$1),
                showCheckmark: true,
                selectedColor: forest,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: state.worshipLog.contains(item.$1) ? Colors.white : null,
                  fontWeight: FontWeight.w600),
                onSelected: (_) => state.toggleWorshipLog(item.$1),
              ),
          ]),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(children: [
            const Expanded(child: Text('ملخص آخر 7 أيام',
              style: TextStyle(fontWeight: FontWeight.bold, color: forest))),
            Text('من 0 إلى ${items.length} أعمال يوميًا',
              style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ]),
          const SizedBox(height: 10),
          SizedBox(height: 72, child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${state.weeklyWorshipCounts[i]}',
                        style: const TextStyle(fontSize: 10, color: forest)),
                      const SizedBox(height: 3),
                      Container(height: 8 + 42 * state.weeklyWorshipCounts[i] / items.length,
                        decoration: BoxDecoration(color: forestLight,
                          borderRadius: BorderRadius.circular(8))),
                      const SizedBox(height: 4),
                      Text(['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'][i],
                        style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                )),
            ],
          )),
          const Text('السجل شخصي واختياري، ولا يُعد إثباتًا لأداء العبادة.',
            style: TextStyle(fontSize: 10, color: Colors.grey)),
        ]),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _FeatureTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: forest, size: 30),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: forest)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).textTheme.bodySmall?.color)),
            ],
          ),
        ),
      ),
    );
  }
}

class MorePage extends StatelessWidget {
  final AppState state;
  const MorePage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, Widget)>[
      (Icons.auto_awesome, 'آية اليوم', 'تذكرة قرآنية يومية قابلة للنسخ',
          const DailyAyahPage()),
      (Icons.headphones, 'استمع للقرآن', 'اختر القارئ والسورة واستمع أو نزّلها',
          AudioPage(state: state)),
      (Icons.explore, 'اتجاه القبلة', 'بوصلة الجهاز وزاوية القبلة',
          QiblaPage(state: state)),
      (Icons.auto_stories, 'الختمة والورد اليومي', 'تقدمك وهدفك اليومي',
          KhatmaPage(state: state)),
      (Icons.school, 'مراجعة الحفظ والتسميع', 'إخفاء تدريجي وتعليم المحفوظ',
          MemorizationPage(state: state)),
      (Icons.settings, 'الإعدادات', 'المدينة والمواقيت والمظهر والبيانات',
          SettingsPage(state: state)),
      (Icons.privacy_tip_outlined, 'الخصوصية والصلاحيات',
          'لماذا يطلب التطبيق كل صلاحية', const PrivacyPage()),
      (Icons.info_outline, 'عن التطبيق والمصادر', 'مصادر القرآن والأذكار والبيانات',
          const AboutPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (icon, title, subtitle, page) in items)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: forest,
                  child: Icon(icon, color: goldSoft),
                ),
                title: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(subtitle),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => page)),
              ),
            ),
        ],
      ),
    );
  }
}
