import 'package:flutter/material.dart';
import 'core.dart';

class KidsPage extends StatefulWidget {
  const KidsPage({super.key});
  @override
  State<KidsPage> createState() => _KidsPageState();
}

class _KidsPageState extends State<KidsPage> {
  int _letter = 0;
  int _quiz = 0;
  int _score = 0;
  bool _answered = false;

  static const letters = [
    ('أ', 'أَسَد'), ('ب', 'بَاب'), ('ت', 'تُفَّاح'), ('ث', 'ثَعْلَب'),
    ('ج', 'جَمَل'), ('ح', 'حِصَان'), ('خ', 'خُبْز'), ('د', 'دِيك'),
    ('ذ', 'ذُرَّة'), ('ر', 'رُمَّان'), ('ز', 'زَهْرَة'), ('س', 'سَمَكَة'),
    ('ش', 'شَمْس'), ('ص', 'صَقْر'), ('ض', 'ضِفْدَع'), ('ط', 'طَائِر'),
    ('ظ', 'ظَرْف'), ('ع', 'عِنَب'), ('غ', 'غَزَال'), ('ف', 'فِيل'),
    ('ق', 'قَمَر'), ('ك', 'كِتَاب'), ('ل', 'لَيْمُون'), ('م', 'مَوْز'),
    ('ن', 'نَجْم'), ('هـ', 'هِلال'), ('و', 'وَرْد'), ('ي', 'يَد')
  ];

  static const stories = [
    ('آدم عليه السلام', 'خلق الله آدم، وعلّمه، وأمر الملائكة بالسجود له تكريمًا، ثم تاب الله عليه. نتعلم من قصته التوبة وطاعة الله.'),
    ('نوح عليه السلام', 'دعا نوح قومه إلى عبادة الله زمنًا طويلًا، وصبر على دعوتهم، ونجّاه الله ومن آمن معه في السفينة. نتعلم الصبر والثبات.'),
    ('إبراهيم عليه السلام', 'دعا إبراهيم أباه وقومه إلى توحيد الله، وابتلاه الله فصبر، وجعل الله في قصته دروسًا في اليقين والتوكل.'),
    ('يوسف عليه السلام', 'مرّ يوسف بابتلاءات كثيرة، فصبر وعفا، وأكرمه الله ومكّنه في الأرض. نتعلم العفة والصبر والعفو.'),
    ('موسى عليه السلام', 'أرسل الله موسى إلى فرعون، وأيّده بالآيات، ونجّاه ومن آمن معه. نتعلم الشجاعة والثقة بالله.'),
    ('يونس عليه السلام', 'دعا يونس ربّه في الظلمات فاستجاب الله له ونجّاه. نتعلم الرجوع إلى الله وعدم اليأس.'),
    ('محمد ﷺ', 'خاتم الأنبياء، أرسله الله رحمة للعالمين، ودعا إلى التوحيد ومكارم الأخلاق. نتعلم الصدق والرحمة وحسن المعاملة.'),
  ];

