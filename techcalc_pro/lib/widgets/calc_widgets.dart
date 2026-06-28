import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Format a double for clean display — scientific notation for very large/small values.
String fmtNum(double v) {
  if (v.isNaN || v.isInfinite) return '—';
  if (v == 0) return '0';
  final abs = v.abs();
  if (abs >= 1e6 || abs < 1e-3) return v.toStringAsExponential(4);
  final s = v.toStringAsFixed(6);
  return s.contains('.')
      ? s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')
      : s;
}

// ─── Header Card ─────────────────────────────────────────────────────────────

class CalcHeader extends StatelessWidget {
  final String title;
  final String formula;
  final String? note;

  const CalcHeader({
    super.key,
    required this.title,
    required this.formula,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withOpacity(0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: cs.onSurface,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    note!,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              formula,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: cs.onPrimaryContainer,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Input / Output Field ────────────────────────────────────────────────────

class CalcField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final bool isOutput;

  const CalcField({
    super.key,
    required this.controller,
    required this.label,
    required this.unit,
    this.isOutput = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      readOnly: isOutput,
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true, signed: true),
      inputFormatters: isOutput
          ? []
          : [FilteringTextInputFormatter.allow(RegExp(r'[\d.\-eE+]'))],
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit.isEmpty ? null : unit,
        hintText: isOutput ? 'calculated' : null,
        filled: true,
        fillColor: isOutput
            ? cs.secondaryContainer.withOpacity(0.45)
            : cs.surfaceContainerHighest.withOpacity(0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isOutput
                ? cs.secondary.withOpacity(0.6)
                : cs.outline.withOpacity(0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        floatingLabelStyle:
            isOutput ? TextStyle(color: cs.secondary) : null,
      ),
      style: isOutput
          ? TextStyle(
              color: cs.secondary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            )
          : null,
    );
  }
}

// ─── Result Card ─────────────────────────────────────────────────────────────

class ResultCard extends StatelessWidget {
  final String text;
  final bool isError;

  const ResultCard({super.key, required this.text, this.isError = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = isError ? cs.errorContainer : cs.primaryContainer;
    final fg = isError ? cs.onErrorContainer : cs.onPrimaryContainer;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            color: fg,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Multi-line Results Panel (for pH) ───────────────────────────────────────

class MultiResultCard extends StatelessWidget {
  final List<String> lines;

  const MultiResultCard({super.key, required this.lines});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines
            .map(
              (l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  l,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─── Shared Label ────────────────────────────────────────────────────────────

const Widget kSolveLabel = Padding(
  padding: EdgeInsets.only(bottom: 8),
  child: Text(
    'Solve for:',
    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
  ),
);

// ─── Calculate + Reset Buttons ───────────────────────────────────────────────

class CalcButtons extends StatelessWidget {
  final VoidCallback onCalculate;
  final VoidCallback onReset;

  const CalcButtons({
    super.key,
    required this.onCalculate,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onCalculate,
            child: const Text('Calculate'),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: onReset,
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
