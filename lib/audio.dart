import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'core.dart';
import 'quran.dart';

/// دليل الأسماء المطلوبة. لا نعرض قارئًا على أنه متاح إلا إذا أعاده مصدر الصوت.
const List<String> featuredReciterNames = [
  // القراء الأساسيون
  'عبدالباسط عبدالصمد', 'محمد صديق المنشاوي', 'محمود خليل الحصري',
  'مصطفى إسماعيل', 'محمود علي البنا', 'أبو العينين شعيشع', 'محمد رفعت',
  'كامل يوسف البهتيمي', 'طه الفشني', 'عبدالعظيم زاهر',
  'مشاري العفاسي', 'مشاري راشد العفاسي', 'ماهر المعيقلي', 'عبدالرحمن السديس',
  'سعود الشريم', 'ياسر الدوسري', 'فارس عباد', 'هاني الرفاعي', 'أحمد العجمي',
  'إدريس أبكر', 'ناصر القطامي', 'عبدالمحسن القاسم', 'بندر بليلة', 'بدر بليلة',
  'علي جابر', 'عبدالله بصفر', 'عبدالرحمن مسعد', 'إسلام صبحي',
  'عبدالرحمن محسن', 'هزاع البلوشي', 'محمد اللحيدان', 'عمر هشام العربي',
  'محمد ديبيروف',
  // الأسماء الإضافية التي طلب المستخدم إدراجها
  'إبراهيم الأخضر', 'إبراهيم الجبري', 'إبراهيم الدوسري', 'إبراهيم كسيدان',
  'أحمد السويلم', 'أحمد الحواشي', 'أحمد خليل شاهين', 'أحمد النفيس',
  'أحمد الطرابلسي', 'أحمد تبيش', 'أحمد عامر', 'أحمد صابر', 'أنس العمادي',
  'بدر التركي', 'بيشه وا قادر الكردي', 'توفيق الصايغ', 'جمال شاكر عبدالله',
  'جمعان العصيمي', 'حاتم فريد الواعر', 'حسن صالح', 'خالد الجليل',
  'خالد القحطاني', 'خالد عبدالكافي', 'خالد المهنا', 'خالد كريمي',
  'خليفة الطنيجي', 'رائد الداعس', 'زكي داغستاني', 'سعد الغامدي',
  'سعد المقرن', 'سهيل ياسين', 'سلمان الصديق', 'سيد أحمد هاشمي',
  'سيد رمضان', 'صالح آل طالب', 'صالح الشمراني', 'صلاح الهاشم',
  'صلاح با عثمان', 'صلاح البدير', 'طارق عبدالغني دعوب', 'عبدالرشيد صوفي',
  'عبدالرحمن العوسي', 'عبدالرحمن الشحات', 'عبدالعزيز الأحمد',
  'عبدالعزيز الزهراني', 'عبدالله العجمي', 'عبدالله الكندري',
  'عبدالله الخليف', 'عبدالله بن عون', 'علي حجاج السويسي', 'عمر القزابري',
  'فؤاد المخزومي', 'فيصل الهاجري', 'ماهر شخاشيرو', 'محمد أيوب',
  'محمد صالح عالم شاه', 'محمود الشيمي', 'محمود الرفاعي', 'مروان العكري',
  'هاشم أبو دلال', 'ياسر القرشي', 'ياسر المزروعي', 'وليد الناجي', 'وديع اليمني',
];

const String _apiBase = 'https://api.mp3quran.net/v4';

class AudioReciter {
  final String code;
  final String name;
  const AudioReciter(this.code, this.name);
  factory AudioReciter.fromJson(Map<String, dynamic> j) =>
      AudioReciter(j['code'] as String, j['name'] as String? ?? 'قارئ');
}

class AudioRecitation {
  final String code;
  final String name;
  final List<int> surahs;
  const AudioRecitation(this.code, this.name, this.surahs);
  factory AudioRecitation.fromJson(Map<String, dynamic> j) => AudioRecitation(
    j['code'] as String,
    (j['style'] == 'mujawwad' ? 'مجود' : j['style'] == 'murattal' ? 'مرتل' : 'تلاوة') +
      (j['riwayahs'] is List && (j['riwayahs'] as List).isNotEmpty
        ? ' — ${((j['riwayahs'] as List).first as Map)['code']}' : ''),
    ((j['coverage'] as Map?)?['surahs'] as List? ?? []).whereType<num>().map((e) => e.toInt()).toList(),
  );
}

