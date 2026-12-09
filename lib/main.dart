import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'adhkar_tasbeeh.dart';
import 'audio.dart';
import 'core.dart';
import 'more.dart';
import 'prayer.dart';
import 'quran.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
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
        home: MainShell(state: state),
      ),
    );
  }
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
                  ],
                );
              }),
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
