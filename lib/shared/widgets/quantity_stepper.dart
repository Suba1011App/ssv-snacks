import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.cartons,
    required this.packets,
    required this.packetsPerCarton,
    required this.onChanged,
    this.maxQty,
    this.enabled = true,
  });

  final int cartons;
  final int packets;
  final int packetsPerCarton;
  final void Function(int cartons, int packets) onChanged;
  final int? maxQty;
  final bool enabled;

  int get totalQty => cartons * packetsPerCarton + packets;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.totalQty}');
  }

  @override
  void didUpdateWidget(QuantityStepper old) {
    super.didUpdateWidget(old);
    final newTotal = '${widget.totalQty}';
    if (_ctrl.text != newTotal && !_hasFocus) {
      _ctrl.text = newTotal;
    }
  }

  bool _hasFocus = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit(String val) {
    final qty = int.tryParse(val) ?? 0;
    if (qty < 0) return;
    if (widget.maxQty != null && qty > widget.maxQty!) return;
    widget.onChanged(0, qty);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Qty', style: theme.textTheme.bodySmall),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          height: 40,
          child: Focus(
            onFocusChange: (focused) {
              _hasFocus = focused;
              if (!focused) _submit(_ctrl.text);
            },
            child: TextField(
              controller: _ctrl,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(5),
              ],
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                isDense: true,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
                ),
                hintText: '0',
              ),
              onSubmitted: _submit,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text('pkt', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
