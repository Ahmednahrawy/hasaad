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

    await tester.enterText(find.byType(TextField).first, '1000');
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

    await tester.enterText(find.byType(TextField).first, '2000');
    await tester.pumpAndSettle();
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

    expect(find.text('إجمالي المحاصيل حسب النوع'), findsOneWidget);
    expect(find.text('عدد السجلات: 2'), findsOneWidget);
    expect(find.text('3000 كجم'), findsOneWidget);
    expect(find.text('150 كجم'), findsOneWidget);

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
