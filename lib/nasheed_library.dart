import 'package:flutter/material.dart';
import 'core.dart';

class NasheedLibraryPage extends StatefulWidget {
  const NasheedLibraryPage({super.key});
  @override
  State<NasheedLibraryPage> createState() => _NasheedLibraryPageState();
}

class _NasheedLibraryPageState extends State<NasheedLibraryPage> {
  final _search = TextEditingController();
  String _category = 'الكل';
  // لا نضع روابط ملفات صوتية قبل التحقق من ترخيص إعادة البث داخل التطبيق.
  final List<_NasheedEntry> _entries = const [
    _NasheedEntry('يا ملاذ الهاربين', 'إنشاد إسلامي', 'مطلوب التحقق من النسخة الرسمية وحقوق استخدامها داخل التطبيق'),
    _NasheedEntry('طلع البدر علينا', 'مدائح وأناشيد تراثية', 'تختلف حقوق التسجيلات الحديثة؛ يلزم اختيار تسجيل مرخّص'),
    _NasheedEntry('أسماء الله الحسنى', 'أناشيد تعليمية', 'تُضاف نسخة صوتية بعد التحقق من صاحب التسجيل والترخيص'),
  ];

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final filtered = _entries.where((e) =>
      (_category == 'الكل' || e.category == _category) &&
      ('${e.title} ${e.category}'.contains(_search.text.trim()))).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبة الأناشيد الإسلامية')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(colors: [forest, Color(0xFF174D3D)]),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.music_note_rounded, color: goldSoft, size: 34),
            SizedBox(height: 8),
            Text('أناشيد هادفة… بصوتٍ نقي وحقوق محفوظة',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('ستُتاح ملفات الاستماع عند التأكد من إذن أصحاب التسجيلات بإعادة البث داخل التطبيق.',
              style: TextStyle(color: Colors.white, height: 1.6)),
          ]),
        ),
        const SizedBox(height: 14),
        TextField(controller: _search, onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث عن أنشودة أو تصنيف', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [for (final c in ['الكل', 'إنشاد إسلامي', 'مدائح وأناشيد تراثية', 'أناشيد تعليمية'])
          ChoiceChip(label: Text(c), selected: _category == c, onSelected: (_) => setState(() => _category = c))]),
        const SizedBox(height: 12),
        for (final e in filtered)
          Card(child: ListTile(
            leading: const CircleAvatar(backgroundColor: forest, child: Icon(Icons.queue_music, color: goldSoft)),
            title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${e.category}\n${e.note}', style: const TextStyle(height: 1.5)),
            isThreeLine: true,
            trailing: const Icon(Icons.hourglass_top, color: Colors.orange),
          )),
        if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Text('لا توجد نتائج مطابقة.', textAlign: TextAlign.center)),
        const SizedBox(height: 8),
        const Card(child: Padding(padding: EdgeInsets.all(14), child: Text(
          'تنبيه الحقوق: وجود الأنشودة على الإنترنت لا يعني السماح بنسخها أو بثها داخل تطبيق آخر. لن نضيف تسجيلًا إلا بترخيص مناسب أو إذن واضح من صاحب الحق.',
          style: TextStyle(height: 1.7)))),
      ]),
    );
  }
}

class _NasheedEntry {
  final String title, category, note;
  const _NasheedEntry(this.title, this.category, this.note);
}
