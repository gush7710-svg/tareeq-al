import 'package:flutter/material.dart';
import 'core.dart';

class DailyHadith {
  final String text;
  final String lesson;
  final String source;
  const DailyHadith(this.text, this.lesson, this.source);
}

// أحاديث صحيحة مختارة من الصحيحين، مع توثيق داخلي ظاهر للمستخدم.
const List<DailyHadith> dailyHadiths = [
  DailyHadith('إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى.',
      'صلاح العمل مرتبط بإخلاص النية لله تعالى.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('من كان يؤمن بالله واليوم الآخر فليقل خيرًا أو ليصمت.',
      'احفظ لسانك، واختر الكلمة الطيبة أو الصمت.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه.',
      'عامل الناس بما تحب أن يعاملوك به من خير.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('الكلمة الطيبة صدقة.',
      'ابتسامتك وكلمتك الحسنة باب من أبواب الخير.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('يسروا ولا تعسروا، وبشروا ولا تنفروا.',
      'ادعُ إلى الخير برفق ويسر وحكمة.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('من لا يَرحم لا يُرحم.',
      'ارحم الناس والخلق، وابدأ بمن حولك.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('المسلم من سلم المسلمون من لسانه ويده.',
      'لا تؤذِ أحدًا بقول أو فعل.', 'صحيح البخاري وصحيح مسلم'),
  DailyHadith('خيركم من تعلم القرآن وعلمه.',
      'تعلم القرآن وتعليمه من أفضل أبواب الخير.', 'صحيح البخاري (5027)'),
  DailyHadith('الراحمون يرحمهم الرحمن، ارحموا أهل الأرض يرحمكم من في السماء.',
      'عامل الناس وسائر المخلوقات بالرحمة.', 'سنن أبي داود (4941) — صحيح'),
  DailyHadith('من سلك طريقًا يلتمس فيه علمًا، سهل الله له طريقًا إلى الجنة.',
      'اطلب العلم النافع واحتسب نيتك لله.', 'صحيح مسلم (2699)'),
];

class DailyJourneyPage extends StatelessWidget {
  final AppState state;
  const DailyJourneyPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final day = DateTime.now().difference(DateTime(2020, 1, 1)).inDays;
    final hadith = dailyHadiths[day % dailyHadiths.length];
    const tasks = <(String, String, IconData)>[
      ('fajr', 'صلاة الفجر', Icons.wb_twilight),
      ('dhuhr', 'صلاة الظهر', Icons.wb_sunny_outlined),
      ('asr', 'صلاة العصر', Icons.sunny),
      ('maghrib', 'صلاة المغرب', Icons.nights_stay),
      ('isha', 'صلاة العشاء', Icons.nights_stay_outlined),
      ('quran', 'قراءة القرآن والورد', Icons.menu_book),
      ('adhkar', 'أذكار الصباح والمساء', Icons.favorite_outline),
      ('istighfar', 'الاستغفار', Icons.auto_awesome),
      ('kindness', 'عمل خير أو صدقة', Icons.volunteer_activism),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('يومي مع الله')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final completed = tasks.where((t) => state.worshipLog.contains(t.$1)).length;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
              const Icon(Icons.spa, size: 42, color: forest),
              const SizedBox(height: 8),
              const Text('خطوات صغيرة تقرّبك إلى الله', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('$completed من ${tasks.length} أعمال تم تسجيلها اليوم'),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: completed / tasks.length, minHeight: 10, color: forest, backgroundColor: gold.withValues(alpha: .2)),
            ]))),
            const SizedBox(height: 12),
            const Text('متابعة اليوم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('ضع علامة بنفسك بعد أداء العمل. هذه متابعة شخصية وليست إثباتًا للأداء.'),
            Card(child: Column(children: [
              for (final task in tasks)
                CheckboxListTile(
                  value: state.worshipLog.contains(task.$1),
                  onChanged: (v) {
                    final isCompleted = state.worshipLog.contains(task.$1);
                    if ((v ?? false) != isCompleted) {
                      state.toggleWorshipLog(task.$1);
                    }
                  },
                  secondary: Icon(task.$3, color: forest),
                  title: Text(task.$2),
                  activeColor: forest,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
            ])),
            const SizedBox(height: 18),
            const Text('حديث اليوم', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.format_quote, color: gold, size: 34),
              Text(hadith.text, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 21, height: 1.8, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(hadith.lesson, textAlign: TextAlign.center, style: const TextStyle(height: 1.6)),
            ]))),
          ]);
        },
      ),
    );
  }
}
