import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import 'core.dart';
import 'quran.dart';

/// دليل الأسماء المطلوبة. لا نعرض قارئًا على أنه متاح إلا إذا أعاده مصدر الصوت.
const List<String> featuredReciterNames = [
  'إبراهيم الأخضر', 'إبراهيم الجرمي', 'إبراهيم الدوسري', 'إبراهيم كشيدان',
  'أحمد السويلم', 'أحمد الحواشي', 'أحمد خليل شاهين', 'أحمد النفيس',
  'أحمد الطرابلسي', 'أحمد صابر', 'أحمد عامر', 'أحمد نعينع', 'أكرم العلاقمي',
  'محمد العالم', 'القارئ ياسين', 'أمين العمادي', 'بدر التركي', 'بندر بليلة',
  'بيشه وا قادر توفيق الصايغ', 'جمال شاكر', 'عبدالله جمعان العصيمي',
  'حاتم فريد الواعر', 'حسن صالح', 'خالد الجليل', 'خالد القحطاني',
  'خالد المهنا', 'خالد عبدالكافي', 'خليفة الطنيجي', 'رأفت الدعيس',
  'راشد داغستاني', 'سعد الغامدي', 'سعد المقرن', 'سعود الشريم', 'سيد رمضان',
  'صابر عبدالحكم', 'صالح آل طالب', 'صالح الشمراني', 'صالح البدّان',
  'صلاح البدير', 'صلاح الهاشم', 'صلاح باعثمان', 'طارق عبدالغني',
  'عادل الكلباني', 'عادل ريان', 'عبدالله بصفر', 'عبدالرحمن السديس',
  'عبدالرحمن الشحات', 'عبدالرحمن العوسي', 'عبدالرحمن الماجد',
  'عبدالرشيد صوفي', 'عبدالعزيز الأحمد', 'عبدالعزيز الزهراني',
  'عبدالله البعيجان', 'عبدالباسط عبدالصمد', 'عبدالله القرافي',
  'عبدالله الكندري', 'عبدالله خياط', 'عبدالله كامل', 'عبدالله عواد',
  'علي جابر', 'علي حجاج السوسي', 'عماد زهير حافظ', 'عمر القزابري',
  'فارس عباد', 'فؤاد الحمادي', 'فيصل الحاجري', 'ماجد الزامل', 'ماجد العقل',
  'ماهر المعيقلي', 'محمد الطبلاوي', 'محمد الفقيه', 'محمد اللحيدان',
  'محمد المحيسني', 'محمد أيوب', 'محمد جبريل', 'محمود خليل الحصري',
  'مشاري العفاسي', 'مصطفى إسماعيل', 'مصطفى اللاهوني', 'منصور السالمي',
  'إسلام صبحي', 'عمران الشحات', 'محمد أنور', 'هاني الرفاعي', 'هزاع البلوشي',
  'أيمن رشدي سويد', 'أحمد بن علي العجمي', 'صلاح بو خاطر', 'محمد المنشد',
  'مفتاح السلطني', 'يوسف العيدروس', 'محمد الكردي', 'ياسر الدوسري',
  'ياسر الفيلكاوي', 'ياسر القرشي', 'ياسر المزروعي', 'ياسر سلامة',
  'يحيى حوا', 'يوسف الشويعي', 'وديع اليمني', 'وليد النائحي',
  'هاشم أبو دلال', 'نورين محمد صديق', 'علي البنا', 'مروان العكري',
  'أحمد خضر', 'أحمد طالب بن عبدالله الموسى', 'عبدالرحمن مسعد',
];

const String _apiBase = 'https://api.mp3quran.net/v4';

