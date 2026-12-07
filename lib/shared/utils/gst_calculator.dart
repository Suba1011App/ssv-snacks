import 'package:intl/intl.dart';

class GstLineResult {
  const GstLineResult({
    required this.subtotal,
    required this.lineTotal,
  });

  final double subtotal;
  final double lineTotal;

  // Compatibility aliases — all tax fields return 0
  double get taxable => subtotal;
  double get cgst => 0;
  double get sgst => 0;
  double get igst => 0;

  Map<String, dynamic> toJson() => {
        'taxable': subtotal,
        'cgst': 0,
        'sgst': 0,
        'igst': 0,
        'lineTotal': lineTotal,
      };
}

class OrderTotalsResult {
  const OrderTotalsResult({
    required this.subtotal,
    required this.roundOff,
    required this.grandTotal,
  });

  final double subtotal;
  final double roundOff;
  final int grandTotal;

  // Compatibility aliases
  double get taxable => subtotal;
  double get cgst => 0;
  double get sgst => 0;
  double get igst => 0;

  Map<String, dynamic> toJson() => {
        'taxable': subtotal,
        'cgst': 0,
        'sgst': 0,
        'igst': 0,
        'roundOff': roundOff,
        'grandTotal': grandTotal,
      };
}

abstract final class GstCalculator {
  static double _roundToPaisa(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  static GstLineResult calculateLineItem({
    required int qty,
    required double unitPrice,
    double? gstRate, // accepted but ignored
  }) {
    final subtotal = _roundToPaisa(qty * unitPrice);
    return GstLineResult(subtotal: subtotal, lineTotal: subtotal);
  }

  static OrderTotalsResult calculateOrderTotals(
    List<GstLineResult> lines,
  ) {
    var subtotal = 0.0;
    for (final line in lines) {
      subtotal += line.subtotal;
    }
    subtotal = _roundToPaisa(subtotal);

    final grandTotal = subtotal.round();
    final roundOff = _roundToPaisa(grandTotal - subtotal);

    return OrderTotalsResult(
      subtotal: subtotal,
      roundOff: roundOff,
      grandTotal: grandTotal,
    );
  }

  static int totalPackets({
    required int cartons,
    required int packets,
    required int packetsPerCarton,
  }) {
    return cartons * packetsPerCarton + packets;
  }

  static ({int cartons, int packets}) splitQuantity({
    required int totalQty,
    required int packetsPerCarton,
  }) {
    return (
      cartons: totalQty ~/ packetsPerCarton,
      packets: totalQty % packetsPerCarton,
    );
  }

  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final _currencyFormatWhole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatCurrency(double amount) => _currencyFormat.format(amount);

  static String formatCurrencyWhole(int amount) =>
      _currencyFormatWhole.format(amount);

  static String formatQuantity(int cartons, int packets, int packetsPerCarton) {
    final total = totalPackets(
      cartons: cartons,
      packets: packets,
      packetsPerCarton: packetsPerCarton,
    );
    final parts = <String>[];
    if (cartons > 0) parts.add('$cartons box');
    if (packets > 0) parts.add('$packets pkt');
    if (parts.isEmpty) return '0 pkt';
    return '${parts.join(' + ')} ($total)';
  }
}
