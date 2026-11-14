import 'package:flutter/material.dart';

class QuantityStepper extends StatelessWidget {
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

  int get _totalQty => cartons * packetsPerCarton + packets;

  void _setTotal(int total) {
    if (total < 0) return;
    if (maxQty != null && total > maxQty!) return;
    final c = total ~/ packetsPerCarton;
    final p = total % packetsPerCarton;
    onChanged(c, p);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Row(
          label: 'Cartons',
          value: cartons,
          onDecrement: enabled && cartons > 0
              ? () => _setTotal(_totalQty - packetsPerCarton)
              : null,
          onIncrement: enabled
              ? () => _setTotal(_totalQty + packetsPerCarton)
              : null,
        ),
        const SizedBox(height: 4),
        _Row(
          label: 'Packets',
          value: packets,
          onDecrement:
              enabled && _totalQty > 0 ? () => _setTotal(_totalQty - 1) : null,
          onIncrement: enabled ? () => _setTotal(_totalQty + 1) : null,
        ),
        const SizedBox(height: 4),
        Text(
          'Total: $_totalQty pkt',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final String label;
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 60,
          child: Text(label, style: theme.textTheme.bodySmall),
        ),
        _StepButton(
          icon: Icons.remove,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
        ),
        _StepButton(
          icon: Icons.add,
          onPressed: onIncrement,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton.outlined(
        iconSize: 18,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        onPressed: onPressed,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          side: BorderSide(
            color: onPressed != null
                ? theme.colorScheme.outline
                : theme.colorScheme.outlineVariant,
          ),
        ),
      ),
    );
  }
}
