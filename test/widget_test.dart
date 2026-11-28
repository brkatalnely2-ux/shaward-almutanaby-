import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:diwan_mutanabbi/main.dart';
import 'package:diwan_mutanabbi/utils/arabic_text_utils.dart';

void main() {
  test('ArabicTextUtils strips tashkeel and normalizes search queries', () {
    expect(
      ArabicTextUtils.normalizeForSearch('الخَيلُ وَاللَيلُ وَالبَيداءُ'),
      'الخيل والليل والبيداء',
    );
    expect(
      ArabicTextUtils.normalizeForSearch('أَنا الَّذي نَظَرَ الأَعمى'),
      'انا الذي نظر الاعمي',
    );
  });

  testWidgets('App loads Diwan, navigates Qafiyah, searches, and shows 4 commentaries',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DiwanMutanabbiApp());
    await tester.pumpAndSettle();

    // 1. Diwan tab loads poems
    expect(find.text('شوارد المتنبي'), findsOneWidget);
    expect(find.text('واحَرَّ قَلباهُ مِمَّن قَلبُهُ شَبِمُ'), findsOneWidget);

    // 2. Open first poem and tap a verse -> commentary option -> 4 books
    await tester.tap(find.text('واحَرَّ قَلباهُ مِمَّن قَلبُهُ شَبِمُ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('واحَرَّ قَلباهُ مِمَّن قَلبُهُ شَبِمُ').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('شرح البيت'), findsOneWidget);
    await tester.tap(find.textContaining('شرح البيت'));
    await tester.pumpAndSettle();

    // Verify commentary books strip is rendered (scroll horizontal strip for later items)
    expect(find.text('شرح البرقوقي'), findsOneWidget);
    expect(find.text('الفسر — ابن جني'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('معجز أحمد — المعري'));
    await tester.pumpAndSettle();
    expect(find.text('مُعجِز أحمد'), findsOneWidget);

    // Go back to home (localized Arabic BackButton)
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // 3. Switch to Qafiyah tab
    await tester.tap(find.text('القوافي'));
    await tester.pumpAndSettle();
    expect(find.text('التصنيف حسب القافية'), findsOneWidget);

    // 4. Switch to Search tab and search without tashkeel
    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'الخيل');
    await tester.pumpAndSettle();

    expect(find.textContaining('عدد النتائج:'), findsOneWidget);
  });
}
