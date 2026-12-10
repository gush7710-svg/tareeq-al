import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quranic_adhkar.dart';

const Color forest = Color(0xFF123D32);
const Color forestLight = Color(0xFF1E5C4B);
const Color gold = Color(0xFFC9A227);
const Color goldSoft = Color(0xFFD6B56D);
const Color cream = Color(0xFFF7F5EF);

class City {
  final String name;
  final double lat;
  final double lng;
  const City(this.name, this.lat, this.lng);
}

/// مدن مصرية رئيسية بإحداثيات جغرافية معروفة (مركز المدينة تقريبًا).
const List<City> egyptCities = [
  City('القاهرة', 30.0444, 31.2357),
  City('الجيزة', 30.0131, 31.2089),
  City('الإسكندرية', 31.2001, 29.9187),
  City('المنصورة', 31.0409, 31.3785),
  City('طنطا', 30.7865, 31.0004),
  City('الزقازيق', 30.5877, 31.5020),
  City('الإسماعيلية', 30.5965, 32.2715),
  City('بورسعيد', 31.2653, 32.3019),
  City('السويس', 29.9668, 32.5498),
  City('دمياط', 31.4175, 31.8144),
  City('كفر الشيخ', 31.1107, 30.9388),
  City('بنها', 30.4667, 31.1833),
  City('شبين الكوم', 30.5549, 31.0106),
  City('الفيوم', 29.3084, 30.8428),
  City('بني سويف', 29.0661, 31.0994),
  City('المنيا', 28.1099, 30.7503),
  City('أسيوط', 27.1783, 31.1859),
  City('سوهاج', 26.5570, 31.6948),
  City('قنا', 26.1551, 32.7160),
  City('الأقصر', 25.6872, 32.6396),
  City('أسوان', 24.0889, 32.8998),
  City('الغردقة', 27.2579, 33.8116),
  City('شرم الشيخ', 27.9158, 34.3310),
  City('العريش', 31.1313, 33.7984),
  City('مرسى مطروح', 31.3543, 27.2373),
];

const Map<String, String> calculationMethods = {
  'egyptian': 'الهيئة المصرية العامة للمساحة',
  'muslimWorldLeague': 'رابطة العالم الإسلامي',
  'ummAlQura': 'أم القرى (مكة المكرمة)',
  'karachi': 'جامعة العلوم الإسلامية كراتشي',
  'northAmerica': 'أمريكا الشمالية ISNA',
  'kuwait': 'الكويت',
  'qatar': 'قطر',
  'dubai': 'دبي',
  'turkiye': 'تركيا (ديانت تقريبي)',
};

class Dhikr {
  final String text;
  final int count;
  final String source;
  const Dhikr(this.text, this.count, this.source);
}

class AdhkarCategory {
  final String id;
  final String title;
  final IconData icon;
  final List<Dhikr> items;
  const AdhkarCategory(this.id, this.title, this.icon, this.items);
}

