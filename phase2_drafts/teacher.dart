import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'core.dart';
import 'quran.dart';

/// معلّم تلاوة تجريبي: مطابقة كلمات منطوقة بنص الآية فقط.
/// لا حكم على التجويد، ولا حفظ أو رفع للصوت من التطبيق.
class TeacherPage extends StatefulWidget {
  final AppState state;
  const TeacherPage({super.key, required this.state});
  @override
  State<TeacherPage> createState() => _TeacherPageState();
}

class _TeacherPageState extends State<TeacherPage> {
  final _speech = SpeechToText();
  int _surahNumber = 112;
  int _ayahIndex = 0;
  bool _listening = false;
  bool _consented = false;
  String _spoken = '';
  String? _message;
  List<String>? _missing;

  Future<void> _startListening(String ayahText) async {
    setState(() {
      _message = null;
      _missing = null;
      _spoken = '';
    });
    final available = await _speech.initialize(
      onError: (e) {
        if (mounted) {
          setState(() {
            _listening = false;
            _message =
                'خدمة التعرف على الكلام غير متاحة الآن (${e.errorMsg}). '
                'تأكد من منح إذن الميكروفون، ومن وجود خدمة تعرف عربية في جهازك (قد تحتاج إنترنت أو حزمة لغة عربية).';
          });
        }
      },
    );
    if (!available) {
      if (mounted) {
        setState(() => _message =
            'خدمة التعرف على الكلام غير متاحة على هذا الجهاز. يمكنك استخدام مراجعة الحفظ بالإخفاء التدريجي بدلًا منها.');
      }
      return;
    }
    final locales = await _speech.locales();
    final arabic = locales.where((l) => l.localeId.startsWith('ar')).toList();
    if (arabic.isEmpty) {
      if (mounted) {
        setState(() => _message =
            'لا توجد لغة عربية متاحة في خدمة التعرف على الكلام بجهازك. '
            'نزّل حزمة اللغة العربية من إعدادات خدمة التعرف الصوتي ثم حاول مرة أخرى.');
      }
      return;
    }
    final localeId = arabic
        .firstWhere((l) => l.localeId == 'ar_EG',
            orElse: () => arabic.first)
        .localeId;
    setState(() => _listening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: localeId,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() => _spoken = result.recognizedWords);
        if (result.finalResult) {
          setState(() {
            _listening = false;
            _missing = missingWords(ayahText, result.recognizedWords);
          });
        }
      },
    );
  }

  Future<void> _stopListening(String ayahText) async {
    await _speech.stop();
    if (mounted) {
      setState(() {
        _listening = false;
        if (_spoken.isNotEmpty) {
          _missing = missingWords(ayahText, _spoken);
        }
      });
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معلّم التلاوة (تجريبي)')),
      body: FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snapshot.data!;
          final surah = surahs[_surahNumber - 1];
          if (_ayahIndex >= surah.ayahs.length) _ayahIndex = 0;
          final ayah = surah.ayahs[_ayahIndex];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'ميزة تجريبية: نطابق الكلمات التي نسمعها بنص الآية فقط، '
                    'وننبّهك إن بدت كلمة تحتاج مراجعة. هذا ليس حكمًا على التجويد '
                    'ولا بديلًا عن معلّم، وقد تخطئ خدمة التعرف في السماع.',
                    style: TextStyle(height: 1.7),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _surahNumber,
                decoration: const InputDecoration(
                    labelText: 'السورة', border: OutlineInputBorder()),
                items: [
                  for (final s in surahs)
                    DropdownMenuItem(
                        value: s.number, child: Text('${s.number}. ${s.name}'))
                ],
                onChanged: (v) => setState(() {
                  _surahNumber = v ?? 112;
                  _ayahIndex = 0;
                  _missing = null;
                  _spoken = '';
                }),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'الآية السابقة',
                    onPressed: _ayahIndex > 0
                        ? () => setState(() {
                              _ayahIndex--;
                              _missing = null;
                              _spoken = '';
                            })
                        : null,
                  ),
                  Text('الآية ${ayah.numberInSurah} من ${surah.ayahs.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'الآية التالية',
                    onPressed: _ayahIndex < surah.ayahs.length - 1
                        ? () => setState(() {
                              _ayahIndex++;
                              _missing = null;
                              _spoken = '';
                            })
                        : null,
                  ),
                ],
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(ayah.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, height: 1.9)),
                ),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _consented,
                onChanged: (v) => setState(() => _consented = v ?? false),
                title: const Text('أوافق على استخدام الميكروفون لهذه المحاولة'),
                subtitle: const Text(
                    'التطبيق لا يحفظ صوتك ولا يرفعه. خدمة التعرف في جهازك (غالبًا من جوجل) قد تعالج الصوت وفق سياستها وقد تحتاج إنترنت.'),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: _listening ? Colors.red : forest),
                icon: Icon(_listening ? Icons.stop : Icons.mic),
                label: Text(_listening
                    ? 'جارٍ الاستماع… اضغط للإيقاف'
                    : 'ابدأ التسميع بصوتك'),
                onPressed: !_consented
                    ? null
                    : _listening
                        ? () => _stopListening(ayah.text)
                        : () => _startListening(ayah.text),
              ),
              if (_spoken.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('ما سمعته الخدمة:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(_spoken, style: const TextStyle(height: 1.7)),
              ],
              if (_missing != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: _missing!.isEmpty
                      ? Colors.green.withValues(alpha: 0.10)
                      : Colors.orange.withValues(alpha: 0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _missing!.isEmpty
                          ? 'سمعنا كل كلمات الآية بحمد الله. راجع التجويد مع معلّم للتأكد.'
                          : 'قد تكون هناك كلمات تحتاج مراجعة: ${_missing!.join('، ')}. '
                              'قد يكون الخطأ من سماع الخدمة، فأعد المحاولة بصوت واضح وقريب من الهاتف.',
                      style: const TextStyle(height: 1.7),
                    ),
                  ),
                ),
              ],
              if (_message != null) ...[
                const SizedBox(height: 14),
                Card(
                  color: Colors.red.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(_message!, style: const TextStyle(height: 1.7)),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
