import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core.dart';

/// ركن تعليمي مبسط للأطفال. التقدم محفوظ محليًا على الجهاز فقط.
class KidsPage extends StatefulWidget {
  const KidsPage({super.key});
  @override
  State<KidsPage> createState() => _KidsPageState();
}

class _KidsPageState extends State<KidsPage> {
  static const _progressKey = 'kids_progress_v2';
  static const _starsKey = 'kids_stars_v2';
  static const _parentPinKey = 'kids_parent_pin_v1';
  final FlutterTts _tts = FlutterTts();
  List<Map<String, dynamic>> _shortSurahs = [];
  bool _speaking = false;

  int _letterIndex = 0;
  int _questionIndex = 0;
  int _score = 0;
  int _stars = 0;
  bool _answered = false;
  int? _selectedAnswer;
  bool _loading = true;
  final Set<String> _completed = <String>{};

  static const List<(String, String)> _letters = [
    ('أ', 'أَسَد'), ('ب', 'بَاب'), ('ت', 'تُفَّاح'), ('ث', 'ثَعْلَب'),
    ('ج', 'جَمَل'), ('ح', 'حِصَان'), ('خ', 'خُبْز'), ('د', 'دِيك'),
    ('ذ', 'ذُرَّة'), ('ر', 'رُمَّان'), ('ز', 'زَهْرَة'), ('س', 'سَمَكَة'),
    ('ش', 'شَمْس'), ('ص', 'صَقْر'), ('ض', 'ضِفْدَع'), ('ط', 'طَائِر'),
    ('ظ', 'ظَرْف'), ('ع', 'عِنَب'), ('غ', 'غَزَال'), ('ف', 'فِيل'),
    ('ق', 'قَمَر'), ('ك', 'كِتَاب'), ('ل', 'لَيْمُون'), ('م', 'مَوْز'),
    ('ن', 'نَجْم'), ('هـ', 'هِلال'), ('و', 'وَرْد'), ('ي', 'يَد'),
  ];

  static const List<(String, String)> _stories = [
    ('آدم عليه السلام', 'خلق الله آدم وعلّمه، ثم تاب الله عليه. نتعلم من قصته الرجوع إلى الله إذا أخطأنا.'),
    ('نوح عليه السلام', 'دعا نوح قومه إلى عبادة الله وصبر طويلًا، ونجّاه الله ومن آمن معه. نتعلم الصبر والثبات.'),
    ('إبراهيم عليه السلام', 'دعا إبراهيم إلى توحيد الله وصبر على الابتلاء. نتعلم الإيمان والتوكل على الله.'),
    ('يوسف عليه السلام', 'مرّ يوسف بابتلاءات كثيرة، فصبر وعفا. نتعلم العفة والصبر وحسن العفو.'),
    ('موسى عليه السلام', 'أرسل الله موسى إلى فرعون وأيّده بالآيات ونجّاه ومن آمن معه. نتعلم الشجاعة والثقة بالله.'),
    ('يونس عليه السلام', 'دعا يونس ربّه في الظلمات فاستجاب الله له ونجّاه. نتعلم الدعاء وعدم اليأس.'),
    ('محمد ﷺ', 'خاتم الأنبياء، أرسله الله رحمة للعالمين ودعا إلى التوحيد ومكارم الأخلاق. نتعلم الصدق والرحمة.'),
  ];

  static const List<(String, String)> _pillars = [
    ('الشهادتان', 'أشهد أن لا إله إلا الله، وأشهد أن محمدًا رسول الله.'),
    ('إقامة الصلاة', 'نحافظ على الصلوات ونتعلم أداءها مع أهلنا.'),
    ('إيتاء الزكاة', 'نتعلم مساعدة المحتاجين، والزكاة لها أحكامها.'),
    ('صوم رمضان', 'نصوم رمضان عندما نكون قادرين وبحسب توجيه أهلنا.'),
    ('حج البيت', 'الحج إلى الكعبة لمن استطاع إليه سبيلًا.'),
  ];