/// أذكار مشهورة موثّقة من حصن المسلم وكتب السنة، مع ذكر المصدر لكل ذكر.
/// النصوص القرآنية مأخوذة من ملف المصحف العثماني المضمّن، لا مكتوبة يدويًا.
final List<AdhkarCategory> adhkarCategories = [
  AdhkarCategory('morning', 'أذكار الصباح', Icons.wb_sunny_outlined, [
    const Dhikr(ayatAlKursi, 1, 'سورة البقرة، الآية 255'),
    const Dhikr(alIkhlas, 3, 'سورة الإخلاص — رواه أبو داود والترمذي'),
    const Dhikr(alFalaq, 3, 'سورة الفلق — رواه أبو داود والترمذي'),
    const Dhikr(anNas, 3, 'سورة الناس — رواه أبو داود والترمذي'),
    const Dhikr(
        'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك عليّ، وأبوء لك بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت',
        1,
        'سيد الاستغفار — رواه البخاري'),
    const Dhikr('اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور',
        1, 'رواه الترمذي'),
    const Dhikr('رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد صلى الله عليه وسلم نبيًا',
        3, 'رواه أبو داود والترمذي'),
    const Dhikr(
        'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم',
        3,
        'رواه أبو داود والترمذي'),
    const Dhikr(
        'حسبي الله لا إله إلا هو، عليه توكلت، وهو رب العرش العظيم', 7, 'رواه أبو داود'),
    const Dhikr(
        'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت',
        3,
        'رواه أبو داود'),
    const Dhikr(
        'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير',
        10,
        'رواه الترمذي'),
    const Dhikr('سبحان الله وبحمده', 100, 'رواه مسلم'),
    const Dhikr('اللهم إني أسألك علمًا نافعًا، ورزقًا طيبًا، وعملًا متقبلًا', 1,
        'رواه ابن ماجه'),
  ]),
  AdhkarCategory('evening', 'أذكار المساء', Icons.nights_stay_outlined, [
    const Dhikr(ayatAlKursi, 1, 'سورة البقرة، الآية 255'),
    const Dhikr(alIkhlas, 3, 'سورة الإخلاص — رواه أبو داود والترمذي'),
    const Dhikr(alFalaq, 3, 'سورة الفلق — رواه أبو داود والترمذي'),
    const Dhikr(anNas, 3, 'سورة الناس — رواه أبو داود والترمذي'),
    const Dhikr(
        'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك عليّ، وأبوء لك بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت',
        1,
        'سيد الاستغفار — رواه البخاري'),
    const Dhikr('اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير',
        1, 'رواه الترمذي'),
    const Dhikr('رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد صلى الله عليه وسلم نبيًا',
        3, 'رواه أبو داود والترمذي'),
    const Dhikr(
        'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم',
        3,
        'رواه أبو داود والترمذي'),
    const Dhikr(
        'حسبي الله لا إله إلا هو، عليه توكلت، وهو رب العرش العظيم', 7, 'رواه أبو داود'),
    const Dhikr(
        'أعوذ بكلمات الله التامات من شر ما خلق', 3, 'رواه مسلم والترمذي'),
    const Dhikr(
        'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير',
        10,
        'رواه الترمذي'),
    const Dhikr('سبحان الله وبحمده', 100, 'رواه مسلم'),
  ]),
  AdhkarCategory('after_prayer', 'أذكار بعد الصلاة', Icons.mosque_outlined, [
    const Dhikr('أستغفر الله', 3, 'رواه مسلم'),
    const Dhikr('اللهم أنت السلام، ومنك السلام، تباركت يا ذا الجلال والإكرام', 1,
        'رواه مسلم'),
    const Dhikr(
        'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير، اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد',
        1,
        'متفق عليه'),
    const Dhikr('سبحان الله', 33, 'رواه مسلم'),
    const Dhikr('الحمد لله', 33, 'رواه مسلم'),
    const Dhikr('الله أكبر', 33, 'رواه مسلم'),
    const Dhikr(ayatAlKursi, 1, 'سورة البقرة 255 — رواه النسائي'),
    const Dhikr(alIkhlas, 1, 'سورة الإخلاص — رواه أبو داود والترمذي (ثلاثًا بعد الفجر والمغرب)'),
    const Dhikr(alFalaq, 1, 'سورة الفلق — رواه أبو داود والترمذي (ثلاثًا بعد الفجر والمغرب)'),
    const Dhikr(anNas, 1, 'سورة الناس — رواه أبو داود والترمذي (ثلاثًا بعد الفجر والمغرب)'),
  ]),
  AdhkarCategory('sleep', 'أذكار قبل النوم', Icons.bedtime_outlined, [
    const Dhikr(ayatAlKursi, 1, 'سورة البقرة 255 — رواه البخاري'),
    const Dhikr(lastTwoBaqarah, 1, 'آخر آيتين من سورة البقرة — متفق عليه'),
    const Dhikr(alIkhlas, 3, 'سورة الإخلاص — رواه البخاري'),
    const Dhikr(alFalaq, 3, 'سورة الفلق — رواه البخاري'),
    const Dhikr(anNas, 3, 'سورة الناس — رواه البخاري'),
    const Dhikr('باسمك اللهم أموت وأحيا', 1, 'رواه البخاري ومسلم'),
    const Dhikr(
        'اللهم أسلمت نفسي إليك، وفوضت أمري إليك، ووجهت وجهي إليك، وألجأت ظهري إليك، رغبة ورهبة إليك، لا ملجأ ولا منجا منك إلا إليك، آمنت بكتابك الذي أنزلت، وبنبيك الذي أرسلت',
        1,
        'متفق عليه'),
    const Dhikr(
        'باسمك ربي وضعت جنبي وبك أرفعه، فإن أمسكت نفسي فارحمها، وإن أرسلتها فاحفظها بما تحفظ به عبادك الصالحين',
        1,
        'متفق عليه'),
    const Dhikr('سبحان الله', 33, 'متفق عليه'),
    const Dhikr('الحمد لله', 33, 'متفق عليه'),
    const Dhikr('الله أكبر', 34, 'متفق عليه'),
    const Dhikr('اللهم قني عذابك يوم تبعث عبادك', 3, 'رواه أبو داود والترمذي'),
  ]),
];