/// روابط البث التي زوّد بها صاحب المشروع؛ قد تتوقف بعض الخوادم أو تتغير روابطها.
const List<AudioRadioStation> _ownerProvidedStations = [
  AudioRadioStation('إذاعة القرآن الكريم - البحرين', 'https://5c7b683162943.streamlock.net/live/ngrp:radio-106-1_all/playlist.m3u8'),
  AudioRadioStation('إذاعة القرآن الكريم - عُمان', 'https://partwota.cdn.mgmlcdn.com/quranrdoorg/quranrdo.stream_aac/chunklist.m3u8'),
  AudioRadioStation('إذاعة القرآن الكريم - الأردن', 'https://jrtv-live.ercdn.net/jrradio/quranradio.m3u8'),
  AudioRadioStation('إذاعة القرآن الكريم - الجزائر', 'https://webradio1.tda.dz:8001/Coran_64K.mp3'),
  AudioRadioStation('الشيخ محمود خليل الحصري', 'https://qurango.net/radio/mahmoud_khalil_alhussary'),
  AudioRadioStation('الشيخ عبدالباسط عبدالصمد', 'https://radio.mp3islam.com/listen/abdulbasit/radio.mp3'),
  AudioRadioStation('الشيخ محمد صديق المنشاوي', 'https://radio.mp3islam.com/listen/minshawi/radio.mp3'),
  AudioRadioStation('الشيخ سعد الغامدي', 'https://serverkw.quran-uni.com:8026/'),
  AudioRadioStation('أذان وإقامة', 'https://azuracast-canada.myautodj.com/listen/adhane_92100/radio.mp3'),
  AudioRadioStation('مسجد الطيبة - بولتون', 'https://taiyabahmbolton.radioca.st/stream'),
  AudioRadioStation('راديو FM93', 'https://whmsonic.radio.gov.pk:7002/stream?type=http&nocache=12'),
  AudioRadioStation('Quran For The Soul', 'https://islamicbulletin.site:8102/stream'),
  AudioRadioStation('بث صوتي إضافي 1', 'https://l3.itworkscdn.net/smcquranlive/quranradiolive/icecast.audio'),
  AudioRadioStation('بث صوتي إضافي 2', 'https://audio.osina.cloud:7987/stream'),
];

class AudioReciter {
  final String code;
  final String name;
  const AudioReciter(this.code, this.name);
  factory AudioReciter.fromJson(Map<String, dynamic> j) =>
      AudioReciter(j['code'] as String, j['name'] as String? ?? 'قارئ');
}

class VideoChannel {
  final String name;
  final String url;
  const VideoChannel(this.name, this.url);
}

/// القنوات المرئية الواردة في ملف Streams-Url.txt.
const List<VideoChannel> _ownerProvidedVideoChannels = [
  VideoChannel('بث المسجد الحرام - مكة المكرمة', 'https://cdn-globecast.akamaized.net/live/eds/saudi_quran/hls_roku/saudi_quran-avc1_600000=2-mp4a_145600_ara=3.m3u8'),
  VideoChannel('بث المسجد النبوي - المدينة المنورة', 'https://cdn-globecast.akamaized.net/live/eds/saudi_sunnah/hls_roku/saudi_sunnah-avc1_600000=2-mp4a_145600_ara=3.m3u8'),
  VideoChannel('قناة القرآن الكريم - البحرين', 'https://5c7b683162943.streamlock.net/live/ngrp:bahrainquran_all/playlist.m3u8'),
  VideoChannel('قناة اقرأ', 'https://playlist.fasttvcdn.com/pl/dlkqw1ftuvuuzkcb4pxdcg/Iqraafasttv2/playlist/0.m3u8'),
  VideoChannel('قناة قطر للقرآن الكريم', 'https://qatartv.akamaized.net/hls/live/20000612/qtvquran/stream_04/index.m3u8'),
  VideoChannel('الإذاعة المرئية السعودية', 'https://live.kwikmotion.com/sbrksaquranradiolive/srpksaquranradio/chunks.m3u8'),
  VideoChannel('بث مرئي إضافي', 'https://eustr73.mediatriple.net/videoonlylive/mtikoimxnztxlive/broadcast_5e3c14192aa92.smil/mt.m3u8'),
];