  static const List<(String, String)> _manners = [
    ('الصدق', 'أقول الحقيقة ولا أكذب.'),
    ('الأمانة', 'أحافظ على ما اؤتمنت عليه وأرد الحقوق.'),
    ('الرحمة', 'أرفق بالصغير وأحترم الكبير وأحسن إلى الحيوان.'),
    ('بر الوالدين', 'أتحدث مع والديّ بأدب وأساعدهما.'),
    ('النظافة', 'أحافظ على نظافة جسمي وملابسي ومكاني.'),
    ('الشكر', 'أحمد الله وأشكر من أحسن إليّ.'),
    ('الاستئذان', 'أستأذن قبل الدخول وآخذ إذن أهلي.'),
  ];

  static const List<(String, String)> _wudu = [
    ('النية والتسمية', 'أنوي الوضوء بقلبي وأقول: بسم الله.'),
    ('غسل الكفين', 'أغسل كفّيّ.'),
    ('المضمضة والاستنشاق', 'أتمضمض وأستنشق بلطف ثم أستنثر.'),
    ('غسل الوجه', 'أغسل وجهي جيدًا.'),
    ('غسل اليدين', 'أغسل اليد اليمنى ثم اليسرى إلى المرفقين.'),
    ('مسح الرأس والأذنين', 'أمسح رأسي وأذنيّ.'),
    ('غسل القدمين', 'أغسل القدم اليمنى ثم اليسرى مع الكعبين.'),
  ];

  static const List<(String, String)> _prayer = [
    ('استقبال القبلة', 'أتجه إلى القبلة وأستحضر نية الصلاة في قلبي.'),
    ('تكبيرة الإحرام', 'أقول: الله أكبر.'),
    ('القيام والقراءة', 'أقرأ الفاتحة وما تيسر من القرآن في موضع القراءة.'),
    ('الركوع', 'أركع وأقول: سبحان ربي العظيم.'),
    ('الاعتدال', 'أرفع من الركوع وأحمد الله.'),
    ('السجود', 'أسجد وأقول: سبحان ربي الأعلى.'),
    ('الجلوس بين السجدتين', 'أجلس ثم أسجد السجدة الثانية.'),
    ('إتمام الصلاة', 'أكمل الركعات وأجلس للتشهد.'),
    ('السلام', 'أختم الصلاة بالتسليم.'),
  ];