/// اتجاه القبلة بالدرجات من الشمال الحقيقي باتجاه عقارب الساعة.
/// إحداثيات الكعبة: 21.422487 شمالًا، 39.826206 شرقًا.
double qiblaBearing(double lat, double lng) {
  const kaabaLat = 21.422487 * math.pi / 180;
  const kaabaLng = 39.826206 * math.pi / 180;
  final phi = lat * math.pi / 180;
  final dLng = kaabaLng - lng * math.pi / 180;
  final y = math.sin(dLng);
  final x = math.cos(phi) * math.tan(kaabaLat) - math.sin(phi) * math.cos(dLng);
  var deg = math.atan2(y, x) * 180 / math.pi;
  if (deg < 0) deg += 360;
  return deg;
}

/// تطبيع نص عربي للمقارنة: حذف التشكيل والرموز القرآنية وتوحيد الهمزات والتاء المربوطة.
String normalizeArabic(String input) {
  var s = input;
  // حذف التشكيل وعلامات الوقف القرآنية والتطويل
  s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '');
  const replacements = {
    'إ': 'ا', 'أ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ٰ': '', 'ؤ': 'و', 'ئ': 'ي',
    'ى': 'ي', 'ة': 'ه', 'ﷺ': '',
  };
  replacements.forEach((k, v) => s = s.replaceAll(k, v));
  s = s.replaceAll(RegExp(r'[^\u0621-\u064A\s]'), ' ');
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s;
}

List<String> arabicWords(String input) =>
    normalizeArabic(input).split(' ').where((w) => w.isNotEmpty).toList();

/// مقارنة كلمات منطوقة بنص الآية: ترجع كلمات الآية التي لم تُسمع (تقريبيًا).
/// هذه مطابقة كلمات فقط، ليست حكمًا على التجويد.
List<String> missingWords(String ayahText, String spokenText) {
  final ayah = arabicWords(ayahText);
  final spoken = arabicWords(spokenText).toSet();
  return ayah.where((w) => !spoken.contains(w)).toList();
}

/// تقدم الختمة: نسبة الآيات المقروءة من 6236.
double khatmaProgress(int readAyahs, {int total = 6236}) =>
    total == 0 ? 0 : (readAyahs / total).clamp(0, 1).toDouble();

int daysToFinishKhatma(int readAyahs, int dailyGoal, {int total = 6236}) {
  if (dailyGoal <= 0) return 0;
  final remaining = total - readAyahs;
  if (remaining <= 0) return 0;
  return (remaining / dailyGoal).ceil();
}

String formatTime12(DateTime t) {
  var h = t.hour % 12;
  if (h == 0) h = 12;
  final m = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour < 12 ? 'ص' : 'م';
  return '$h:$m $suffix';
}

String formatCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  if (h > 0) return 'بعد $h ساعة و$m دقيقة';
  if (m > 0) return 'بعد $m دقيقة و$s ثانية';
  return 'بعد $s ثانية';
}

