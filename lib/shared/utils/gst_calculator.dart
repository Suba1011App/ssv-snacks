import 'package:intl/intl.dart';

class GstLineResult {
  const GstLineResult({
    required this.taxable,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.lineTotal,
  });

  final double taxable;
  final double cgst;
  final double sgst;
  final double igst;
  final double lineTotal;

  Map<String, dynamic> toJson() => {
        'taxable': taxable,
        'cgst': cgst,
        'sgst': sgst,
        'igst': igst,
        'lineTotal': lineTotal,
      };
}

class OrderTotalsResult {
  const OrderTotalsResult({
    required this.taxable,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.roundOff,
    required this.grandTotal,
  });

  final double taxable;
  final double cgst;
  final double sgst;
  final double igst;
  final double roundOff;
  final int grandTotal;

  Map<String, dynamic> toJson() => {
        'taxable': taxable,
        'cgst': cgst,
        'sgst': sgst,
        'igst': igst,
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
    required double gstRate,
  }) {
    final taxable = _roundToPaisa(qty * unitPrice);
    final halfRate = gstRate / 2;
    final cgst = _roundToPaisa(taxable * halfRate / 100);
    final sgst = _roundToPaisa(taxable * halfRate / 100);
    const igst = 0.0;
    final lineTotal = _roundToPaisa(taxable + cgst + sgst + igst);

    return GstLineResult(
      taxable: taxable,
      cgst: cgst,
      sgst: sgst,
      igst: igst,
      lineTotal: lineTotal,
    );
  }

  static OrderTotalsResult calculateOrderTotals(
    List<GstLineResult> lines,
  ) {
    var taxable = 0.0;
    var cgst = 0.0;
    var sgst = 0.0;
    var igst = 0.0;

    for (final line in lines) {
      taxable += line.taxable;
      cgst += line.cgst;
      sgst += line.sgst;
      igst += line.igst;
    }

    taxable = _roundToPaisa(taxable);
    cgst = _roundToPaisa(cgst);
    sgst = _roundToPaisa(sgst);
    igst = _roundToPaisa(igst);

    final rawTotal = taxable + cgst + sgst + igst;
    final grandTotal = rawTotal.round();
    final roundOff = _roundToPaisa(grandTotal - rawTotal);

    return OrderTotalsResult(
      taxable: taxable,
      cgst: cgst,
      sgst: sgst,
      igst: igst,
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
    if (cartons > 0) parts.add('$cartons ctn');
    if (packets > 0) parts.add('$packets pkt');
    if (parts.isEmpty) return '0 pkt';
    return '${parts.join(' + ')} ($total)';
  }
}
