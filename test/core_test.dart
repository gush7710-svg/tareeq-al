import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zad_al_muslim/core.dart';
import 'package:zad_al_muslim/main.dart';
import 'package:zad_al_muslim/prayer.dart';

void main() {
  group('اتجاه القبلة', () {
    test('القاهرة تقريبًا 136 درجة', () {
      expect(qiblaBearing(30.0444, 31.2357), closeTo(136.1, 1.5));
    });
    test('الإسكندرية تقريبًا 136 درجة', () {
      expect(qiblaBearing(31.2001, 29.9187), closeTo(135.9, 1.5));
    });
    test('من شمال الكعبة الاتجاه جنوبًا تقريبًا', () {
      expect(qiblaBearing(30.0, 39.826206), closeTo(180, 1));
    });
  });

  group('تطبيع النص العربي', () {
    test('يحذف التشكيل ويوحد الهمزات', () {
      expect(normalizeArabic('ٱلْحَمْدُ لِلَّهِ'), 'الحمد لله');
      expect(normalizeArabic('إياك نعبد وإياك نستعين'), 'اياك نعبد واياك نستعين');
    });
    test('الكلمات المفقودة في التسميع', () {
      final missing = missingWords('قُلْ هُوَ ٱللَّهُ أَحَدٌ', 'قل هو الله');
      expect(missing, ['احد']);
    });
  });

  group('الختمة', () {
    test('نسبة التقدم', () {
      expect(khatmaProgress(0), 0);
      expect(khatmaProgress(6236), 1);
      expect(khatmaProgress(3118), closeTo(0.5, 0.001));
    });
    test('أيام إنهاء الختمة', () {
      expect(daysToFinishKhatma(0, 100), 63);
      expect(daysToFinishKhatma(6236, 100), 0);
      expect(daysToFinishKhatma(0, 0), 0);
    });
  });

  group('مواقيت الصلاة', () {
    test('القاهرة بالطريقة المصرية: ترتيب صحيح وفجر قبل الشروق', () {
      final state = AppState();
      final day = computePrayerDay(state, DateTime(2026, 12, 9));
      final names = day.times.map((e) => e.$1).toList();
      expect(names, ['الفجر', 'الشروق', 'الظهر', 'العصر', 'المغرب', 'العشاء']);
      for (var i = 1; i < day.instants.length; i++) {
        expect(day.instants[i].$2.isAfter(day.instants[i - 1].$2), isTrue,
            reason: '${day.instants[i].$1} يجب أن يكون بعد السابق');
      }
      // الفجر في القاهرة شتاءً حول الخامسة صباحًا بتوقيت القاهرة
      expect(day.times.first.$2.hour, inInclusiveRange(4, 6));
      // المغرب حول الخامسة مساءً
      expect(day.times[4].$2.hour, inInclusiveRange(16, 18));
    });
    test('تغيير الطريقة يغير وقت الفجر', () {
      final egyptian = AppState();
      final mwl = AppState()..method = 'muslimWorldLeague';
      final a = computePrayerDay(egyptian, DateTime(2026, 6, 1));
      final b = computePrayerDay(mwl, DateTime(2026, 6, 1));
      expect(a.instants.first.$2 == b.instants.first.$2, isFalse);
    });
  });

  group('الأذكار', () {
    test('كل ذكر له مصدر وعدد موجب', () {
      for (final cat in adhkarCategories) {
        expect(cat.items, isNotEmpty);
        for (final d in cat.items) {
          expect(d.text.trim(), isNotEmpty);
          expect(d.source.trim(), isNotEmpty);
          expect(d.count, greaterThan(0));
        }
      }
    });
  });

  testWidgets('الواجهة الرئيسية تظهر بالعربية على مقاسات مختلفة',
      (tester) async {
    for (final size in [const Size(360, 640), const Size(412, 915), const Size(800, 1280)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ZadAlMuslimApp(state: AppState()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('طريق الهدى'), findsWidgets);
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('القرآن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