class AppState extends ChangeNotifier {
  SharedPreferences? _prefs;

  String cityName = 'القاهرة';
  double lat = 30.0444;
  double lng = 31.2357;
  bool usingGps = false;
  String method = 'egyptian';
  bool hanafiAsr = false;
  bool darkMode = false;
  bool notificationsEnabled = false;

  int lastSurah = 1;
  int lastAyah = 1;
  int highestGlobalAyah = 0; // أعلى آية وصل لها في الختمة (1..6236)
  int dailyGoalAyahs = 20;
  int todayReadAyahs = 0;
  String todayReadDate = '';
  Set<String> memorized = {};
  Set<String> bookmarks = {};

  int tasbeehCount = 0;
  int tasbeehTarget = 33;
  int tasbeehDhikrIndex = 0;

  Map<String, int> adhkarProgress = {}; // "category:index" -> عدد منجز
  String adhkarDate = '';
  Map<String, bool> dailyGoodDeeds = {};
  String dailyGoodDeedsDate = '';
  String worshipLogDate = '';
  Set<String> worshipLog = {}; // تسجيل شخصي اختياري لليوم الحالي
  Map<String, List<String>> worshipHistory = {}; // سجل آخر 30 يومًا

  String reciterId = 'ar.alafasy';
  double quranFontSize = 26;

