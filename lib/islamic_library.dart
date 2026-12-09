import 'package:flutter/material.dart';
import 'core.dart';

class IslamicStory {
  final String title;
  final String category;
  final String summary;
  final String lesson;
  final String source;
  const IslamicStory(this.title, this.category, this.summary, this.lesson, this.source);
}

const _stories = <IslamicStory>[
  IslamicStory('آدم عليه السلام', 'قصص الأنبياء', 'خلق الله آدم عليه السلام، وعلّمه، وأسكنه الجنة. ثم تاب آدم إلى الله بعد أن زلّ، فقبل الله توبته.', 'الرجوع إلى الله والتوبة الصادقة.', 'القرآن الكريم: البقرة 30–39، والأعراف 19–25.'),
  IslamicStory('نوح عليه السلام', 'قصص الأنبياء', 'دعا نوح عليه السلام قومه إلى عبادة الله زمنًا طويلًا، وصبر على تكذيبهم، وأمره الله بصنع السفينة فنجّى الله المؤمنين.', 'الصبر والثبات على الحق.', 'القرآن الكريم: سورة نوح، وهود 25–49.'),
  IslamicStory('إبراهيم عليه السلام', 'قصص الأنبياء', 'دعا إبراهيم عليه السلام قومه إلى التوحيد، وحاجّهم بالحجة، وابتلاه الله فصبر، وجعل في ذريته النبوة والكتاب.', 'التوحيد والثقة بالله.', 'القرآن الكريم: الأنبياء 51–70، والصافات 99–111.'),
  IslamicStory('يوسف عليه السلام', 'قصص الأنبياء', 'تعرّض يوسف عليه السلام للابتلاء، فصبر على ما أصابه، وحفظ نفسه، ثم مكّنه الله في الأرض واجتمع بأهله.', 'العفة والصبر والعفو عند المقدرة.', 'القرآن الكريم: سورة يوسف كاملة.'),
  IslamicStory('موسى عليه السلام', 'قصص الأنبياء', 'أرسل الله موسى عليه السلام إلى فرعون، وأيّده بالآيات، ونجّى الله موسى ومن آمن معه.', 'الشجاعة في الحق واليقين بنصر الله.', 'القرآن الكريم: طه 9–98، والقصص 3–46.'),
  IslamicStory('مريم عليها السلام', 'شخصيات قرآنية', 'اصطفى الله مريم وطهّرها، ورزقها عيسى عليه السلام آيةً للناس، وكانت مثالًا في العبادة والعفة.', 'العبادة والعفة وحسن التوكل.', 'القرآن الكريم: آل عمران 35–47، ومريم 16–36.'),
  IslamicStory('الهجرة النبوية', 'السيرة النبوية', 'هاجر النبي ﷺ من مكة إلى المدينة بأمر الله، واتخذ الأسباب، وصحبه أبو بكر رضي الله عنه، وكانت الهجرة بداية مرحلة جديدة للدعوة.', 'التوكل على الله مع الأخذ بالأسباب.', 'السيرة النبوية؛ وأصل قصة الغار في صحيح البخاري، كتاب مناقب الأنصار.'),
  IslamicStory('بناء المسجد النبوي', 'السيرة النبوية', 'لما قدم النبي ﷺ المدينة شارك في تأسيس المسجد، فصار موضعًا للصلاة والتعليم واجتماع المسلمين.', 'التعاون وبناء المجتمع على العبادة والعلم.', 'السيرة النبوية؛ صحيح البخاري، كتاب الصلاة.'),
  IslamicStory('أبو بكر الصديق رضي الله عنه', 'الصحابة', 'كان أبو بكر صاحب النبي ﷺ، ورافقه في الهجرة، وتولى الخلافة بعد وفاته، فعمل على جمع كلمة المسلمين.', 'الصدق والوفاء والثبات.', 'صحيح البخاري، فضائل أصحاب النبي؛ والسيرة والتاريخ الإسلامي.'),
  IslamicStory('عمر بن الخطاب رضي الله عنه', 'الصحابة', 'كان عمر من كبار أصحاب النبي ﷺ، وتولى الخلافة بعد أبي بكر، واشتهر بالعدل والحرص على مصالح الناس.', 'العدل وتحمل المسؤولية.', 'صحيح البخاري، فضائل أصحاب النبي؛ والسيرة والتاريخ الإسلامي.'),
  IslamicStory('عثمان بن عفان رضي الله عنه', 'الصحابة', 'كان عثمان من السابقين إلى الإسلام، وبذل ماله في وجوه الخير، وفي خلافته نُسخت المصاحف وأُرسلت إلى الأمصار.', 'الحياء والسخاء وخدمة القرآن.', 'صحيح البخاري، فضائل أصحاب النبي؛ ومصاحف الأمصار.'),
  IslamicStory('علي بن أبي طالب رضي الله عنه', 'الصحابة', 'كان علي ابن عم النبي ﷺ ومن أوائل من أسلم، عُرف بالعلم والشجاعة، وتولى الخلافة بعد عثمان رضي الله عنه.', 'طلب العلم والشجاعة مع الحكمة.', 'صحيح البخاري، فضائل أصحاب النبي؛ والسيرة والتاريخ الإسلامي.'),
];

class IslamicLibraryPage extends StatelessWidget {
  const IslamicLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = ['الكل', 'قصص الأنبياء', 'شخصيات قرآنية', 'السيرة النبوية', 'الصحابة'];
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المكتبة الإسلامية'),
          bottom: TabBar(isScrollable: true, tabs: [for (final c in categories) Tab(text: c)]),
        ),
        body: TabBarView(children: [
          for (final category in categories)
            _StoryList(category: category),
        ]),
      ),
    );
  }
}

class _StoryList extends StatelessWidget {
  final String category;
  const _StoryList({required this.category});

  @override
  Widget build(BuildContext context) {
    final items = _stories.where((s) => category == 'الكل' || s.category == category).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final story = items[index];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: forest, child: Icon(Icons.menu_book, color: goldSoft)),
            title: Text(story.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(story.category),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _StoryDetail(story: story))),
          ),
        );
      },
    );
  }
}

class _StoryDetail extends StatelessWidget {
  final IslamicStory story;
  const _StoryDetail({required this.story});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(story.title)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.auto_stories, size: 58, color: forest),
      const SizedBox(height: 18),
      Text(story.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      const Text('القصة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 8),
      Text(story.summary, style: const TextStyle(fontSize: 17, height: 1.9)),
      const SizedBox(height: 20),
      const Text('نتعلم منها', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 8),
      Text(story.lesson, style: const TextStyle(fontSize: 17, height: 1.8)),
      const SizedBox(height: 20),
      const Text('للمراجعة والمصدر', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      Text(story.source, style: const TextStyle(height: 1.7, color: Colors.black54)),
      const SizedBox(height: 16),
      const Text('هذه نبذة تعليمية مختصرة وليست سردًا تاريخيًا كاملًا. يُرجى الرجوع إلى المصادر المذكورة للتفصيل.', style: TextStyle(height: 1.7, fontSize: 13)),
    ]),
  );
}