class VideoChannelPlayer extends StatefulWidget {
  const VideoChannelPlayer({super.key});
  @override
  State<VideoChannelPlayer> createState() => _VideoChannelPlayerState();
}

class _VideoChannelPlayerState extends State<VideoChannelPlayer> {
  VideoPlayerController? _controller;
  String? _selected;
  bool _loading = false;
  String? _error;

  Future<void> _play(VideoChannel channel) async {
    setState(() { _loading = true; _error = null; _selected = channel.url; });
    final old = _controller;
    _controller = null;
    await old?.dispose();
    final controller = VideoPlayerController.networkUrl(Uri.parse(channel.url));
    _controller = controller;
    try {
      await controller.initialize().timeout(const Duration(seconds: 25));
      await controller.setLooping(false);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() { _controller = null; _error = 'تعذّر تشغيل القناة. قد يكون رابط البث متوقفًا أو غير مدعوم.'; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() { _controller?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [forest, Color(0xFF123B32)])), child: const Column(children: [Icon(Icons.live_tv_rounded, size: 44, color: Color(0xFFE5C477)), SizedBox(height: 8), Text('القنوات الإسلامية المباشرة', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)), Text('اختر قناة لبدء المشاهدة', style: TextStyle(color: Colors.white70))])),
    if (_controller?.value.isInitialized == true) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: AspectRatio(aspectRatio: _controller!.value.aspectRatio, child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Stack(alignment: Alignment.center, children: [VideoPlayer(_controller!), IconButton(onPressed: () { setState(() { _controller!.value.isPlaying ? _controller!.pause() : _controller!.play(); }); }, iconSize: 54, color: Colors.white, icon: Icon(_controller!.value.isPlaying ? Icons.pause_circle : Icons.play_circle))])))),
    if (_loading) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
    if (_error != null) Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
    for (final channel in _ownerProvidedVideoChannels) Card(child: ListTile(leading: const CircleAvatar(backgroundColor: Color(0xFFE8D9AC), child: Icon(Icons.live_tv, color: forest)), title: Text(channel.name), subtitle: Text(_selected == channel.url ? 'القناة المختارة' : 'بث مرئي مباشر'), trailing: const Icon(Icons.play_circle_fill, color: forest, size: 32), onTap: _loading ? null : () => _play(channel))),
    const Padding(padding: EdgeInsets.all(8), child: Text('قد لا تعمل بعض الروابط حسب توفر خادم البث أو دعم صيغة HLS على الجهاز.', style: TextStyle(color: Colors.grey, fontSize: 12))),
  ]);
}

class AudioRadioStation {
  final String name;
  final String url;
  const AudioRadioStation(this.name, this.url);
  factory AudioRadioStation.fromJson(Map<String, dynamic> j) => AudioRadioStation(
    (j['name'] ?? j['radio_name'] ?? j['title'] ?? 'إذاعة إسلامية').toString(),
    (j['url'] ?? j['radio_url'] ?? j['radioUrl'] ?? '').toString(),
  );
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
    .toLowerCase()
    .replaceAll(RegExp(r'[ًٌٍَُِّْـٰٕٓٔۖۗۚۛۜ۞]'), '')
    .replaceAll('أ', 'ا').replaceAll('إ', 'ا').replaceAll('آ', 'ا')
    .replaceAll('ٱ', 'ا').replaceAll('ؤ', 'و').replaceAll('ئ', 'ي')
    .replaceAll('ى', 'ي').replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[\s\u200f\u200e]+'), ' ').trim();

String _safeFilePart(String value) => value.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

bool _matchesArabicQuery(String text, String query) {
  final normalizedText = _normalArabic(text);
  final terms = _normalArabic(query).split(' ').where((e) => e.isNotEmpty);
  return terms.every(normalizedText.contains);
}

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
  final TextEditingController _reciterSearchController = TextEditingController();
  String _reciterSearch = '';
  String? _error;
  Set<String> _downloaded = {}; // "reciter:surah"
  double? _downloadProgress;
  Timer? _sleepTimer;
  DateTime? _sleepEndsAt;
  int? _sleepMinutes;
  String _listenMode = 'quran';
  bool _radioLoading = true;
  List<AudioRadioStation> _radioStations = [];
  String? _radioError;
  AudioRadioStation? _selectedRadio;