String _normalArabic(String value) => value
    .replaceAll(RegExp(r'[ًٌٍَُِّْـٰٕٓٔ]'), '')
    .replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا')
    .replaceAll('ى', 'ي').replaceAll('ة', 'ه').replaceAll(RegExp(r'\s+'), '');

class AudioPage extends StatefulWidget {
  final AppState state;
  const AudioPage({super.key, required this.state});
  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  final _player = AudioPlayer();
  int _surahNumber = 1;
  bool _loading = false;
  bool _catalogLoading = true;
  List<AudioReciter> _reciters = [];
  List<AudioRecitation> _recitations = [];
  AudioReciter? _selectedReciter;
  AudioRecitation? _selectedRecitation;
  String? _catalogError;
  final http.Client _client = http.Client();
  String? _error;
  Set<String> _downloaded = {}; // "reciter:surah"
  double? _downloadProgress;
  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;
  int? _sleepMinutes;

  @override
  void initState() {
    super.initState();
    _refreshDownloaded();
    _loadReciters();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _client.close();
    _player.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await _client.get(Uri.parse('$_apiBase$path'), headers: {'Accept-Language': 'ar'}).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}');
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<void> _loadReciters() async {
    try {
      final json = await _getJson('/reciters?all=true&locale=ar');
      final rows = (json['data'] as List? ?? []).whereType<Map<String, dynamic>>();
      final wanted = featuredReciterNames.map(_normalArabic).toSet();
      final found = rows.map(AudioReciter.fromJson).where((r) => wanted.contains(_normalArabic(r.name))).toList();
      if (!mounted) return;
      setState(() { _reciters = found; _catalogLoading = false; });
      if (found.isNotEmpty) {
        final preferred = found.where((r) => r.code == widget.state.reciterId).firstOrNull ?? found.first;
        await _selectReciter(preferred, persist: false);
      }
    } catch (_) {
      if (mounted) setState(() { _catalogLoading = false; _catalogError = 'تعذّر تحميل قائمة القرّاء. تحقق من الإنترنت ثم أعد فتح القسم.'; });
    }
  }

  Future<void> _selectReciter(AudioReciter reciter, {bool persist = true}) async {
    setState(() { _selectedReciter = reciter; _selectedRecitation = null; _recitations = []; _catalogLoading = true; });
    try {
      final json = await _getJson('/recitations?reciter=${Uri.encodeQueryComponent(reciter.code)}&all=true&locale=ar');
      final rows = (json['data'] as List? ?? []).whereType<Map<String, dynamic>>();
      final items = rows.map(AudioRecitation.fromJson).toList();
      if (!mounted) return;
      setState(() { _recitations = items; _selectedRecitation = items.isEmpty ? null : items.first; _catalogLoading = false; });
      if (persist) widget.state.setReciter(reciter.code);
    } catch (_) {
      if (mounted) setState(() { _catalogLoading = false; _catalogError = 'تعذّر تحميل الروايات المتاحة لهذا القارئ.'; });
    }
  }

  Future<String> _audioUrl() async {
    final recitation = _selectedRecitation;
    if (recitation == null || !recitation.surahs.contains(_surahNumber)) {
      throw StateError('هذه السورة غير متاحة لهذه الرواية');
    }
    final json = await _getJson('/recitations/${Uri.encodeComponent(recitation.code)}/surahs/$_surahNumber');
    final data = json['data'] as Map<String, dynamic>;
    final files = data['files'] as Map<String, dynamic>;
    final original = files['original'] as Map<String, dynamic>;
    return original['url'] as String;
  }

  String get _downloadKey => '${(_selectedRecitation?.code ?? 'none').replaceAll('/', '_')}:$_surahNumber';