  static const List<(String, List<String>, int)> _questions = [
    ('من خاتم الأنبياء؟', ['موسى عليه السلام', 'محمد ﷺ', 'نوح عليه السلام'], 1),
    ('من النبي الذي صنع السفينة؟', ['نوح عليه السلام', 'يوسف عليه السلام', 'يونس عليه السلام'], 0),
    ('ما الخلق الذي نتعلمه من قصة يوسف؟', ['الكبر', 'العفو والصبر', 'الغضب'], 1),
    ('إلى من نلجأ بالدعاء؟', ['إلى الله', 'إلى النجوم', 'إلى الأشجار'], 0),
    ('كم عدد أركان الإسلام؟', ['ثلاثة', 'خمسة', 'سبعة'], 1),
    ('ما أول خطوة نتعلمها في الوضوء؟', ['النية والتسمية', 'غسل القدمين', 'مسح الرأس'], 0),
    ('ماذا نقول عند بدء الطعام؟', ['الحمد لله', 'بسم الله', 'السلام عليكم'], 1),
    ('أي خلق يعني قول الحقيقة؟', ['الصدق', 'الحسد', 'الكسل'], 0),
    ('في أي شهر يصوم المسلمون؟', ['شوال', 'رمضان', 'محرم فقط'], 1),
    ('ماذا نفعل قبل دخول غرفة مغلقة؟', ['ندخل مباشرة', 'نستأذن', 'نصرخ'], 1),
    ('ما كتاب المسلمين؟', ['القرآن الكريم', 'كتاب الحساب', 'كتاب القصص فقط'], 0),
    ('كيف نعامل الحيوان؟', ['بالقسوة', 'بالرحمة', 'بالإهمال'], 1),
  ];

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _loadShortSurahs();
    _tts.setLanguage('ar-SA');
    _tts.setSpeechRate(0.38);
    _tts.setPitch(1.0);
    _tts.setStartHandler(() { if (mounted) setState(() => _speaking = true); });
    _tts.setCompletionHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setErrorHandler((_) { if (mounted) setState(() => _speaking = false); });
  }

  Future<void> _loadShortSurahs() async {
    try {
      final raw = await rootBundle.loadString('assets/data/quran_uthmani.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final all = (decoded['surahs'] as List).cast<Map<String, dynamic>>();
      const wanted = {1, 108, 112, 113, 114};
      if (!mounted) return;
      setState(() => _shortSurahs = all.where((s) => wanted.contains(s['number'])).toList());
    } catch (_) {
      if (mounted) setState(() => _shortSurahs = []);
    }
  }

  Future<void> _speak(String text) async {
    try { await _tts.stop(); await _tts.speak(text); } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تشغيل النطق على هذا الجهاز.')));
    }
  }

  Future<void> _stopSpeech() async { await _tts.stop(); if (mounted) setState(() => _speaking = false); }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _completed.addAll(prefs.getStringList(_progressKey) ?? const []);
      _stars = prefs.getInt(_starsKey) ?? 0;
      _loading = false;
    });
  }

  Future<void> _complete(String id) async {
    if (_completed.contains(id)) return;
    setState(() {
      _completed.add(id);
      _stars++;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_progressKey, _completed.toList());
    await prefs.setInt(_starsKey, _stars);
  }

  Future<bool> _confirmParent() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(_parentPinKey);
    final pin = TextEditingController();
    final isSetup = savedPin == null;

    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('خاص بولي الأمر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(isSetup ? 'أنشئ رقمًا سريًا من 4 أرقام لولي الأمر.' : 'أدخل الرقم السري لولي الأمر.'),
            const SizedBox(height: 12),
            TextField(controller: pin, autofocus: true, keyboardType: TextInputType.number, maxLength: 4, obscureText: true, textAlign: TextAlign.center, decoration: const InputDecoration(labelText: 'الرقم السري')),

          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, pin.text.trim().length == 4 && (isSetup || pin.text.trim() == savedPin)), child: Text(isSetup ? 'حفظ الرقم السري' : 'تحقق')),
        ],
      ),
    );
    if (accepted == true && isSetup) await prefs.setString(_parentPinKey, pin.text.trim());
    pin.dispose();
    if (accepted != true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لم يتم التحقق. لم يتغير تقدم الطفل.')),
      );
    }
    return accepted == true;
  }

  Future<void> _resetProgress() async {
    if (!await _confirmParent()) return;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إعادة ضبط التقدم؟'),
        content: const Text('سيُحذف تقدم التعلم والنجوم المحفوظة على هذا الجهاز.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('إعادة الضبط')),
        ],
      ),
    );
    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
    await prefs.remove(_starsKey);
    if (!mounted) return;
    setState(() {
      _completed.clear();
      _stars = 0;
      _questionIndex = 0;
      _score = 0;
      _answered = false;
      _selectedAnswer = null;
    });
  }

  @override
  void dispose() { _tts.stop(); _tts.setCompletionHandler(() {}); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final modules = const ['letters', 'stories', 'pillars', 'manners', 'wudu', 'prayer', 'quiz', 'game', 'surahs'];
    final progress = modules.where(_completed.contains).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('عالم الأطفال'),
        actions: [IconButton(tooltip: 'منطقة ولي الأمر', onPressed: _loading ? null : _parentArea, icon: const Icon(Icons.lock_outline)), IconButton(tooltip: 'إعادة ضبط التقدم', onPressed: _loading ? null : _resetProgress, icon: const Icon(Icons.restart_alt))],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _hero(progress, modules.length),
                const SizedBox(height: 14),
                _progressCard(progress, modules.length),
                _levelsCard(),
                const SizedBox(height: 14),
                _moduleCard(Icons.abc_rounded, 'الحروف الهجائية', '28 حرفًا مع أمثلة وبطاقات تفاعلية', 'letters', _lettersLesson()),
                _moduleCard(Icons.auto_stories, 'قصص الأنبياء', 'سبع قصص مختصرة ودروس نتعلمها', 'stories', _storiesLesson()),
                _moduleCard(Icons.mosque_outlined, 'أركان الإسلام', 'نتعرف على أركان الإسلام الخمسة', 'pillars', _listLesson(_pillars, 'pillars')),
                _moduleCard(Icons.favorite_outline, 'الأخلاق والآداب', 'الصدق والرحمة والأمانة وبر الوالدين', 'manners', _listLesson(_manners, 'manners')),
                _moduleCard(Icons.water_drop_outlined, 'تعلم الوضوء', 'خطوات مبسطة مع قائمة متابعة', 'wudu', _stepsLesson(_wudu, 'wudu', 'نتوضأ بهدوء ونحافظ على الماء. تعلّم مع ولي أمرك.')),
                _moduleCard(Icons.mosque, 'تعلم الصلاة', 'ترتيب مبسط للصلاة', 'prayer', _stepsLesson(_prayer, 'prayer', 'تعلّم التطبيق العملي مع ولي أمرك أو معلّم موثوق.')),
                _moduleCard(Icons.quiz_outlined, 'اختبر معلوماتك', '12 سؤالًا مع نتيجة ونجمة عند الإكمال', 'quiz', _quizLesson()),
                _moduleCard(Icons.extension_rounded, 'لعبة ترتيب الحروف', 'اسحب الحروف إلى أماكنها الصحيحة لتكوين الكلمة', 'game', _dragGame()),
                _moduleCard(Icons.menu_book_rounded, 'قصار السور والتلاوة', 'الفاتحة والإخلاص والفلق والناس والكوثر من نص المصحف المضمّن', 'surahs', _surahLesson()),
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: forest, child: Icon(Icons.menu_book, color: goldSoft)),
                    title: const Text('القرآن الكريم', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('افتح المصحف من قسم القرآن واقرأ مع ولي أمرك.'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(height: 8),
                const Card(child: Padding(padding: EdgeInsets.all(14), child: Text(
                  'للطفل وولي الأمر: هذا محتوى تعليمي مبسط، وليس بديلًا عن التعلّم مع الأسرة أو المعلّم. بعض تفاصيل العبادات فيها اختلاف فقهي؛ اسأل ولي أمرك عند الحاجة. التقدم محفوظ على هذا الجهاز فقط.',
                  textAlign: TextAlign.center, style: TextStyle(height: 1.7, color: Colors.grey),
                ))),
              ],
            ),
    );
  }

  Future<void> _parentArea() async {
    if (!await _confirmParent() || !mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('منطقة ولي الأمر'),
      content: const Text('يمكنك مراجعة تقدم الطفل وإعادة ضبطه. الرقم السري محفوظ محليًا على هذا الجهاز. هذه حماية أساسية داخل التطبيق وليست قفلًا أمنيًا للنظام.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')), TextButton(onPressed: () async { Navigator.pop(ctx); await _resetProgressAfterGate(); }, child: const Text('إعادة ضبط التقدم'))],
    ));
  }

  Future<void> _resetProgressAfterGate() async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('تأكيد إعادة الضبط'), content: const Text('هل تريد حذف النجوم والدروس المكتملة؟'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد'))],
    ));
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance(); await prefs.remove(_progressKey); await prefs.remove(_starsKey);
    if (mounted) setState(() { _completed.clear(); _stars = 0; _score = 0; _questionIndex = 0; _answered = false; _selectedAnswer = null; });
  }

  Widget _levelsCard() {
    final done = _completed.length;
    final level = done < 2 ? 'المستوى الأول: المستكشف الصغير' : done < 5 ? 'المستوى الثاني: المتعلم النشيط' : 'المستوى الثالث: بطل المعرفة';
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
      TweenAnimationBuilder<double>(tween: Tween(begin: .85, end: 1), duration: const Duration(milliseconds: 900), curve: Curves.elasticOut, builder: (_, v, child) => Transform.scale(scale: v, child: child), child: const CircleAvatar(radius: 28, backgroundColor: Color(0xFFFFF1C9), child: Icon(Icons.emoji_events, color: Color(0xFF9A7414), size: 32)),),
      const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(level, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4), Text('أكمل الدروس والألعاب لفتح المستوى التالي. لديك $_stars نجمة.')]))
    ])));
  }

  Widget _animatedMascot(String message) => AnimatedContainer(duration: const Duration(milliseconds: 500), curve: Curves.easeInOut, padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: forest.withValues(alpha: .07), borderRadius: BorderRadius.circular(16)), child: Row(children: [TweenAnimationBuilder<double>(tween: Tween(begin: -4, end: 4), duration: const Duration(milliseconds: 900), curve: Curves.easeInOut, builder: (_, v, child) => Transform.translate(offset: Offset(0, v), child: child), child: const Icon(Icons.face_retouching_natural, size: 38, color: forest)), const SizedBox(width: 8), Expanded(child: Text(message, style: const TextStyle(fontWeight: FontWeight.w600))) ]));

  Widget _dragGame() => _LetterDragGame(onWin: () => _complete('game'));

  Widget _surahLesson() {
    if (_shortSurahs.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(16), child: Text('تعذر تحميل نص المصحف المضمّن.')));
    return Column(children: [
      const Text('اختر سورة، واستمع إلى نطق اسمها ثم اقرأ الآيات مع ولي أمرك أو معلّمك. النطق الآلي ليس تلاوة قرآنية ولا يُعتمد لتصحيح التجويد.', style: TextStyle(height: 1.6)),
      for (final surah in _shortSurahs) Card(child: ExpansionTile(
        title: Text(surah['name'].toString(), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${(surah['ayahs'] as List).length} آيات'),
        children: [Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          for (final ayah in (surah['ayahs'] as List)) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('${ayah['text']} ۞', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, height: 1.9))),
          FilledButton.tonalIcon(onPressed: () => _speak(surah['name'].toString()), icon: const Icon(Icons.volume_up), label: const Text('استمع إلى اسم السورة')),
        ]))],
      )),
      FilledButton.icon(onPressed: () => _complete('surahs'), icon: const Icon(Icons.check), label: const Text('أنهيت مراجعة السور')),
    ]);
  }

  Widget _hero(int progress, int total) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [forest, Color(0xFF34745C)])),
    child: Column(children: [
      const Icon(Icons.child_care_rounded, color: goldSoft, size: 48),
      const SizedBox(height: 8),
      const Text('نتعلم ونكبر على الخير', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('رحلة صغيرة مليئة بالعلم والأخلاق الجميلة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.star_rounded, color: goldSoft),
        const SizedBox(width: 5),
        Text('$_stars نجمة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(width: 18),
        const Icon(Icons.school_outlined, color: Colors.white70),
        const SizedBox(width: 5),
        Text('$progress من $total دروس مكتملة', style: const TextStyle(color: Colors.white)),
      ]),
    ]),
  );

  Widget _progressCard(int done, int total) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('تقدّم رحلتك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 9),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: total == 0 ? 0 : done / total, minHeight: 10, color: forest, backgroundColor: goldSoft.withValues(alpha: .25))),
      const SizedBox(height: 7),
      Text('أنهيت $done من $total أقسام تعليمية. كل درس تكمله يمنحك نجمة!'),
    ])),
  );

  Widget _moduleCard(IconData icon, String title, String subtitle, String id, Widget content) {
    const unlockAfter = {'letters': 0, 'stories': 1, 'pillars': 2, 'manners': 2, 'wudu': 3, 'prayer': 4, 'quiz': 4, 'game': 1, 'surahs': 3};
    final required = unlockAfter[id] ?? 0;
    final locked = _completed.length < required && !_completed.contains(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(clipBehavior: Clip.antiAlias, child: ExpansionTile(
        leading: CircleAvatar(backgroundColor: forest.withValues(alpha: .10), child: Icon(locked ? Icons.lock_outline : icon, color: forest)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(_completed.contains(id) ? 'مكتمل ✓ — $subtitle' : locked ? 'أكمل $required دروس لفتح هذا المستوى' : subtitle),
        trailing: _completed.contains(id) ? const Icon(Icons.check_circle, color: Colors.green) : locked ? const Icon(Icons.lock_outline) : null,
        children: [Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 16), child: locked ? const Text('هذا الدرس سيفتح بعد إكمال الدروس السابقة. واصل رحلتك! 🌟', textAlign: TextAlign.center) : content)],
      )),
    );
  }

  Widget _lettersLesson() => Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: goldSoft.withValues(alpha: .15), borderRadius: BorderRadius.circular(18)), child: Column(children: [
      Text(_letters[_letterIndex].$1, style: const TextStyle(fontSize: 76, color: forest, fontWeight: FontWeight.bold)),
      Text(_letters[_letterIndex].$2, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      FilledButton.tonalIcon(onPressed: _speaking ? _stopSpeech : () => _speak('${_letters[_letterIndex].$1}. ${_letters[_letterIndex].$2}'), icon: Icon(_speaking ? Icons.stop : Icons.volume_up), label: Text(_speaking ? 'إيقاف النطق' : 'اسمع الحرف والكلمة')),
      const SizedBox(height: 8),
      _animatedMascot('أحسنت! هيا نتعلم حرفًا جديدًا.'),
      Text('الحرف ${_letterIndex + 1} من ${_letters.length}', style: const TextStyle(color: Colors.grey)),
    ])),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      TextButton.icon(onPressed: _letterIndex > 0 ? () => setState(() => _letterIndex--) : null, icon: const Icon(Icons.arrow_forward), label: const Text('السابق')),
      TextButton.icon(onPressed: _letterIndex < _letters.length - 1 ? () => setState(() => _letterIndex++) : null, icon: const Icon(Icons.arrow_back), label: const Text('التالي')),
    ]),
    Wrap(spacing: 5, runSpacing: 5, children: [for (var i = 0; i < _letters.length; i++) ChoiceChip(label: Text(_letters[i].$1), selected: i == _letterIndex, onSelected: (_) => setState(() => _letterIndex = i))]),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: () => _complete('letters'), icon: const Icon(Icons.check), label: const Text('أنهيت درس الحروف')),
  ]);

  Widget _storiesLesson() => Column(children: [
    for (final story in _stories) Card(color: Theme.of(context).colorScheme.surfaceContainerLow, child: ExpansionTile(title: Text(story.$1, style: const TextStyle(fontWeight: FontWeight.bold)), children: [Padding(padding: const EdgeInsets.all(14), child: Text(story.$2, style: const TextStyle(height: 1.7))) ])),
    FilledButton.icon(onPressed: () => _complete('stories'), icon: const Icon(Icons.check), label: const Text('أنهيت قراءة القصص')),
  ]);

  Widget _listLesson(List<(String, String)> items, String id) => Column(children: [
    for (var i = 0; i < items.length; i++) Card(color: Theme.of(context).colorScheme.surfaceContainerLow, child: ListTile(leading: CircleAvatar(backgroundColor: forest, foregroundColor: Colors.white, child: Text('${i + 1}')), title: Text(items[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(items[i].$2, style: const TextStyle(height: 1.5)))),
    FilledButton.icon(onPressed: () => _complete(id), icon: const Icon(Icons.check), label: const Text('أنهيت هذا الدرس')),
  ]);

  Widget _stepsLesson(List<(String, String)> steps, String id, String intro) {
    final checked = <int>{};
    return StatefulBuilder(builder: (context, localSetState) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(intro, style: const TextStyle(height: 1.6)),
      const SizedBox(height: 8),
      for (var i = 0; i < steps.length; i++) Card(color: Theme.of(context).colorScheme.surfaceContainerLow, child: CheckboxListTile(
        value: checked.contains(i),
        onChanged: (value) => localSetState(() { if (value == true) { checked.add(i); } else { checked.remove(i); } }),
        secondary: CircleAvatar(backgroundColor: forest, foregroundColor: Colors.white, child: Text('${i + 1}')),
        title: Text(steps[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(steps[i].$2, style: const TextStyle(height: 1.5)),
        controlAffinity: ListTileControlAffinity.leading,
      )),
      FilledButton.icon(onPressed: checked.length == steps.length ? () => _complete(id) : null, icon: const Icon(Icons.check), label: Text('أكملت ${checked.length} من ${steps.length} خطوات')),
      if (checked.length != steps.length) const Text('علّم الخطوات بعد مراجعتها مع ولي أمرك.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
    ]));
  }

  Widget _quizLesson() {
    final question = _questions[_questionIndex];
    final finished = _completed.contains('quiz');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('السؤال ${_questionIndex + 1} من ${_questions.length}', textAlign: TextAlign.center, style: const TextStyle(color: forest, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: (_questionIndex + (_answered ? 1 : 0)) / _questions.length, color: forest),
      const SizedBox(height: 12),
      Text(question.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      for (var i = 0; i < question.$2.length; i++) Padding(padding: const EdgeInsets.only(bottom: 7), child: OutlinedButton(
        onPressed: _answered ? null : () => setState(() { _answered = true; _selectedAnswer = i; if (i == question.$3) _score++; }),
        child: Text(question.$2[i]),
      )),
      if (_answered) Text(_selectedAnswer == question.$3 ? 'أحسنت! إجابة صحيحة 🌟' : 'الإجابة الصحيحة: ${question.$2[question.$3]}', textAlign: TextAlign.center, style: const TextStyle(color: forest, fontWeight: FontWeight.bold)),
      if (_answered) FilledButton(onPressed: () async {
        if (_questionIndex < _questions.length - 1) {
          setState(() { _questionIndex++; _answered = false; _selectedAnswer = null; });
        } else {
          await _complete('quiz');
          if (!mounted) return;
          setState(() { _questionIndex = 0; _answered = false; _selectedAnswer = null; });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('أحسنت! نتيجتك $_score من ${_questions.length}')));
        }
      }, child: Text(_questionIndex == _questions.length - 1 ? 'إنهاء الاختبار' : 'السؤال التالي')),
      if (finished) const Text('أكملت الاختبار من قبل. يمكنك مراجعته مرة أخرى.', textAlign: TextAlign.center),
      Text('إجابات صحيحة في المحاولة الحالية: $_score', textAlign: TextAlign.center),
      if (finished) TextButton(onPressed: () => setState(() { _score = 0; _questionIndex = 0; _answered = false; _selectedAnswer = null; }), child: const Text('إعادة المحاولة')),
    ]);
  }
}