  static const tasbeehAdhkar = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَٰهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
  ];

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    cityName = p.getString('cityName') ?? cityName;
    lat = p.getDouble('lat') ?? lat;
    lng = p.getDouble('lng') ?? lng;
    usingGps = p.getBool('usingGps') ?? false;
    method = p.getString('method') ?? method;
    hanafiAsr = p.getBool('hanafiAsr') ?? false;
    darkMode = p.getBool('darkMode') ?? false;
    notificationsEnabled = p.getBool('notificationsEnabled') ?? false;
    lastSurah = p.getInt('lastSurah') ?? 1;
    lastAyah = p.getInt('lastAyah') ?? 1;
    highestGlobalAyah = p.getInt('highestGlobalAyah') ?? 0;
    dailyGoalAyahs = p.getInt('dailyGoalAyahs') ?? 20;
    todayReadAyahs = p.getInt('todayReadAyahs') ?? 0;
    todayReadDate = p.getString('todayReadDate') ?? '';
    memorized = (p.getStringList('memorized') ?? []).toSet();
    bookmarks = (p.getStringList('bookmarks') ?? []).toSet();
    tasbeehCount = p.getInt('tasbeehCount') ?? p.getInt('tasbeeh_count') ?? 0;
    tasbeehTarget = p.getInt('tasbeehTarget') ?? 33;
    tasbeehDhikrIndex = p.getInt('tasbeehDhikrIndex') ?? 0;
    adhkarDate = p.getString('adhkarDate') ?? '';
    dailyGoodDeedsDate = p.getString('dailyGoodDeedsDate') ?? '';
    final deedsRaw = p.getString('dailyGoodDeeds');
    if (deedsRaw != null) {
      try {
        dailyGoodDeeds = (jsonDecode(deedsRaw) as Map).map((k, v) => MapEntry(k.toString(), v == true));
      } catch (_) { dailyGoodDeeds = {}; }
    }
    worshipLogDate = p.getString('worshipLogDate') ?? '';
    worshipLog = (p.getStringList('worshipLog') ?? []).toSet();
    final rawHistory = p.getString('worshipHistory');
    if (rawHistory != null) {
      try {
        worshipHistory = (jsonDecode(rawHistory) as Map).map((k, v) =>
            MapEntry(k.toString(), (v as List).map((e) => e.toString()).toList()));
      } catch (_) { worshipHistory = {}; }
    }
    final raw = p.getString('adhkarProgress');
    if (raw != null) {
      try {
        adhkarProgress = (jsonDecode(raw) as Map)
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      } catch (_) {
        adhkarProgress = {};
      }
    }
    reciterId = p.getString('reciterId') ?? reciterId;
    quranFontSize = p.getDouble('quranFontSize') ?? 26;
    _rollDayIfNeeded();
    notifyListeners();
  }

  String get _today => _dateKey(DateTime.now());

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _saveWorshipHistory() async {
    final p = _prefs ??= await SharedPreferences.getInstance();
    await p.setString('worshipHistory', jsonEncode(worshipHistory));
  }

  int worshipCountFor(DateTime day) =>
      (worshipHistory[_dateKey(day)] ?? const <String>[]).length;

  List<int> get weeklyWorshipCounts => List.generate(7, (i) {
    final day = DateTime.now().subtract(Duration(days: 6 - i));
    return _dateKey(day) == worshipLogDate
        ? worshipLog.length : worshipCountFor(day);
  });

  void _rollDayIfNeeded() {
    if (adhkarDate != _today) {
      adhkarDate = _today;
      // أذكار الصباح والمساء وبعد الصلاة والنوم تتجدد يوميًا
      adhkarProgress = {};
      _saveAdhkar();
    }
    if (dailyGoodDeedsDate != _today) {
      dailyGoodDeedsDate = _today;
      dailyGoodDeeds = {};
      _prefs?.setString('dailyGoodDeedsDate', dailyGoodDeedsDate);
      _prefs?.setString('dailyGoodDeeds', jsonEncode(dailyGoodDeeds));
    }
    if (worshipLogDate != _today) {
      if (worshipLogDate.isNotEmpty) {
        worshipHistory[worshipLogDate] = worshipLog.toList();
        final cutoff = DateTime.now().subtract(const Duration(days: 30));
        worshipHistory.removeWhere((key, value) {
          final parts = key.split('-').map(int.tryParse).toList();
          if (parts.length != 3 || parts.any((v) => v == null)) return true;
          return DateTime(parts[0]!, parts[1]!, parts[2]!).isBefore(cutoff);
        });
        _saveWorshipHistory();
      }
      worshipLogDate = _today;
      worshipLog = {};
      _set('worshipLogDate', worshipLogDate);
      _set('worshipLog', <String>[]);
    }
    if (todayReadDate != _today) {
      todayReadDate = _today;
      todayReadAyahs = 0;
      _prefs?.setString('todayReadDate', todayReadDate);
      _prefs?.setInt('todayReadAyahs', 0);
    }
  }

  Future<void> _set(String key, Object value) async {
    final p = _prefs ??= await SharedPreferences.getInstance();
    if (value is String) await p.setString(key, value);
    if (value is int) await p.setInt(key, value);
    if (value is double) await p.setDouble(key, value);
    if (value is bool) await p.setBool(key, value);
    if (value is List<String>) await p.setStringList(key, value);
  }

  void setCity(City c) {
    cityName = c.name;
    lat = c.lat;
    lng = c.lng;
    usingGps = false;
    _set('cityName', cityName);
    _set('lat', lat);
    _set('lng', lng);
    _set('usingGps', false);
    notifyListeners();
  }

  void setGpsLocation(double la, double ln) {
    lat = la;
    lng = ln;
    usingGps = true;
    cityName = 'موقعي الحالي';
    _set('cityName', cityName);
    _set('lat', lat);
    _set('lng', lng);
    _set('usingGps', true);
    notifyListeners();
  }

  void setMethod(String m) {
    method = m;
    _set('method', m);
    notifyListeners();
  }

  void setHanafi(bool v) {
    hanafiAsr = v;
    _set('hanafiAsr', v);
    notifyListeners();
  }

  void setDarkMode(bool v) {
    darkMode = v;
    _set('darkMode', v);
    notifyListeners();
  }

  void setNotifications(bool v) {
    notificationsEnabled = v;
    _set('notificationsEnabled', v);
    notifyListeners();
  }

  void setLastPosition(int surah, int ayah, int globalAyah) {
    lastSurah = surah;
    lastAyah = ayah;
    _set('lastSurah', surah);
    _set('lastAyah', ayah);
    if (globalAyah > highestGlobalAyah) {
      highestGlobalAyah = globalAyah;
      _set('highestGlobalAyah', globalAyah);
    }
    notifyListeners();
  }

  /// تسجيل آية كمقروءة ضمن الورد اليومي والختمة.
  void markAyahRead(int surah, int ayah, int globalAyah) {
    _rollDayIfNeeded();
    todayReadAyahs++;
    _set('todayReadAyahs', todayReadAyahs);
    _set('todayReadDate', todayReadDate);
    setLastPosition(surah, ayah, globalAyah);
  }

  void setDailyGoodDeed(String id, bool done) {
    _rollDayIfNeeded();
    dailyGoodDeeds[id] = done;
    _set('dailyGoodDeeds', jsonEncode(dailyGoodDeeds));
    _set('dailyGoodDeedsDate', dailyGoodDeedsDate);
    notifyListeners();
  }

  void toggleWorshipLog(String key) {
    _rollDayIfNeeded();
    if (worshipLog.contains(key)) {
      worshipLog.remove(key);
    } else {
      worshipLog.add(key);
    }
    _set('worshipLogDate', worshipLogDate);
    _set('worshipLog', worshipLog.toList());
    worshipHistory[worshipLogDate] = worshipLog.toList();
    _saveWorshipHistory();
    notifyListeners();
  }

  void setDailyGoal(int v) {
    dailyGoalAyahs = v.clamp(1, 6236).toInt();
    _set('dailyGoalAyahs', dailyGoalAyahs);
    notifyListeners();
  }

  void resetKhatma() {
    highestGlobalAyah = 0;
    _set('highestGlobalAyah', 0);
    notifyListeners();
  }

  void toggleMemorized(int surah, int ayah) {
    final key = '$surah:$ayah';
    memorized.contains(key) ? memorized.remove(key) : memorized.add(key);
    _set('memorized', memorized.toList());
    notifyListeners();
  }

  void toggleBookmark(int surah, int ayah) {
    final key = '$surah:$ayah';
    bookmarks.contains(key) ? bookmarks.remove(key) : bookmarks.add(key);
    _set('bookmarks', bookmarks.toList());
    notifyListeners();
  }

  void incrementTasbeeh() {
    tasbeehCount++;
    _set('tasbeehCount', tasbeehCount);
    notifyListeners();
  }

  void resetTasbeeh() {
    tasbeehCount = 0;
    _set('tasbeehCount', 0);
    notifyListeners();
  }

  void setTasbeehTarget(int v) {
    tasbeehTarget = v;
    _set('tasbeehTarget', v);
    notifyListeners();
  }

  void setTasbeehDhikr(int i) {
    tasbeehDhikrIndex = i;
    tasbeehCount = 0;
    _set('tasbeehDhikrIndex', i);
    _set('tasbeehCount', 0);
    notifyListeners();
  }

  int adhkarDone(String categoryId, int index) =>
      adhkarProgress['$categoryId:$index'] ?? 0;

  void incrementAdhkar(String categoryId, int index, int max) {
    _rollDayIfNeeded();
    final key = '$categoryId:$index';
    final current = adhkarProgress[key] ?? 0;
    if (current >= max) return;
    adhkarProgress[key] = current + 1;
    _saveAdhkar();
    notifyListeners();
  }

  void resetAdhkarCategory(String categoryId) {
    adhkarProgress.removeWhere((k, _) => k.startsWith('$categoryId:'));
    _saveAdhkar();
    notifyListeners();
  }

  void _saveAdhkar() {
    _set('adhkarProgress', jsonEncode(adhkarProgress));
    _set('adhkarDate', adhkarDate);
  }

  void setReciter(String id) {
    reciterId = id;
    _set('reciterId', id);
    notifyListeners();
  }

  void setQuranFontSize(double v) {
    quranFontSize = v.clamp(18, 40).toDouble();
    _set('quranFontSize', quranFontSize);
    notifyListeners();
  }

  Map<String, dynamic> exportBackup() => {
        'app': 'zad_al_muslim',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'cityName': cityName,
        'lat': lat,
        'lng': lng,
        'usingGps': usingGps,
        'method': method,
        'hanafiAsr': hanafiAsr,
        'darkMode': darkMode,
        'notificationsEnabled': notificationsEnabled,
        'lastSurah': lastSurah,
        'lastAyah': lastAyah,
        'highestGlobalAyah': highestGlobalAyah,
        'dailyGoalAyahs': dailyGoalAyahs,
        'todayReadAyahs': todayReadAyahs,
        'todayReadDate': todayReadDate,
        'memorized': memorized.toList(),
        'bookmarks': bookmarks.toList(),
        'tasbeehCount': tasbeehCount,
        'tasbeehTarget': tasbeehTarget,
        'tasbeehDhikrIndex': tasbeehDhikrIndex,
        'adhkarProgress': adhkarProgress,
        'adhkarDate': adhkarDate,
        'reciterId': reciterId,
        'quranFontSize': quranFontSize,
      };

  bool importBackup(String jsonText) {
    try {
      final d = jsonDecode(jsonText);
      if (d is! Map || d['app'] != 'zad_al_muslim') return false;
      cityName = d['cityName'] as String? ?? cityName;
      lat = (d['lat'] as num?)?.toDouble() ?? lat;
      lng = (d['lng'] as num?)?.toDouble() ?? lng;
      usingGps = d['usingGps'] as bool? ?? usingGps;
      method = d['method'] as String? ?? method;
      hanafiAsr = d['hanafiAsr'] as bool? ?? hanafiAsr;
      darkMode = d['darkMode'] as bool? ?? darkMode;
      notificationsEnabled =
          d['notificationsEnabled'] as bool? ?? notificationsEnabled;
      lastSurah = d['lastSurah'] as int? ?? lastSurah;
      lastAyah = d['lastAyah'] as int? ?? lastAyah;
      highestGlobalAyah = d['highestGlobalAyah'] as int? ?? highestGlobalAyah;
      dailyGoalAyahs = d['dailyGoalAyahs'] as int? ?? dailyGoalAyahs;
      todayReadAyahs = d['todayReadAyahs'] as int? ?? todayReadAyahs;
      todayReadDate = d['todayReadDate'] as String? ?? todayReadDate;
      memorized =
          ((d['memorized'] as List?) ?? []).map((e) => e.toString()).toSet();
      bookmarks =
          ((d['bookmarks'] as List?) ?? []).map((e) => e.toString()).toSet();
      tasbeehCount = d['tasbeehCount'] as int? ?? tasbeehCount;
      tasbeehTarget = d['tasbeehTarget'] as int? ?? tasbeehTarget;
      tasbeehDhikrIndex = d['tasbeehDhikrIndex'] as int? ?? tasbeehDhikrIndex;
      adhkarProgress = ((d['adhkarProgress'] as Map?) ?? {})
          .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      adhkarDate = d['adhkarDate'] as String? ?? adhkarDate;
      reciterId = d['reciterId'] as String? ?? reciterId;
      quranFontSize = (d['quranFontSize'] as num?)?.toDouble() ?? quranFontSize;
      // حفظ الكل
      _set('cityName', cityName);
      _set('lat', lat);
      _set('lng', lng);
      _set('usingGps', usingGps);
      _set('method', method);
      _set('hanafiAsr', hanafiAsr);
      _set('darkMode', darkMode);
      _set('notificationsEnabled', notificationsEnabled);
      _set('lastSurah', lastSurah);
      _set('lastAyah', lastAyah);
      _set('highestGlobalAyah', highestGlobalAyah);
      _set('dailyGoalAyahs', dailyGoalAyahs);
      _set('todayReadAyahs', todayReadAyahs);
      _set('todayReadDate', todayReadDate);
      _set('memorized', memorized.toList());
      _set('bookmarks', bookmarks.toList());
      _set('tasbeehCount', tasbeehCount);
      _set('tasbeehTarget', tasbeehTarget);
      _set('tasbeehDhikrIndex', tasbeehDhikrIndex);
      _saveAdhkar();
      _set('reciterId', reciterId);
      _set('quranFontSize', quranFontSize);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