  static const questions = [
    ('من خاتم الأنبياء؟', ['موسى عليه السلام', 'محمد ﷺ', 'نوح عليه السلام'], 1),
    ('من النبي الذي صنع السفينة؟', ['نوح عليه السلام', 'يوسف عليه السلام', 'يونس عليه السلام'], 0),
    ('ما الخُلُق الذي نتعلمه من قصة يوسف؟', ['الكبر', 'العفو والصبر', 'الغضب'], 1),
    ('إلى من نلجأ بالدعاء؟', ['إلى الله', 'إلى النجوم', 'إلى الأشجار'], 0),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('عالم الأطفال')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [forest, Color(0xFF34745C)])),
        child: const Column(children: [Icon(Icons.child_care, color: goldSoft, size: 48),
          SizedBox(height: 8), Text('نتعلم ونكبر على الخير', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text('تعليم بسيط وآمن للصغار', style: TextStyle(color: Colors.white70))])),
      const SizedBox(height: 16),
      _section(Icons.abc, 'الحروف الهجائية', 'بطاقات الحروف مع أمثلة', _letters()),
      const SizedBox(height: 12),
      _section(Icons.auto_stories, 'قصص الأنبياء', 'معانٍ ودروس مبسطة للصغار', _stories()),
      const SizedBox(height: 12),
      _section(Icons.quiz, 'اختبر معلوماتك', 'أسئلة قصيرة مع نتيجة فورية', _quizPage()),
      const SizedBox(height: 12),
      _section(Icons.water_drop_outlined, 'تعلم الوضوء', 'خطوات مبسطة قبل الصلاة', _wuduGuide()),
      const SizedBox(height: 12),
      _section(Icons.mosque_outlined, 'تعلم الصلاة', 'تعرف على ترتيب الصلاة خطوة بخطوة', _prayerGuide()),
      const SizedBox(height: 12),
      Card(child: ListTile(leading: const Icon(Icons.menu_book, color: forest), title: const Text('تعلم القرآن'), subtitle: const Text('افتح المصحف من قسم القرآن لقراءة الآيات.'), trailing: const Icon(Icons.chevron_left), onTap: () => Navigator.pop(context))),
      const Padding(padding: EdgeInsets.all(8), child: Text('المحتوى تعليمي مبسط، ويُفضّل أن يشاركه الطفل مع ولي أمره.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
    ]));

  Widget _section(IconData icon, String title, String subtitle, Widget child) => Card(
    child: ExpansionTile(leading: Icon(icon, color: forest), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: child)]));

  Widget _letters() => Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: gold.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [Text(letters[_letter].$1, style: const TextStyle(fontSize: 72, color: forest, fontWeight: FontWeight.bold)), Text(letters[_letter].$2, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold))])),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [TextButton.icon(onPressed: _letter > 0 ? () => setState(() => _letter--) : null, icon: const Icon(Icons.arrow_forward), label: const Text('السابق')), Text('${_letter + 1} / ${letters.length}'), TextButton.icon(onPressed: _letter < letters.length - 1 ? () => setState(() => _letter++) : null, icon: const Icon(Icons.arrow_back), label: const Text('التالي'))]),
    Wrap(spacing: 5, children: [for (var i=0; i<letters.length; i++) ChoiceChip(label: Text(letters[i].$1), selected: i == _letter, onSelected: (_) => setState(() => _letter=i))])
  ]);

  Widget _stories() => Column(children: [for (final s in stories) Card(color: Theme.of(context).colorScheme.surfaceContainerLow, child: ExpansionTile(title: Text(s.$1, style: const TextStyle(fontWeight: FontWeight.bold)), children: [Padding(padding: const EdgeInsets.all(14), child: Text(s.$2, style: const TextStyle(height: 1.7))) ]))]);

  Widget _quizPage() {
    final q = questions[_quiz];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('السؤال ${_quiz + 1} من ${questions.length}', textAlign: TextAlign.center, style: const TextStyle(color: forest)),
      const SizedBox(height: 8), Text(q.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      for (var i=0; i<q.$2.length; i++) Padding(padding: const EdgeInsets.only(top: 7), child: OutlinedButton(onPressed: _answered ? null : () => setState(() { _answered=true; if (i == q.$3) _score++; }), child: Text(q.$2[i]))),
      if (_answered) Text('الإجابة الصحيحة: ${q.$2[q.$3]}', textAlign: TextAlign.center, style: const TextStyle(color: forest)),
      if (_answered) FilledButton(onPressed: () => setState(() { if (_quiz < questions.length - 1) { _quiz++; _answered=false; } else { _quiz=0; _answered=false; _score=0; } }), child: Text(_quiz == questions.length - 1 ? 'إعادة الاختبار' : 'السؤال التالي')),
      if (_answered) Text('إجابات صحيحة حتى الآن: $_score', textAlign: TextAlign.center),
    ]);
  }

  Widget _steps(List<(String, String)> steps, IconData icon) => Column(
    children: [for (var i = 0; i < steps.length; i++) Card(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: ListTile(
        leading: CircleAvatar(backgroundColor: forest, foregroundColor: Colors.white, child: Text('${i + 1}')),
        title: Text(steps[i].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(steps[i].$2, style: const TextStyle(height: 1.5)),
        trailing: Icon(icon, color: forest),
      ),
    )],
  );

  Widget _wuduGuide() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('نتوضأ بهدوء ونحافظ على الماء. تعلّم الخطوات مع ولي أمرك:', style: TextStyle(height: 1.7)),
    const SizedBox(height: 8),
    _steps([
      ('النية والتسمية', 'أنوي الوضوء بقَلبي وأقول: بسم الله.'),
      ('غسل الكفين', 'أغسل كفّيّ.'),
      ('المضمضة والاستنشاق', 'أتمضمض وأستنشق الماء بلطف ثم أستنثر.'),
      ('غسل الوجه', 'أغسل وجهي جيدًا.'),
      ('غسل اليدين إلى المرفقين', 'أغسل اليد اليمنى ثم اليسرى مع المرفقين.'),
      ('مسح الرأس والأذنين', 'أمسح رأسي وأذنيّ.'),
      ('غسل القدمين', 'أغسل القدم اليمنى ثم اليسرى مع الكعبين.'),
    ], Icons.water_drop),
    const Text('بعد الوضوء يُستحب قول: «أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدًا عبده ورسوله».', style: TextStyle(height: 1.7, fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    const Text('هذا شرح تعليمي مختصر؛ توجد تفاصيل فقهية بين المذاهب، فاسأل ولي أمرك أو معلّمك عند الحاجة.', style: TextStyle(color: Colors.grey, height: 1.6)),
  ]);

  Widget _prayerGuide() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Text('الصلاة عبادة عظيمة. تعلّم ترتيبًا مبسطًا، وطبّقه مع معلّم أو أحد والديك:', style: TextStyle(height: 1.7)),
    const SizedBox(height: 8),
    _steps([
      ('استقبال القبلة والقيام', 'أقف متجهًا إلى القبلة، وأستحضر نية الصلاة في قلبي.'),
      ('تكبيرة الإحرام', 'أرفع يديّ وأقول: الله أكبر.'),
      ('القراءة', 'أقرأ سورة الفاتحة، وما تيسر من القرآن في موضع القراءة.'),
      ('الركوع', 'أركع وأقول: سبحان ربي العظيم.'),
      ('الاعتدال', 'أرفع من الركوع وأحمد الله.'),
      ('السجود', 'أسجد على الأعضاء السبعة وأقول: سبحان ربي الأعلى.'),
      ('الجلوس بين السجدتين', 'أجلس وأدعو الله، ثم أسجد السجدة الثانية.'),
      ('إتمام الركعات والتشهد', 'أكمل عدد ركعات الصلاة، وأجلس للتشهد.'),
      ('السلام', 'أختم الصلاة بالتسليم عن اليمين واليسار.'),
    ], Icons.mosque),
    const Text('عدد الركعات والقراءة وبعض الهيئات تختلف باختلاف الصلاة؛ تعلّم التطبيق العملي من ولي أمرك أو معلّم موثوق.', style: TextStyle(color: Colors.grey, height: 1.6)),
  ]);

}