  @override
  void initState() {
    super.initState();
    _refreshDownloaded();
    _loadReciters();
    _loadRadios();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _client.close();
    _reciterSearchController.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await _client.get(Uri.parse('$_apiBase$path'), headers: {'Accept-Language': 'ar'}).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}');
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<void> _loadRadios() async {
    // نعرض روابط صاحب المشروع فورًا، ثم نضيف المحطات التي يعيدها الكتالوج الخارجي.
    final local = List<AudioRadioStation>.from(_ownerProvidedStations);
    try {
      final json = await _getJson('/radios?language=ar');
      final rows = (json['data'] as List? ?? []).whereType<Map<String, dynamic>>();
      final remote = rows.map(AudioRadioStation.fromJson)
          .where((r) => r.url.startsWith('https://')).toList();
      final seen = <String>{for (final r in local) r.url};
      for (final station in remote) {
        if (seen.add(station.url)) local.add(station);
      }
      if (!mounted) return;
      setState(() {
        _radioStations = local;
        _radioLoading = false;
        if (_selectedRadio == null && local.isNotEmpty) _selectedRadio = local.first;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _radioStations = local;
        _radioLoading = false;
        _radioError = 'نعرض الروابط المضافة للمشروع. قد تتوقف بعض المحطات مؤقتًا حسب خادم البث.';
        if (_selectedRadio == null && local.isNotEmpty) _selectedRadio = local.first;
      });
    }
  }

