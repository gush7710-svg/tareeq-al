import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core.dart';

class _Dua {
  final String text, source, topic;
  const _Dua(this.topic, this.text, this.source);
}

// أدعية قرآنية بنصها، مع موضعها من القرآن الكريم.
const _duas = <_Dua>[
  _Dua('الهداية والثبات', 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً ۚ إِنَّكَ أَنتَ الْوَهَّابُ', 'آل عمران: 8'),
  _Dua('الهداية والثبات', 'رَبَّنَا أَفْرِغْ عَلَيْنَا صَبْرًا وَثَبِّتْ أَقْدَامَنَا', 'البقرة: 250'),
  _Dua('المغفرة والرحمة', 'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ', 'الأعراف: 23'),
  _Dua('المغفرة والرحمة', 'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا', 'آل عمران: 147'),
  _Dua('الدنيا والآخرة', 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ', 'البقرة: 201'),
  _Dua('الوالدان والأسرة', 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا', 'الإسراء: 24'),
  _Dua('الوالدان والأسرة', 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا', 'الفرقان: 74'),
  _Dua('الرزق والعلم', 'رَبِّ زِدْنِي عِلْمًا', 'طه: 114'),
  _Dua('الرزق والعلم', 'رَبِّ إِنِّي لِمَا أَنزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ', 'القصص: 24'),
  _Dua('الكرب والتوكل', 'لَا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ', 'الأنبياء: 87'),
];

class SupplicationsPage extends StatelessWidget {
  const SupplicationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final topics = _duas.map((d) => d.topic).toSet().toList();
    return Scaffold(appBar: AppBar(title: const Text('الأدعية القرآنية')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('أدعية واردة في القرآن الكريم، مرتبة حسب الموضوع. النصوص من الآيات المشار إليها.', style: TextStyle(height: 1.7)),
      const SizedBox(height: 12),
      for (final topic in topics) ...[
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(topic, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: forest))),
        for (final dua in _duas.where((d) => d.topic == topic))
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(dua.text, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 21, height: 1.9)),
            const SizedBox(height: 8), Text('المصدر: ${dua.source}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Align(alignment: Alignment.centerLeft, child: IconButton(tooltip: 'نسخ الدعاء', onPressed: () async { await Clipboard.setData(ClipboardData(text: dua.text)); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الدعاء'))); }, icon: const Icon(Icons.content_copy))),
          ]))),
      ],
    ]));
  }
}

class _Hadith {
  final String topic, text, benefit, source;
  const _Hadith(this.topic, this.text, this.benefit, this.source);
}

// مجموعة افتتاحية من أحاديث صحيحة مشهورة؛ يُعرض التخريج للمراجعة والشفافية.
const _hadiths = <_Hadith>[
  _Hadith('الإخلاص والنية', 'إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى.', 'اجعل نيتك صالحة في أعمالك.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('الأخلاق والرحمة', 'من كان يؤمن بالله واليوم الآخر فليقل خيرًا أو ليصمت.', 'احفظ لسانك واختر الكلمة الطيبة.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('الأخلاق والرحمة', 'لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه.', 'أحب للناس الخير كما تحبه لنفسك.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('الأخلاق والرحمة', 'الكلمة الطيبة صدقة.', 'الكلمة الطيبة باب من أبواب الصدقة.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('الدعوة والرفق', 'يسروا ولا تعسروا، وبشروا ولا تنفروا.', 'كن رفيقًا في نصحك وتعليمك.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('الرحمة', 'من لا يَرحم لا يُرحم.', 'ارحم الناس والخلق.', 'صحيح البخاري وصحيح مسلم'),
  _Hadith('حفظ الحقوق', 'المسلم من سلم المسلمون من لسانه ويده.', 'لا تؤذِ أحدًا بقول أو فعل.', 'صحيح البخاري وصحيح مسلم'),
];

class HadithLibraryPage extends StatelessWidget {
  const HadithLibraryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final topics = _hadiths.map((h) => h.topic).toSet().toList();
    return Scaffold(appBar: AppBar(title: const Text('مكتبة الأحاديث')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('أحاديث مختارة مصنفة موضوعيًا، مع فائدة مختصرة ومصدر الحديث.', style: TextStyle(height: 1.7)),
      const SizedBox(height: 12),
      for (final topic in topics) ...[
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(topic, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: forest))),
        for (final h in _hadiths.where((x) => x.topic == topic))
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(h.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, height: 1.8, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8), Text(h.benefit, textAlign: TextAlign.center, style: const TextStyle(height: 1.6)),
            const Divider(), Text('المصدر: ${h.source}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]))),
      ],
    ]));
  }
}
