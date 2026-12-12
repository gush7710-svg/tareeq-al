import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'adhkar_tasbeeh.dart';
import 'audio.dart';
import 'branding_image.dart';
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
          appBarTheme: AppBarTheme(
            backgroundColor: forest,
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            scrolledUnderElevation: 2,
            shadowColor: forest.withValues(alpha: .18),
            titleTextStyle: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              fontFamily: 'Cairo',
            ),
            iconTheme: const IconThemeData(color: goldSoft),
            actionsIconTheme: const IconThemeData(color: goldSoft),
            shape: const Border(
              bottom: BorderSide(color: gold, width: 1.2),
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shadowColor: forest.withValues(alpha: .10),
            margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFE9E2D0), width: .7),
            ),
          ),
          // أزرار واضحة الدلالة: أساسي أخضر، ثانوي أخضر فاتح، وإجراء محايد بإطار ذهبي.
          filledButtonTheme: FilledButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.disabled) ? const Color(0xFFD7DDD8) : forest),
              foregroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.disabled) ? const Color(0xFF89928C) : Colors.white),
              elevation: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.pressed) ? 0 : 2),
              shadowColor: WidgetStatePropertyAll(forest.withValues(alpha: .22)),
              textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
              minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE8F1EB), foregroundColor: forest,
              elevation: 1, shadowColor: forest.withValues(alpha: .12),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFFD2E2D7))),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              minimumSize: const Size(48, 46),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: forest, side: const BorderSide(color: gold, width: 1.25),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              minimumSize: const Size(48, 46),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: forestLight,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              minimumSize: const Size(44, 42),
            ),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: IconButton.styleFrom(
              foregroundColor: forest, backgroundColor: const Color(0xFFEAF2EC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              minimumSize: const Size(42, 42),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: gold, foregroundColor: forest, elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(17))),
          ),
          listTileTheme: const ListTileThemeData(
            iconColor: forestLight,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          dividerTheme: const DividerThemeData(
            color: Color(0xFFE9E2D0), thickness: .8, space: 1,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: cream,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD8CBA8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD8CBA8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: gold, width: 1.8),
            ),
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF071A15),
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1D5A46), brightness: Brightness.dark),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0E2E26),
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            iconTheme: IconThemeData(color: goldSoft),
            actionsIconTheme: IconThemeData(color: goldSoft),
            shape: Border(bottom: BorderSide(color: gold, width: 1.2)),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: gold, foregroundColor: const Color(0xFF102D24),
              disabledBackgroundColor: const Color(0xFF35483F), disabledForegroundColor: const Color(0xFF829087),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              minimumSize: const Size(48, 48),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25483B), foregroundColor: Colors.white,
              elevation: 1, textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFF416452))),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              minimumSize: const Size(48, 46),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: goldSoft, side: const BorderSide(color: goldSoft, width: 1.25),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              minimumSize: const Size(48, 46),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: goldSoft,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: IconButton.styleFrom(foregroundColor: goldSoft, backgroundColor: const Color(0xFF1B3B30),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)), minimumSize: const Size(42, 42)),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: gold, foregroundColor: Color(0xFF102D24), elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(17))),
          ),
          listTileTheme: const ListTileThemeData(
            iconColor: goldSoft,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          dividerTheme: const DividerThemeData(
            color: Color(0xFF29483D), thickness: .8, space: 1,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xFF0B241D),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: const Color(0xFF102D24),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF102D24),
            shadowColor: Colors.black.withValues(alpha: .18),
            elevation: 1,
            margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFF35564A), width: .7),
            ),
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
                          child: Image.memory(base64Decode(tareeqAlhudaEmblemBase64),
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
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? (Theme.of(context).brightness == Brightness.dark ? goldSoft : forest)
                : (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF9BAFA5) : const Color(0xFF7B827D)),
          )),
        ),
        child: NavigationBar(
        height: 76,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF0B241D) : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: Colors.black.withValues(alpha: .12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? (Theme.of(context).brightness == Brightness.dark ? goldSoft : forest)
              : (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF9BAFA5) : const Color(0xFF7B827D)),
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.bold : FontWeight.w500,
          fontSize: 11,
        )),
        selectedIndex: _selected,
        onDestinationSelected: (v) => setState(() => _selected = v),
        indicatorColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF25483B) : const Color(0xFFE7EFE9),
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
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HeroAction({required this.label, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .13),
    borderRadius: BorderRadius.circular(13),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(13),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: const Color(0xFFE8CC82), size: 17),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
        ])),
    ),
  );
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
            expandedHeight: 104,
            toolbarHeight: 62,
            backgroundColor: forest,
            actions: [
              IconButton(
                tooltip: 'البحث في طريق الهدى',
                icon: const Icon(Icons.search_rounded, color: Colors.white, size: 25),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => GlobalSearchPage(state: state),
                )),
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsetsDirectional.only(start: 18, bottom: 15),
              title: Row(mainAxisSize: MainAxisSize.min, children: [
                Image.memory(base64Decode(tareeqAlhudaEmblemBase64),
                  width: 34, height: 34, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.mosque, color: goldSoft, size: 30)),
                const SizedBox(width: 8),
                const Text('طريق الهدى', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              ]),
              background: const DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topRight, end: Alignment.bottomLeft,
                  colors: [Color(0xFF174C3E), Color(0xFF0D332A)])),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              Container(
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [Color(0xFF087A50), Color(0xFF06432F), Color(0xFF062D25)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFD7B85E).withValues(alpha: .55)),
                  boxShadow: [BoxShadow(color: forest.withValues(alpha: .18), blurRadius: 22, offset: const Offset(0, 10))],
                ),
                child: Stack(children: [
                  PositionedDirectional(end: -28, top: -38, child: Container(
                    width: 150, height: 150,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: .10), width: 18)),
                  )),
                  PositionedDirectional(end: 28, bottom: -64, child: Icon(Icons.mosque_rounded,
                    size: 170, color: Colors.white.withValues(alpha: .075))),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(width: 42, height: 42,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.wb_twilight_rounded, color: Color(0xFFE8CC82), size: 25)),
                      const SizedBox(width: 11),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('طريق الهدى', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                        SizedBox(height: 2),
                        Text('رفيقك إلى الطمأنينة كل يوم', style: TextStyle(color: Color(0xFFD7E9DF), fontSize: 12)),
                      ])),
                      const Icon(Icons.auto_awesome, color: Color(0xFFE8CC82), size: 22),
                    ]),
                    const SizedBox(height: 23),
                    const Text('السلام عليكم ورحمة الله وبركاته',
                      style: TextStyle(fontSize: 18, height: 1.5, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 5),
                    const Text('ابدأ يومك بذكر الله، واجعل للقرآن والصلاة نصيبًا من وقتك.',
                      style: TextStyle(fontSize: 12, height: 1.7, color: Color(0xFFD7E9DF))),
                    const SizedBox(height: 17),
                    Wrap(spacing: 9, runSpacing: 8, children: [
                      _HeroAction(label: 'افتح المصحف', icon: Icons.menu_book_rounded, onTap: () => goToTab(1)),
                      _HeroAction(label: 'الأذكار', icon: Icons.favorite_rounded, onTap: () => goToTab(2)),
                    ]),
                  ]),
                ]),
              ),
              const SizedBox(height: 14),
              PrayerTimesCard(state: state),
              const SizedBox(height: 14),
              _DailyJourneyCard(state: state),
              const SizedBox(height: 18),
              Text('أقسام التطبيق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
              const SizedBox(height: 10),
              LayoutBuilder(builder: (context, constraints) {
                final cols = constraints.maxWidth > 600 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.42,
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

class _SearchEntry {
  final String title;
  final String subtitle;
  final String keywords;
  final IconData icon;
  final Widget Function() page;
  const _SearchEntry(this.title, this.subtitle, this.keywords, this.icon, this.page);
}

class GlobalSearchPage extends StatefulWidget {
  final AppState state;
  const GlobalSearchPage({super.key, required this.state});

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  List<_SearchEntry> get _entries => [
    _SearchEntry('القرآن الكريم', 'المصحف والبحث في الآيات', 'قرآن مصحف سور آيات تلاوة', Icons.menu_book,
      () => QuranPage(state: widget.state)),
    _SearchEntry('التلاوات والقراء', 'استمع واختر القارئ والسورة', 'صوت تلاوات قراء مشاري حصري منشاوي', Icons.headphones,
      () => AudioPage(state: widget.state)),
    _SearchEntry('الأذكار', 'أذكار الصباح والمساء وبعد الصلاة', 'ذكر أذكار صباح مساء', Icons.favorite,
      () => AdhkarPage(state: widget.state)),
    _SearchEntry('السبحة الإلكترونية', 'عداد التسبيح والاستغفار', 'سبحة تسبيح استغفار', Icons.fingerprint,
      () => TasbeehPage(state: widget.state)),
    _SearchEntry('الأدعية', 'أدعية مرتبة للقراءة', 'دعاء أدعية مأثورة', Icons.volunteer_activism,
      () => const SupplicationsPage()),
    _SearchEntry('الأحاديث', 'مكتبة الأحاديث المتاحة', 'حديث أحاديث نبوية', Icons.auto_stories,
      () => const HadithLibraryPage()),
    _SearchEntry('أسماء الله الحسنى', 'الأسماء ومعانيها', 'الله أسماء حسنى', Icons.star,
      () => const AllahNamesPage()),
    _SearchEntry('المكتبة الإسلامية', 'السيرة والقصص والشخصيات', 'مكتبة سيرة قصص علماء', Icons.local_library,
      () => const IslamicLibraryPage()),
    _SearchEntry('ركن الأطفال', 'التعلم والقصص والاختبارات', 'أطفال حروف قصص وضوء صلاة', Icons.child_care,
      () => const KidsPage()),
    _SearchEntry('اتجاه القبلة', 'تحديد اتجاه القبلة بالبوصلة', 'قبلة كعبة بوصلة', Icons.explore,
      () => QiblaPage(state: widget.state)),
    _SearchEntry('الختمة والورد', 'تابع تقدم القراءة', 'ختمة ورد قراءة حفظ', Icons.bookmark,
      () => KhatmaPage(state: widget.state)),
    _SearchEntry('يومي مع الله', 'متابعة الأعمال اليومية', 'يومي صلاة متابعة إنجاز', Icons.today,
      () => DailyJourneyPage(state: widget.state)),
    _SearchEntry('مراجعة الحفظ', 'مراجعة تدريجية لما تحفظه', 'حفظ مراجعة تسميع', Icons.school,
      () => MemorizationPage(state: widget.state)),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rawQuery = _query.trim();
    final q = normalizeArabic(rawQuery).toLowerCase();
    final queryTerms = q.split(' ').where((part) => part.isNotEmpty).toList();
    final results = _entries.where((e) {
      if (q.isEmpty) return true;
      final searchable = normalizeArabic(
        '${e.title} ${e.subtitle} ${e.keywords}',
      ).toLowerCase();
      // يطابق كل كلمات البحث حتى لو اختلف ترتيبها أو كُتبت الهمزات/التشكيل.
      return queryTerms.every((term) => searchable.contains(term));
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('البحث في طريق الهدى')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textDirection: TextDirection.rtl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث عن القرآن أو الأذكار أو المكتبة الإسلامية...',
              prefixIcon: const Icon(Icons.search, color: forest),
              suffixIcon: _query.isEmpty ? null : IconButton(
                tooltip: 'مسح البحث', icon: const Icon(Icons.close),
                onPressed: () { _controller.clear(); setState(() => _query = ''); },
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: gold.withValues(alpha: .5))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: gold.withValues(alpha: .5))),
            ),
          ),
        ),
        if (rawQuery.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'عدد النتائج: ${results.length}',
                textDirection: TextDirection.rtl,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        Expanded(child: results.isEmpty
          ? const Center(child: Text('لا توجد نتائج مطابقة. جرّب كلمة أخرى.'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 5),
              itemBuilder: (context, index) {
                final e = results[index];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: gold.withValues(alpha: .22))),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: forest.withValues(alpha: .10), child: Icon(e.icon, color: forest)),
                    title: Text(e.title, textDirection: TextDirection.rtl, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(e.subtitle, textDirection: TextDirection.rtl),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => e.page())),
                  ),
                );
              },
            )),
      ]),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF174D3D), Color(0xFF0B3027)],
            ),
            border: Border.all(color: gold.withValues(alpha: .48), width: 1),
            boxShadow: [
              BoxShadow(
                color: forest.withValues(alpha: .12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: .16),
                    shape: BoxShape.circle,
                    border: Border.all(color: gold.withValues(alpha: .55)),
                  ),
                  child: Icon(icon, color: goldSoft, size: 24),
                ),
                const SizedBox(height: 9),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                    )),
                const SizedBox(height: 3),
                Text(subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.35,
                      color: Color(0xFFD7E7DE),
                    )),
              ],
            ),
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
