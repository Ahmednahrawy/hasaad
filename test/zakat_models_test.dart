import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/models/zakat_models.dart';
import 'package:hasaad/widgets/hasad_widgets.dart';

void main() {
  group('calculateZakat', () {
    test('applies the machine irrigation rate at the threshold', () {
      final result = calculateZakat(
        amount: 653,
        unit: WeightUnit.kilogram,
        irrigation: IrrigationMethod.machine,
      );

      expect(result.meetsThreshold, isTrue);
      expect(result.dueKg, closeTo(32.65, 0.0001));
    });

    test('converts five wasqs to the configured approximate threshold', () {
      final result = calculateZakat(
        amount: 5,
        unit: WeightUnit.wasq,
        irrigation: IrrigationMethod.rainFed,
      );

      expect(result.totalKg, closeTo(653, 0.0001));
      expect(result.meetsThreshold, isTrue);
      expect(result.dueKg, closeTo(65.3, 0.0001));
    });

    test('does not calculate zakat below the configured threshold', () {
      final result = calculateZakat(
        amount: 652.9,
        unit: WeightUnit.kilogram,
        irrigation: IrrigationMethod.mixed,
      );

      expect(result.meetsThreshold, isFalse);
      expect(result.dueKg, 0);
    });

    test('rejects negative and non-finite quantities', () {
      expect(
        () => calculateZakat(
          amount: -1,
          unit: WeightUnit.kilogram,
          irrigation: IrrigationMethod.rainFed,
        ),
        throwsArgumentError,
      );
      expect(
        () => calculateZakat(
          amount: double.infinity,
          unit: WeightUnit.kilogram,
          irrigation: IrrigationMethod.rainFed,
        ),
        throwsArgumentError,
      );
    });
  });

  test('parses Arabic and Persian numerals in user-entered values', () {
    expect(parseLocalizedNumber('١٬٢٣٤٫٥'), 1234.5);
    expect(parseLocalizedNumber('۱۲۳٫۵'), 123.5);
  });
}