class _LetterDragGame extends StatefulWidget {
  final VoidCallback onWin;
  const _LetterDragGame({required this.onWin});
  @override
  State<_LetterDragGame> createState() => _LetterDragGameState();
}

class _LetterDragGameState extends State<_LetterDragGame> {
  static const _word = 'باب';
  final List<int?> _slots = [null, null, null];
  final List<String> _letters = ['ب', 'ا', 'ب'];
  bool _won = false;
  @override
  Widget build(BuildContext context) {
    final used = _slots.whereType<int>().toSet();
    return Column(children: [
      const Text('اسحب الحروف وضعها بالترتيب لتكوين كلمة «باب».', textAlign: TextAlign.center, style: TextStyle(height: 1.6)),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => DragTarget<int>(
        onWillAcceptWithDetails: (d) => !_won && _slots[i] == null && !used.contains(d.data),
        onAcceptWithDetails: (d) => setState(() { _slots[i] = d.data; _check(); }),
        builder: (context, candidates, rejected) => AnimatedContainer(duration: const Duration(milliseconds: 250), width: 62, height: 68, margin: const EdgeInsets.all(5), decoration: BoxDecoration(color: candidates.isNotEmpty ? goldSoft.withValues(alpha: .35) : forest.withValues(alpha: .08), border: Border.all(color: forest, width: 1.5), borderRadius: BorderRadius.circular(14)), child: Center(child: Text(_slots[i] == null ? '؟' : _letters[_slots[i]!], style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: forest)))),
      ))),
      const SizedBox(height: 12),
      Wrap(spacing: 12, children: [for (var i = 0; i < _letters.length; i++) if (!used.contains(i)) Draggable<int>(data: i, feedback: Material(color: Colors.transparent, child: _letterTile(_letters[i])), childWhenDragging: Opacity(opacity: .25, child: _letterTile(_letters[i])), child: _letterTile(_letters[i]))]),
      if (_won) _animatedWin(context),
      TextButton.icon(onPressed: () => setState(() { for (var i = 0; i < 3; i++) { _slots[i] = null; } _won = false; }), icon: const Icon(Icons.refresh), label: const Text('إعادة اللعبة')),
    ]);
  }
  Widget _letterTile(String value) => Container(width: 58, height: 58, alignment: Alignment.center, decoration: BoxDecoration(color: goldSoft.withValues(alpha: .25), borderRadius: BorderRadius.circular(14), border: Border.all(color: gold)), child: Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)));
  void _check() { if (_slots.map((i) => i == null ? '' : _letters[i!]).join() == _word) { _won = true; widget.onWin(); } }
  Widget _animatedWin(BuildContext context) => TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 700), curve: Curves.bounceOut, builder: (_, v, child) => Transform.scale(scale: v, child: child), child: const Padding(padding: EdgeInsets.all(10), child: Text('رائع! كوّنت كلمة باب ⭐', style: TextStyle(color: forest, fontSize: 18, fontWeight: FontWeight.bold))));
}