  Future<Directory> _audioDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/recitations');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _fileFor(String reciter, int surah) async {
    final dir = await _audioDir();
    return File('${dir.path}/${reciter}_$surah.mp3');
  }

  Future<void> _refreshDownloaded() async {
    final dir = await _audioDir();
    final found = <String>{};
    await for (final f in dir.list()) {
      final name = f.path.split('/').last;
      final m = RegExp(r'^(.+)_(\d+)\.mp3$').firstMatch(name);
      if (m != null) found.add('${m.group(1)}:${m.group(2)}');
    }
    if (mounted) setState(() => _downloaded = found);
  }

  bool get _isDownloaded =>
      _downloaded.contains(_downloadKey);

  Future<void> _play() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await _fileFor((_selectedRecitation?.code ?? 'none').replaceAll('/', '_'), _surahNumber);
      if (await file.exists()) {
        await _player.setFilePath(file.path);
      } else {
        await _player.setUrl(await _audioUrl());
      }
      await _player.play();
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'تعذّر تشغيل التلاوة. تأكد من اتصالك بالإنترنت، أو نزّل السورة أولًا للاستماع دون إنترنت.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download() async {
    setState(() {
      _downloadProgress = 0;
      _error = null;
    });
    try {
      final url = await _audioUrl();
      final request = http.Request('GET', Uri.parse(url));
      final client = http.Client();
      final response = await client.send(request).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final file = await _fileFor((_selectedRecitation?.code ?? 'none').replaceAll('/', '_'), _surahNumber);
      final sink = file.openWrite();
      var received = 0;
      final total = response.contentLength ?? 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && mounted) {
          setState(() => _downloadProgress = received / total);
        }
      }
      await sink.close();
      client.close();
      await _refreshDownloaded();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('تم تنزيل السورة، ويمكنك سماعها دون إنترنت ✓')));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'فشل التنزيل. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _downloadProgress = null);
    }
  }

  Future<void> _deleteDownload() async {
    final file = await _fileFor((_selectedRecitation?.code ?? 'none').replaceAll('/', '_'), _surahNumber);
    if (await file.exists()) await file.delete();
    await _refreshDownloaded();
  }

  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      setState(() { _sleepMinutes = null; _sleepEndsAt = null; });
      return;
    }
    setState(() {
      _sleepMinutes = minutes;
      _sleepEndsAt = DateTime.now().add(Duration(minutes: minutes));
    });
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await _player.pause();
      if (mounted) {
        setState(() { _sleepMinutes = null; _sleepEndsAt = null; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('انتهى مؤقت النوم، تم إيقاف التلاوة.')),
        );
      }
    });
  }

  Future<void> _chooseSleepTimer() async {
    final selected = await showModalBottomSheet<int?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('مؤقت إيقاف التلاوة', textAlign: TextAlign.center)),
          for (final m in [15, 30, 45, 60, 90])
            ListTile(
              leading: const Icon(Icons.bedtime_outlined),
              title: Text('$m دقيقة'),
              onTap: () => Navigator.pop(ctx, m),
            ),
          if (_sleepMinutes != null)
            ListTile(
              leading: const Icon(Icons.timer_off_outlined),
              title: const Text('إلغاء المؤقت'),
              onTap: () => Navigator.pop(ctx, 0),
            ),
        ]),
      ),
    );
    if (selected == 0) {
      _setSleepTimer(null);
    } else if (selected != null) {
      _setSleepTimer(selected);
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('استمع للقرآن')),
      body: FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          final surahs = snapshot.data;
          return ListenableBuilder(
            listenable: state,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(Icons.headphones, size: 56, color: forest),
                const SizedBox(height: 16),
                if (_catalogLoading && _reciters.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                else
                  DropdownButtonFormField<String>(
                    value: _selectedReciter?.code,
                    decoration: const InputDecoration(labelText: 'القارئ', border: OutlineInputBorder()),
                    items: [for (final r in _reciters) DropdownMenuItem(value: r.code, child: Text(r.name))],
                    onChanged: (code) { final r = _reciters.where((e) => e.code == code).firstOrNull; if (r != null) _selectReciter(r); },
                  ),
                const SizedBox(height: 12),
                if (_recitations.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: _selectedRecitation?.code,
                    decoration: const InputDecoration(labelText: 'الرواية / نوع التلاوة', border: OutlineInputBorder()),
                    items: [for (final r in _recitations) DropdownMenuItem(value: r.code, child: Text(r.name, overflow: TextOverflow.ellipsis))],
                    onChanged: (code) { final r = _recitations.where((e) => e.code == code).firstOrNull; if (r != null) setState(() { _selectedRecitation = r; if (_selectedReciter != null) widget.state.setReciter(_selectedReciter!.code); }); },
                  ),
                if (_catalogError != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_catalogError!, style: const TextStyle(color: Colors.red))),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: _surahNumber,
                  decoration: const InputDecoration(
                      labelText: 'السورة', border: OutlineInputBorder()),
                  items: [
                    if (surahs != null)
                      for (final s in surahs)
                        DropdownMenuItem(
                            value: s.number,
                            child: Text('${s.number}. ${s.name}'))
                  ],
                  onChanged: (v) =>
                      setState(() => _surahNumber = v ?? 1),
                ),
                const SizedBox(height: 20),
                StreamBuilder<PlayerState>(
                  stream: _player.playerStateStream,
                  builder: (context, snap) {
                    final playing = snap.data?.playing ?? false;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.replay_10),
                          tooltip: 'رجوع 10 ثوانٍ',
                          onPressed: () => _player.seek(
                              _player.position - const Duration(seconds: 10)),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: forest,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(20),
                          ),
                          onPressed: _loading || _selectedRecitation == null || !_selectedRecitation!.surahs.contains(_surahNumber)
                              ? null
                              : playing
                                  ? _player.pause
                                  : _play,
                          child: _loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : Icon(playing ? Icons.pause : Icons.play_arrow,
                                  size: 40),
                        ),
                        IconButton(
                          iconSize: 40,
                          icon: const Icon(Icons.forward_10),
                          tooltip: 'تقديم 10 ثوانٍ',
                          onPressed: () => _player.seek(
                              _player.position + const Duration(seconds: 10)),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                StreamBuilder<Duration>(
                  stream: _player.positionStream,
                  builder: (context, snap) {
                    final pos = snap.data ?? Duration.zero;
                    final dur = _player.duration ?? Duration.zero;
                    return Column(
                      children: [
                        Slider(
                          value: dur.inMilliseconds == 0
                              ? 0
                              : pos.inMilliseconds
                                  .clamp(0, dur.inMilliseconds)
                                  .toDouble(),
                          max: dur.inMilliseconds == 0
                              ? 1
                              : dur.inMilliseconds.toDouble(),
                          onChanged: dur.inMilliseconds == 0
                              ? null
                              : (v) => _player
                                  .seek(Duration(milliseconds: v.round())),
                        ),
                        Text('${_fmt(pos)} / ${_fmt(dur)}'),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _chooseSleepTimer,
                      icon: const Icon(Icons.bedtime_outlined),
                      label: Text(_sleepMinutes == null
                          ? 'مؤقت النوم'
                          : 'إيقاف بعد $_sleepMinutes د'),
                    ),
                    DropdownButton<double>(
                      value: _player.speed,
                      underline: const SizedBox.shrink(),
                      items: const [0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
                          .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text('${v}x'),
                              ))
                          .toList(),
                      onChanged: (v) { if (v != null) _player.setSpeed(v); },
                    ),
                  ],
                ),
                if (_sleepEndsAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'سيتوقف التشغيل تقريبًا عند ${_sleepEndsAt!.hour.toString().padLeft(2, '0')}:${_sleepEndsAt!.minute.toString().padLeft(2, '0')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),
                if (_downloadProgress != null) ...[
                  LinearProgressIndicator(value: _downloadProgress),
                  const SizedBox(height: 8),
                  Text(
                      'جارٍ التنزيل… ${(_downloadProgress! * 100).round()}٪',
                      textAlign: TextAlign.center),
                ] else if (_isDownloaded)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download_done, color: Colors.green),
                    label: const Text('منزّلة على الجهاز — اضغط لحذفها'),
                    onPressed: _deleteDownload,
                  )
                else if (_selectedRecitation != null && _selectedRecitation!.surahs.contains(_surahNumber))
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('تنزيل السورة للاستماع دون إنترنت'),
                    onPressed: _download,
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Card(
                    color: Colors.red.withValues(alpha: 0.08),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(_error!, style: const TextStyle(height: 1.6)),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const Text(
                  'مصدر بيانات التلاوات: MP3Quran API. يلزم اتصال بالإنترنت للبث أو التنزيل. '
                  'التنزيلات تحفظ على جهازك للاستماع دون إنترنت. التسجيلات ليست مضمّنة داخل التطبيق؛ '
                  'ويجب مراجعة شروط المصدر وحقوق التسجيل قبل توزيع التطبيق على نطاق عام.',
                  style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.6),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
