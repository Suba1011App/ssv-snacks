import 'package:flutter_test/flutter_test.dart';
import 'package:snacks_wholesale/shared/utils/gst_calculator.dart';

void main() {
  group('GstCalculator', () {
    test('calculates line item correctly', () {
      final result = GstCalculator.calculateLineItem(
        qty: 60,
        unitPrice: 38.0,
        gstRate: 5.0,
      );
      expect(result.taxable, 2280.0);
      expect(result.cgst, 57.0);
      expect(result.sgst, 57.0);
      expect(result.igst, 0.0);
      expect(result.lineTotal, 2394.0);
    });

    test('calculates order totals with rounding', () {
      final lines = [
        GstCalculator.calculateLineItem(
          qty: 60,
          unitPrice: 38.0,
          gstRate: 5.0,
        ),
        GstCalculator.calculateLineItem(
          qty: 30,
          unitPrice: 78.0,
          gstRate: 5.0,
        ),
      ];
      final totals = GstCalculator.calculateOrderTotals(lines);
      expect(totals.taxable, 4620.0);
      expect(totals.cgst, 115.5);
      expect(totals.sgst, 115.5);
      expect(totals.grandTotal, 4851);
    });

    test('formats quantity correctly', () {
      expect(GstCalculator.formatQuantity(2, 10, 30), '2 ctn + 10 pkt (70)');
      expect(GstCalculator.formatQuantity(0, 5, 30), '5 pkt (5)');
      expect(GstCalculator.formatQuantity(1, 0, 30), '1 ctn (30)');
    });
  });
}