  Future<void> _playRadio(AudioRadioStation station) async {
    setState(() { _loading = true; _error = null; _selectedRadio = station; });
    try {
      await _player.setUrl(station.url);
      await _player.play();
    } catch (_) {
      if (mounted) setState(() => _radioError = 'تعذّر تشغيل هذه الإذاعة. قد يكون البث متوقفًا مؤقتًا.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildRadioView() {
    if (_radioLoading) return const Center(child: CircularProgressIndicator());
    if (_radioStations.isEmpty) return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.radio_rounded, size: 52, color: forest),
        const SizedBox(height: 12),
        Text(_radioError ?? 'لا توجد إذاعات متاحة حاليًا', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () { setState(() { _radioLoading = true; _radioError = null; }); _loadRadios(); }, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
      ]),
    ));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [forest, Color(0xFF123B32)]),
      ), child: const Column(children: [
        Icon(Icons.radio_rounded, size: 46, color: Color(0xFFE5C477)),
        SizedBox(height: 8),
        Text('إذاعات طريق الهدى', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text('استمع للبث المباشر عبر الإنترنت', style: TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 14),
      if (_radioError != null) Padding(padding: const EdgeInsets.all(8), child: Text(_radioError!, style: const TextStyle(color: Colors.red))),
      for (final station in _radioStations) Card(
        child: ListTile(
          leading: const CircleAvatar(backgroundColor: Color(0xFFE8D9AC), child: Icon(Icons.radio, color: forest)),
          title: Text(station.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(identical(station, _selectedRadio) ? 'المحطة المختارة' : 'بث مباشر'),
          trailing: IconButton(
            tooltip: 'استمع',
            icon: Icon(_selectedRadio?.url == station.url && _player.playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: forest, size: 34),
            onPressed: _loading ? null : () async {
              if (_selectedRadio?.url == station.url && _player.playing) { await _player.pause(); setState(() {}); }
              else { await _playRadio(station); }
            },
          ),
          onTap: () => _playRadio(station),
        ),
      ),
      const Padding(padding: EdgeInsets.all(8), child: Text('تعتمد قائمة الإذاعات وروابط البث على المصدر الخارجي، وقد تتغير الإتاحة أو تتوقف بعض المحطات. يلزم اتصال بالإنترنت.', style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.6))),
    ]);
  }

  Future<void> _loadReciters() async {
    try {
      final json = await _getJson('/reciters?all=true&locale=ar');
      final rows = (json['data'] as List? ?? []).whereType<Map<String, dynamic>>();
      final wantedOrder = featuredReciterNames.map(_normalArabic).toList();
      final found = rows.map(AudioReciter.fromJson).toList();
      // اعرض كل القراء الذين يوفرهم المصدر، مع تقديم الأسماء التي طلبها المستخدم.
      found.sort((a, b) {
        final ai = wantedOrder.indexOf(_normalArabic(a.name));
        final bi = wantedOrder.indexOf(_normalArabic(b.name));
        if (ai == -1 && bi == -1) return a.name.compareTo(b.name);
        if (ai == -1) return 1;
        if (bi == -1) return -1;
        return ai.compareTo(bi);
      });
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

  String get _downloadKey => '${_safeFilePart(_selectedRecitation?.code ?? 'none')}:$_surahNumber';

  Future<Directory> _audioDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/recitations');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _fileFor(String reciter, int surah) async {
    final dir = await _audioDir();
    return File('${dir.path}/${_safeFilePart(reciter)}_$surah.mp3');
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
      final file = await _fileFor(_safeFilePart(_selectedRecitation?.code ?? 'none'), _surahNumber);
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
    if (_downloadProgress != null || _selectedRecitation == null) return;
    setState(() {
      _downloadProgress = 0;
      _error = null;
    });
    final client = http.Client();
    File? partial;
    IOSink? sink;
    try {
      final url = await _audioUrl();
      final uri = Uri.parse(url);
      if (uri.scheme != 'https' && uri.scheme != 'http') {
        throw const FormatException('رابط صوت غير صالح');
      }
      final file = await _fileFor(_safeFilePart(_selectedRecitation!.code), _surahNumber);
      partial = File('${file.path}.part');
      final response = await client.send(http.Request('GET', uri))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      sink = partial.openWrite();
      var received = 0;
      final total = response.contentLength ?? 0;
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0 && mounted) {
          setState(() => _downloadProgress = (received / total).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;
      if (await file.exists()) await file.delete();
      await partial.rename(file.path);
      await _refreshDownloaded();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('تم تنزيل السورة، ويمكنك سماعها دون إنترنت ✓'),
        ));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'فشل التنزيل. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.');
      }
    } finally {
      if (sink != null) await sink.close();
      client.close();
      if (partial != null && await partial.exists()) await partial.delete();
      if (mounted) setState(() => _downloadProgress = null);
    }
  }

  Future<void> _deleteDownload() async {
    final file = await _fileFor(_safeFilePart(_selectedRecitation?.code ?? 'none'), _surahNumber);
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

  Future<void> _changeSurah(int direction) async {
    final available = (_selectedRecitation?.surahs ?? <int>[]).toList()..sort();
    if (available.isEmpty) return;
    final currentIndex = available.indexOf(_surahNumber);
    final nextIndex = currentIndex < 0
        ? available.indexWhere((n) => direction > 0 ? n > _surahNumber : n < _surahNumber)
        : currentIndex + direction;
    if (nextIndex < 0 || nextIndex >= available.length) return;
    setState(() => _surahNumber = available[nextIndex]);
    await _player.stop();
    await _play();
  }

  Future<void> _seekBy(int seconds) async {
    final target = _player.position + Duration(seconds: seconds);
    final duration = _player.duration;
    var bounded = target < Duration.zero ? Duration.zero : target;
    if (duration != null && bounded > duration) bounded = duration;
    await _player.seek(bounded);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('استمع للقرآن')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(10, 12, 10, 4), child: SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'quran', label: Text('القرآن'), icon: Icon(Icons.menu_book_rounded)),
            ButtonSegment(value: 'radio', label: Text('الإذاعات'), icon: Icon(Icons.radio_rounded)),
            ButtonSegment(value: 'video', label: Text('القنوات'), icon: Icon(Icons.live_tv_rounded)),
          ],
          selected: {_listenMode},
          onSelectionChanged: (v) async {
            if (v.first != 'quran') await _player.stop();
            setState(() => _listenMode = v.first);
          },
        )),
        Expanded(child: _listenMode == 'radio' ? _buildRadioView() : _listenMode == 'video' ? const VideoChannelPlayer() : FutureBuilder<List<Surah>>(
        future: QuranRepository.load(),
        builder: (context, snapshot) {
          final surahs = snapshot.data;
          return ListenableBuilder(
            listenable: state,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [forest, Color(0xFF123B32)],
                    ),
                    boxShadow: [BoxShadow(color: forest.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Column(children: [
                    const Icon(Icons.menu_book_rounded, size: 48, color: Color(0xFFE5C477)),
                    const SizedBox(height: 10),
                    Text(surahs == null ? 'رحاب القرآن' : (surahs.where((e) => e.number == _surahNumber).firstOrNull?.name ?? 'رحاب القرآن'),
                      style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    const Text('استمع بتدبّر وطمأنينة', style: TextStyle(color: Colors.white70)),
                  ]),
                ),
                const SizedBox(height: 18),
                if (_catalogLoading && _reciters.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                else ...[
                  TextField(
                    controller: _reciterSearchController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: 'ابحث عن قارئ',
                      hintText: 'اكتب اسم الشيخ...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _reciterSearch.isEmpty ? null : IconButton(
                        tooltip: 'مسح البحث',
                        onPressed: () { _reciterSearchController.clear(); setState(() => _reciterSearch = ''); },
                        icon: const Icon(Icons.close),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) => setState(() => _reciterSearch = value),
                  ),
                  const SizedBox(height: 10),
                  Builder(builder: (context) {
                    final query = _normalArabic(_reciterSearch);
                    final visibleReciters = _reciters.where((r) => query.isEmpty || _matchesArabicQuery(r.name, query)).toList();
                    final selectedCode = visibleReciters.any((r) => r.code == _selectedReciter?.code) ? _selectedReciter?.code : null;
                    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('المتاح من المصدر: ${visibleReciters.length} قارئ', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 5),
                      if (visibleReciters.isEmpty)
                        const Padding(padding: EdgeInsets.all(12), child: Text('لا توجد نتائج مطابقة. جرّب كتابة جزء من الاسم.', textAlign: TextAlign.center))
                      else DropdownButtonFormField<String>(
                        value: selectedCode,
                        decoration: const InputDecoration(labelText: 'القارئ', border: OutlineInputBorder()),
                        items: [for (final r in visibleReciters) DropdownMenuItem(value: r.code, child: Text(r.name, overflow: TextOverflow.ellipsis))],
                        onChanged: (code) { final r = visibleReciters.where((e) => e.code == code).firstOrNull; if (r != null) _selectReciter(r); },
                      ),
                    ]);
                  }),
                ],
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
                          onPressed: () => _seekBy(-10),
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
                          onPressed: () => _seekBy(10),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: (_selectedRecitation?.surahs.any((n) => n < _surahNumber) ?? false)
                          ? () => _changeSurah(-1) : null,
                      icon: const Icon(Icons.skip_previous_rounded),
                      label: const Text('السورة السابقة'),
                    ),
                    const SizedBox(width: 12),
                    TextButton.icon(
                      onPressed: (_selectedRecitation?.surahs.any((n) => n > _surahNumber) ?? false)
                          ? () => _changeSurah(1) : null,
                      icon: const Icon(Icons.skip_next_rounded),
                      label: const Text('السورة التالية'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
      )),
      ]),
    );
  }
}
