import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/hasad_app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculator saves a harvest record and opens its history', (
    tester,
  ) async {
    await tester.pumpWidget(const HasadApp());
    await tester.pumpAndSettle();

    expect(find.text('حاسبة زكاة المحصول'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '1000');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('حفظ الحساب في سجلي'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('حفظ الحساب في سجلي'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('محاصيلي'));
    await tester.pumpAndSettle();

    expect(find.text('قمح'), findsOneWidget);
    expect(find.text('50 كجم'), findsOneWidget);

    await tester.tap(find.text('عرض الإيصال المعلوماتي'));
    await tester.pumpAndSettle();
    expect(find.text('إيصال حساب الزكاة'), findsOneWidget);
    expect(find.textContaining('غير رسمي'), findsOneWidget);
  });
}
