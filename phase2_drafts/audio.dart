import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'core.dart';
import 'quran.dart';

/// قرّاء تم التحقق فعليًا من عمل روابط سورهم على Islamic Network CDN
/// بتاريخ 2026-12-09. حقوق التسجيلات لأصحابها، والاستماع شخصي.
const Map<String, String> reciters = {
  'ar.alafasy': 'مشاري راشد العفاسي',
  'ar.abdulbasitmurattal': 'عبد الباسط عبد الصمد (مرتّل)',
  'ar.abdullahalmatrood': 'عبد الله المطرود',
  'ar.abdulkareemalhazmi': 'عبد الكريم الحازمي',
  'ar.abdullahawadaljuhani': 'عبد الله عواد الجهني',
  'ar.abdullahbasfar': 'عبد الله بصفر',
};

String surahAudioUrl(String reciterId, int surah) =>
    'https://cdn.islamic.network/quran/audio-surah/128/$reciterId/$surah.mp3';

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
  String? _error;
  Set<String> _downloaded = {}; // "reciter:surah"
  double? _downloadProgress;

  @override
  void initState() {
    super.initState();
    _refreshDownloaded();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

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
      _downloaded.contains('${widget.state.reciterId}:$_surahNumber');

  Future<void> _play() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await _fileFor(widget.state.reciterId, _surahNumber);
      if (await file.exists()) {
        await _player.setFilePath(file.path);
      } else {
        await _player.setUrl(
            surahAudioUrl(widget.state.reciterId, _surahNumber));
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
      final url = surahAudioUrl(widget.state.reciterId, _surahNumber);
      final request = http.Request('GET', Uri.parse(url));
      final response =
          await http.Client().send(request).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final file = await _fileFor(widget.state.reciterId, _surahNumber);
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
    final file = await _fileFor(widget.state.reciterId, _surahNumber);
    if (await file.exists()) await file.delete();
    await _refreshDownloaded();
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
                DropdownButtonFormField<String>(
                  initialValue: state.reciterId,
                  decoration: const InputDecoration(
                      labelText: 'القارئ', border: OutlineInputBorder()),
                  items: [
                    for (final e in reciters.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value))
                  ],
                  onChanged: (v) {
                    if (v != null) state.setReciter(v);
                  },
                ),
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
                          onPressed: _loading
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
                else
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
                  'المصدر: Islamic Network CDN (AlQuran Cloud). حقوق التسجيلات لأصحابها، '
                  'والاستماع والتنزيل للاستخدام الشخصي. لا توجد ملفات صوتية مضمّنة داخل التطبيق.',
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
