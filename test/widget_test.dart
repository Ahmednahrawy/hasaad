import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/hasad_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculator adds another harvest and summarizes crop totals', (
    tester,
  ) async {
    await tester.pumpWidget(const HasadApp());
    await tester.pumpAndSettle();

    expect(find.text('حاسبة زكاة المحصول'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '400');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('إضافة سجل آخر'), findsOneWidget);
    await tester.tap(find.text('إضافة سجل آخر'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة سجل جديد'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );

    await tester.enterText(find.byType(TextField).first, '300');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('إضافة سجل آخر'), findsOneWidget);
    await tester.tap(find.text('إضافة سجل آخر'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '600');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('سقي طبيعي بلا كلفة'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('سقي طبيعي بلا كلفة'));
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('محاصيلي'));
    await tester.pumpAndSettle();

    expect(find.text('إجمالي المحاصيل حسب النوع وطريقة السقي'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('700 كجم'), findsOneWidget);
    expect(find.text('600 كجم'), findsOneWidget);
    expect(find.text('35 كجم'), findsOneWidget);
    expect(find.text('0 كجم'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('عرض الإيصال المعلوماتي'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عرض الإيصال المعلوماتي').first);
    await tester.pumpAndSettle();
    expect(find.text('إيصال حساب الزكاة'), findsOneWidget);
    expect(find.textContaining('غير رسمي'), findsOneWidget);
  });
}
