import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core.dart';

class Ayah {
  final int numberInSurah;
  final int globalNumber;
  final String text;
  final int juz;
  final int page;
  const Ayah(this.numberInSurah, this.globalNumber, this.text, this.juz,
      this.page);
}

class Surah {
  final int number;
  final String name;
  final String englishName;
  final String revelationType;
  final List<Ayah> ayahs;
  const Surah(
      this.number, this.name, this.englishName, this.revelationType, this.ayahs);
  String get shortName => name.replaceAll('سُورَةُ ', '').trim();
}

class QuranRepository {
  static List<Surah>? _surahs;
  static List<List<String>>? _tafsir;

  static Future<List<Surah>> load() async {
    if (_surahs != null) return _surahs!;
    final raw =
        await rootBundle.loadString('assets/data/quran_uthmani.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    _surahs = (data['surahs'] as List).map((s) {
      final m = s as Map<String, dynamic>;
      return Surah(
        m['number'] as int,
        m['name'] as String,
        m['englishName'] as String,
        m['revelationType'] as String,
        (m['ayahs'] as List).map((a) {
          final am = a as Map<String, dynamic>;
          return Ayah(am['n'] as int, am['g'] as int, am['text'] as String,
              am['juz'] as int, am['page'] as int);
        }).toList(),
      );
    }).toList();
    return _surahs!;
  }

  static Future<List<List<String>>> loadTafsir() async {
    if (_tafsir != null) return _tafsir!;
    final raw =
        await rootBundle.loadString('assets/data/tafsir_muyassar.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    _tafsir = (data['surahs'] as List)
        .map((s) => ((s as Map<String, dynamic>)['ayahs'] as List)
            .map((e) => e.toString())
            .toList())
        .toList();
    return _tafsir!;
  }
}

class QuranPage extends StatefulWidget {
  final AppState state;
  const QuranPage({super.key, required this.state});
  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم')),
      body: FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(
                child: Text('تعذّر تحميل نص المصحف المضمّن في التطبيق.'));
          }
          final surahs = snapshot.data!;
          final q = normalizeArabic(_query);
          final filtered = surahs.where((s) {
            if (_query.trim().isEmpty) return true;
            if (s.number.toString() == _query.trim()) return true;
            return normalizeArabic(s.name).contains(q) ||
                s.englishName.toLowerCase().contains(_query.toLowerCase());
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'ابحث باسم السورة أو رقمها…',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.bookmark, color: gold),
                title: Text(
                    'تابع القراءة: سورة ${surahs[state.lastSurah - 1].shortName} — الآية ${state.lastAyah}'),
                subtitle: const Text('آخر موضع محفوظ على جهازك'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _openSurah(context, surahs[state.lastSurah - 1],
                    scrollToAyah: state.lastAyah),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: forest,
                        child: Text('${s.number}',
                            style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(s.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${s.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} — ${s.ayahs.length} آية'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => _openSurah(context, s),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openSurah(BuildContext context, Surah surah, {int? scrollToAyah}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SurahReaderPage(
          state: widget.state, surah: surah, scrollToAyah: scrollToAyah),
    ));
  }
}

class SurahReaderPage extends StatefulWidget {
  final AppState state;
  final Surah surah;
  final int? scrollToAyah;
  const SurahReaderPage(
      {super.key, required this.state, required this.surah, this.scrollToAyah});
  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  final _scroll = ScrollController();
  final Map<int, GlobalKey> _keys = {};
  bool _showTafsir = false;
  List<List<String>>? _tafsir;

  @override
  void initState() {
    super.initState();
    if (widget.scrollToAyah != null && widget.scrollToAyah! > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final key = _keys[widget.scrollToAyah];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(key!.currentContext!,
              duration: const Duration(milliseconds: 400));
        }
      });
    }
  }

  Future<void> _toggleTafsir(bool v) async {
    if (v && _tafsir == null) {
      _tafsir = await QuranRepository.loadTafsir();
    }
    if (mounted) setState(() => _showTafsir = v);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final surah = widget.surah;
    return Scaffold(
      appBar: AppBar(
        title: Text(surah.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: 'تصغير الخط',
            onPressed: () =>
                setState(() => state.setQuranFontSize(state.quranFontSize - 2)),
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: 'تكبير الخط',
            onPressed: () =>
                setState(() => state.setQuranFontSize(state.quranFontSize + 2)),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('إظهار التفسير الميسّر'),
            subtitle: const Text('مضمّن في التطبيق ويعمل بدون إنترنت'),
            value: _showTafsir,
            onChanged: _toggleTafsir,
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: surah.ayahs.length,
              itemBuilder: (context, i) {
                final ayah = surah.ayahs[i];
                final key = _keys.putIfAbsent(ayah.numberInSurah, GlobalKey.new);
                final isLast = state.lastSurah == surah.number &&
                    state.lastAyah == ayah.numberInSurah;
                final bookmarked =
                    state.bookmarks.contains('${surah.number}:${ayah.numberInSurah}');
                return Card(
                  key: key,
                  color: isLast
                      ? gold.withValues(alpha: 0.15)
                      : Theme.of(context).cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${ayah.text} ﴿${ayah.numberInSurah}﴾',
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                              fontSize: state.quranFontSize, height: 1.9),
                        ),
                        if (_showTafsir && _tafsir != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: forest.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'التفسير الميسّر: ${_tafsir![surah.number - 1][i]}',
                              style: const TextStyle(height: 1.7, fontSize: 15),
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                                'الجزء ${ayah.juz} — صفحة ${ayah.page}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                            const Spacer(),
                            IconButton(
                              icon: Icon(bookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border),
                              tooltip: 'علامة مرجعية',
                              onPressed: () => setState(() => state
                                  .toggleBookmark(surah.number, ayah.numberInSurah)),
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('أتممتها'),
                              onPressed: () {
                                state.markAyahRead(surah.number,
                                    ayah.numberInSurah, ayah.globalNumber);
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          'حُفظ موضعك عند الآية ${ayah.numberInSurah}، وورد اليوم: ${state.todayReadAyahs} آية')),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
