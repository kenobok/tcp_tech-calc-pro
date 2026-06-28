import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../widgets/calc_widgets.dart';

class ElectricalCalculatorScreen extends StatelessWidget {
  const ElectricalCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Electrical Calculator'),
          bottom: TabBar(
            unselectedLabelColor: Colors.grey.shade400,
            labelColor: Colors.grey.shade200,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: "Ohm's Law"),
              Tab(text: 'Power'),
              Tab(text: 'Series R'),
              Tab(text: 'Parallel R'),
              Tab(text: 'Color Code'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _OhmsTab(),
            _PowerTab(),
            _SeriesTab(),
            _ParallelTab(),
            _ColorCodeTab(),
          ],
        ),
      ),
    );
  }
}

// ─── OHM'S LAW  V = I × R ────────────────────────────────────────────────────

class _OhmsTab extends StatefulWidget {
  const _OhmsTab();
  @override
  State<_OhmsTab> createState() => _OhmsTabState();
}

class _OhmsTabState extends State<_OhmsTab> {
  String _solve = 'V';
  final _vCtrl = TextEditingController();
  final _iCtrl = TextEditingController();
  final _rCtrl = TextEditingController();
  String? _result;
  bool _err = false;

  Map<String, TextEditingController> get _ctrls =>
      {'V': _vCtrl, 'I': _iCtrl, 'R': _rCtrl};

  @override
  void dispose() {
    _vCtrl.dispose();
    _iCtrl.dispose();
    _rCtrl.dispose();
    super.dispose();
  }

  void _changeSolve(String s) {
    _ctrls[_solve]!.clear();
    setState(() {
      _solve = s;
      _result = null;
      _err = false;
    });
  }

  void _reset() {
    for (final c in _ctrls.values) c.clear();
    setState(() { _result = null; _err = false; });
  }

  void _calc() {
    try {
      final double result;
      final String label, unit;

      if (_solve == 'V') {
        final i = double.parse(_iCtrl.text.trim());
        final r = double.parse(_rCtrl.text.trim());
        if (i < 0 || r < 0) throw ArgumentError();
        result = i * r;
        _vCtrl.text = fmtNum(result);
        label = 'Voltage'; unit = 'V';
      } else if (_solve == 'I') {
        final v = double.parse(_vCtrl.text.trim());
        final r = double.parse(_rCtrl.text.trim());
        if (r <= 0) throw ArgumentError();
        result = v / r;
        _iCtrl.text = fmtNum(result);
        label = 'Current'; unit = 'A';
      } else {
        final v = double.parse(_vCtrl.text.trim());
        final i = double.parse(_iCtrl.text.trim());
        if (i <= 0) throw ArgumentError();
        result = v / i;
        _rCtrl.text = fmtNum(result);
        label = 'Resistance'; unit = 'Ω';
      }

      setState(() { _result = '$label = ${fmtNum(result)} $unit'; _err = false; });
    } catch (_) {
      setState(() { _result = 'Please enter valid positive numbers.'; _err = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CalcHeader(
            title: "Ohm's Law",
            formula: 'V = I × R',
            note: 'V = voltage (V)  ·  I = current (A)  ·  R = resistance (Ω)',
          ),
          const SizedBox(height: 20),
          kSolveLabel,
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'V', label: Text('Voltage (V)')),
              ButtonSegment(value: 'I', label: Text('Current (A)')),
              ButtonSegment(value: 'R', label: Text('Resistance (Ω)')),
            ],
            selected: {_solve},
            onSelectionChanged: (s) => _changeSolve(s.first),
          ),
          const SizedBox(height: 20),
          CalcField(controller: _vCtrl, label: 'Voltage (V)', unit: 'V', isOutput: _solve == 'V'),
          const SizedBox(height: 12),
          CalcField(controller: _iCtrl, label: 'Current (I)', unit: 'A', isOutput: _solve == 'I'),
          const SizedBox(height: 12),
          CalcField(controller: _rCtrl, label: 'Resistance (R)', unit: 'Ω', isOutput: _solve == 'R'),
          const SizedBox(height: 24),
          CalcButtons(onCalculate: _calc, onReset: _reset),
          if (_result != null) ...[
            const SizedBox(height: 16),
            ResultCard(text: _result!, isError: _err),
          ],
        ],
      ),
    );
  }
}

// ─── POWER ────────────────────────────────────────────────────────────────────

class _PowerTab extends StatefulWidget {
  const _PowerTab();
  @override
  State<_PowerTab> createState() => _PowerTabState();
}

class _PowerTabState extends State<_PowerTab> {
  String _formula = 'VI'; // 'VI' | 'I2R' | 'V2R'
  String _solve = 'P';
  final _pCtrl = TextEditingController();
  final _vCtrl = TextEditingController();
  final _iCtrl = TextEditingController();
  final _rCtrl = TextEditingController();
  String? _result;
  bool _err = false;

  static const _validSolves = {
    'VI':  ['P', 'V', 'I'],
    'I2R': ['P', 'I', 'R'],
    'V2R': ['P', 'V', 'R'],
  };

  static const _formulaLabel = {
    'VI':  'P = V × I',
    'I2R': 'P = I² × R',
    'V2R': 'P = V² / R',
  };

  @override
  void dispose() {
    _pCtrl.dispose(); _vCtrl.dispose(); _iCtrl.dispose(); _rCtrl.dispose();
    super.dispose();
  }

  void _changeFormula(String f) {
    final valid = _validSolves[f]!;
    final newSolve = valid.contains(_solve) ? _solve : 'P';
    _pCtrl.clear(); _vCtrl.clear(); _iCtrl.clear(); _rCtrl.clear();
    setState(() { _formula = f; _solve = newSolve; _result = null; _err = false; });
  }

  void _changeSolve(String s) {
    // clear old output
    _ctrlFor(_solve).clear();
    setState(() { _solve = s; _result = null; _err = false; });
  }

  TextEditingController _ctrlFor(String key) {
    switch (key) {
      case 'P': return _pCtrl;
      case 'V': return _vCtrl;
      case 'I': return _iCtrl;
      default:  return _rCtrl;
    }
  }

  void _reset() {
    _pCtrl.clear(); _vCtrl.clear(); _iCtrl.clear(); _rCtrl.clear();
    setState(() { _result = null; _err = false; });
  }

  void _calc() {
    try {
      final double result;
      final String label, unit;

      double p() => double.parse(_pCtrl.text.trim());
      double v() => double.parse(_vCtrl.text.trim());
      double i() => double.parse(_iCtrl.text.trim());
      double r() => double.parse(_rCtrl.text.trim());

      if (_formula == 'VI') {
        if (_solve == 'P') {
          result = v() * i(); _pCtrl.text = fmtNum(result); label = 'Power'; unit = 'W';
        } else if (_solve == 'V') {
          if (i() <= 0) throw ArgumentError();
          result = p() / i(); _vCtrl.text = fmtNum(result); label = 'Voltage'; unit = 'V';
        } else {
          if (v() <= 0) throw ArgumentError();
          result = p() / v(); _iCtrl.text = fmtNum(result); label = 'Current'; unit = 'A';
        }
      } else if (_formula == 'I2R') {
        if (_solve == 'P') {
          result = i() * i() * r(); _pCtrl.text = fmtNum(result); label = 'Power'; unit = 'W';
        } else if (_solve == 'I') {
          if (p() < 0 || r() <= 0) throw ArgumentError();
          result = math.sqrt(p() / r()); _iCtrl.text = fmtNum(result); label = 'Current'; unit = 'A';
        } else {
          final iv = i(); if (iv == 0) throw ArgumentError();
          result = p() / (iv * iv); _rCtrl.text = fmtNum(result); label = 'Resistance'; unit = 'Ω';
        }
      } else {
        if (_solve == 'P') {
          if (r() <= 0) throw ArgumentError();
          result = v() * v() / r(); _pCtrl.text = fmtNum(result); label = 'Power'; unit = 'W';
        } else if (_solve == 'V') {
          if (p() < 0 || r() <= 0) throw ArgumentError();
          result = math.sqrt(p() * r()); _vCtrl.text = fmtNum(result); label = 'Voltage'; unit = 'V';
        } else {
          if (p() <= 0) throw ArgumentError();
          result = v() * v() / p(); _rCtrl.text = fmtNum(result); label = 'Resistance'; unit = 'Ω';
        }
      }

      if (result < 0 || result.isNaN || result.isInfinite) throw ArgumentError();
      setState(() { _result = '$label = ${fmtNum(result)} $unit'; _err = false; });
    } catch (_) {
      setState(() { _result = 'Please enter valid positive numbers.'; _err = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final showV = _formula == 'VI' || _formula == 'V2R';
    final showI = _formula == 'VI' || _formula == 'I2R';
    final showR = _formula == 'I2R' || _formula == 'V2R';
    final solveOpts = _validSolves[_formula]!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalcHeader(
            title: 'Power Calculator',
            formula: _formulaLabel[_formula]!,
            note: 'P = power (W)  ·  V = voltage (V)  ·  I = current (A)  ·  R = resistance (Ω)',
          ),
          const SizedBox(height: 20),
          const Text('Formula:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'VI',  label: Text('P = VI')),
              ButtonSegment(value: 'I2R', label: Text('P = I²R')),
              ButtonSegment(value: 'V2R', label: Text('P = V²/R')),
            ],
            selected: {_formula},
            onSelectionChanged: (s) => _changeFormula(s.first),
          ),
          const SizedBox(height: 16),
          kSolveLabel,
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: solveOpts.map((o) {
              const names = {'P': 'Power', 'V': 'Voltage', 'I': 'Current', 'R': 'Resistance'};
              return ButtonSegment(value: o, label: Text(names[o]!));
            }).toList(),
            selected: {_solve},
            onSelectionChanged: (s) => _changeSolve(s.first),
          ),
          const SizedBox(height: 20),
          CalcField(controller: _pCtrl, label: 'Power (P)', unit: 'W', isOutput: _solve == 'P'),
          if (showV) ...[
            const SizedBox(height: 12),
            CalcField(controller: _vCtrl, label: 'Voltage (V)', unit: 'V', isOutput: _solve == 'V'),
          ],
          if (showI) ...[
            const SizedBox(height: 12),
            CalcField(controller: _iCtrl, label: 'Current (I)', unit: 'A', isOutput: _solve == 'I'),
          ],
          if (showR) ...[
            const SizedBox(height: 12),
            CalcField(controller: _rCtrl, label: 'Resistance (R)', unit: 'Ω', isOutput: _solve == 'R'),
          ],
          const SizedBox(height: 24),
          CalcButtons(onCalculate: _calc, onReset: _reset),
          if (_result != null) ...[
            const SizedBox(height: 16),
            ResultCard(text: _result!, isError: _err),
          ],
        ],
      ),
    );
  }
}

// ─── SERIES RESISTORS ─────────────────────────────────────────────────────────

class _SeriesTab extends StatefulWidget {
  const _SeriesTab();
  @override
  State<_SeriesTab> createState() => _SeriesTabState();
}

class _SeriesTabState extends State<_SeriesTab> {
  final _addCtrl = TextEditingController();
  final List<double> _resistors = [];

  @override
  void dispose() { _addCtrl.dispose(); super.dispose(); }

  double get _total => _resistors.fold(0.0, (s, r) => s + r);

  String _fmtR(double r) {
    if (r >= 1e9) return '${fmtNum(r / 1e9)} GΩ';
    if (r >= 1e6) return '${fmtNum(r / 1e6)} MΩ';
    if (r >= 1e3) return '${fmtNum(r / 1e3)} kΩ';
    return '${fmtNum(r)} Ω';
  }

  void _add() {
    final v = double.tryParse(_addCtrl.text.trim());
    if (v != null && v > 0) {
      setState(() { _resistors.add(v); _addCtrl.clear(); });
    }
  }

  void _remove(int i) => setState(() => _resistors.removeAt(i));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CalcHeader(
                title: 'Series Resistors',
                formula: 'Rₜ = R₁ + R₂ + …',
                note: 'Total resistance equals the sum of all resistors',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _addCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.eE+\-]'))],
                      decoration: InputDecoration(
                        fillColor: Colors.grey.shade200,
                        labelText: 'Resistor value',
                        suffixText: 'Ω',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _add,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _resistors.isEmpty
              ? Center(
                  child: Text(
                    'Add resistors above to\ncalculate total resistance.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _resistors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: cs.primaryContainer,
                        child: Text('${i + 1}',
                            style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.w700)),
                      ),
                      title: Text(_fmtR(_resistors[i]),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: cs.error),
                        onPressed: () => _remove(i),
                      ),
                    ),
                  ),
                ),
        ),
        if (_resistors.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.calculate_outlined, color: cs.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Resistance',
                          style: TextStyle(fontSize: 12, color: cs.onPrimaryContainer)),
                      Text(_fmtR(_total),
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800,
                              color: cs.onPrimaryContainer)),
                    ],
                  ),
                ),
                Text('${_resistors.length} resistor${_resistors.length == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 12, color: cs.onPrimaryContainer.withOpacity(0.7))),
              ],
            ),
          ),
      ],
    );
  }
}

// ─── PARALLEL RESISTORS ───────────────────────────────────────────────────────

class _ParallelTab extends StatefulWidget {
  const _ParallelTab();
  @override
  State<_ParallelTab> createState() => _ParallelTabState();
}

class _ParallelTabState extends State<_ParallelTab> {
  final _addCtrl = TextEditingController();
  final List<double> _resistors = [];

  @override
  void dispose() { _addCtrl.dispose(); super.dispose(); }

  double get _total {
    if (_resistors.isEmpty) return 0;
    final sum = _resistors.fold(0.0, (s, r) => s + 1.0 / r);
    return sum == 0 ? 0 : 1.0 / sum;
  }

  String _fmtR(double r) {
    if (r >= 1e9) return '${fmtNum(r / 1e9)} GΩ';
    if (r >= 1e6) return '${fmtNum(r / 1e6)} MΩ';
    if (r >= 1e3) return '${fmtNum(r / 1e3)} kΩ';
    return '${fmtNum(r)} Ω';
  }

  void _add() {
    final v = double.tryParse(_addCtrl.text.trim());
    if (v != null && v > 0) {
      setState(() { _resistors.add(v); _addCtrl.clear(); });
    }
  }

  void _remove(int i) => setState(() => _resistors.removeAt(i));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CalcHeader(
                title: 'Parallel Resistors',
                formula: '1/Rₜ = 1/R₁ + 1/R₂ + …',
                note: 'Total resistance is less than the smallest individual resistor',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _addCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.eE+\-]'))],
                      decoration: InputDecoration(
                        fillColor: Colors.grey.shade200,
                        labelText: 'Resistor value',
                        suffixText: 'Ω',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _add,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _resistors.isEmpty
              ? Center(
                  child: Text(
                    'Add resistors above to\ncalculate total resistance.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _resistors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: cs.secondaryContainer,
                        child: Text('${i + 1}',
                            style: TextStyle(color: cs.onSecondaryContainer, fontWeight: FontWeight.w700)),
                      ),
                      title: Text(_fmtR(_resistors[i]),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: cs.error),
                        onPressed: () => _remove(i),
                      ),
                    ),
                  ),
                ),
        ),
        if (_resistors.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.calculate_outlined, color: cs.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Resistance',
                          style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer)),
                      Text(_fmtR(_total),
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800,
                              color: cs.onSecondaryContainer)),
                    ],
                  ),
                ),
                Text('${_resistors.length} resistor${_resistors.length == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 12, color: cs.onSecondaryContainer.withOpacity(0.7))),
              ],
            ),
          ),
      ],
    );
  }
}

// ─── RESISTOR COLOR CODE ──────────────────────────────────────────────────────

class _ColorCodeTab extends StatefulWidget {
  const _ColorCodeTab();
  @override
  State<_ColorCodeTab> createState() => _ColorCodeTabState();
}

class _ColorCodeTabState extends State<_ColorCodeTab> {
  int _b1 = 1; // Brown
  int _b2 = 0; // Black
  int _b3 = 1; // ×10
  int _b4 = 6; // Gold ±5%

  // (name, color, digit value)
  static const _digits = [
    ('Black',  Color(0xFF212121), 0),
    ('Brown',  Color(0xFF795548), 1),
    ('Red',    Color(0xFFD32F2F), 2),
    ('Orange', Color(0xFFE65100), 3),
    ('Yellow', Color(0xFFF9A825), 4),
    ('Green',  Color(0xFF2E7D32), 5),
    ('Blue',   Color(0xFF1565C0), 6),
    ('Violet', Color(0xFF6A1B9A), 7),
    ('Gray',   Color(0xFF546E7A), 8),
    ('White',  Color(0xFFBDBDBD), 9),
  ];

  // (name, color, multiplier value, display)
  static const _multipliers = [
    ('Black',  Color(0xFF212121), 1.0,   '×1'),
    ('Brown',  Color(0xFF795548), 10.0,  '×10'),
    ('Red',    Color(0xFFD32F2F), 100.0, '×100'),
    ('Orange', Color(0xFFE65100), 1e3,   '×1k'),
    ('Yellow', Color(0xFFF9A825), 1e4,   '×10k'),
    ('Green',  Color(0xFF2E7D32), 1e5,   '×100k'),
    ('Blue',   Color(0xFF1565C0), 1e6,   '×1M'),
    ('Violet', Color(0xFF6A1B9A), 1e7,   '×10M'),
    ('Gold',   Color(0xFFFFB300), 0.1,   '×0.1'),
    ('Silver', Color(0xFF9E9E9E), 0.01,  '×0.01'),
  ];

  // (name, color, tolerance string)
  static const _tolerances = [
    ('Brown',  Color(0xFF795548), '±1%'),
    ('Red',    Color(0xFFD32F2F), '±2%'),
    ('Green',  Color(0xFF2E7D32), '±0.5%'),
    ('Blue',   Color(0xFF1565C0), '±0.25%'),
    ('Violet', Color(0xFF6A1B9A), '±0.1%'),
    ('Gray',   Color(0xFF546E7A), '±0.05%'),
    ('Gold',   Color(0xFFFFB300), '±5%'),
    ('Silver', Color(0xFF9E9E9E), '±10%'),
  ];

  double get _resistance {
    final d1 = _digits[_b1].$3;
    final d2 = _digits[_b2].$3;
    final mult = _multipliers[_b3].$3;
    return (d1 * 10 + d2) * mult;
  }

  String get _tolerance => _tolerances[_b4].$3;

  String _fmtR(double r) {
    if (r >= 1e9) return '${fmtNum(r / 1e9)} GΩ';
    if (r >= 1e6) return '${fmtNum(r / 1e6)} MΩ';
    if (r >= 1e3) return '${fmtNum(r / 1e3)} kΩ';
    return '${fmtNum(r)} Ω';
  }

  Widget _bandBox(Color color, String label) {
    // final isDark = color.computeLuminance() < 0.3;
    return Column(
      children: [
        Container(
          width: 40,
          height: 64,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.black.withOpacity(0.15), width: 1.5),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _dropdown<T>({
    required String label,
    required List<(String, Color, T)> items,
    required int selectedIndex,
    required ValueChanged<int> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      value: selectedIndex,
      isExpanded: true,
      decoration: InputDecoration(
        fillColor: Colors.grey.shade200,
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      items: List.generate(items.length, (i) {
        final item = items[i];
        return DropdownMenuItem(
          value: i,
          child: Row(
            children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  color: item.$2,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.black.withOpacity(0.2)),
                ),
              ),
              const SizedBox(width: 10),
              Text(item.$1, style: const TextStyle(fontSize: 14)),
            ],
          ),
        );
      }),
      onChanged: (v) { if (v != null) onChanged(v); },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final r = _resistance;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CalcHeader(
            title: 'Resistor Color Code',
            formula: '4-Band',
            note: 'Select a color for each band to read the resistance value',
          ),
          const SizedBox(height: 24),

          // Visual band display
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withOpacity(0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _bandBox(_digits[_b1].$2, 'Band 1'),
                _bandBox(_digits[_b2].$2, 'Band 2'),
                _bandBox(_multipliers[_b3].$2, 'Band 3'),
                const SizedBox(width: 8), // visual gap
                _bandBox(_tolerances[_b4].$2, 'Band 4'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Dropdowns
          _dropdown(
            label: 'Band 1 – 1st digit',
            items: _digits.map((e) => (e.$1, e.$2, e.$3)).toList(),
            selectedIndex: _b1,
            onChanged: (v) => setState(() => _b1 = v),
          ),
          const SizedBox(height: 20),
          _dropdown(
            label: 'Band 2 – 2nd digit',
            items: _digits.map((e) => (e.$1, e.$2, e.$3)).toList(),
            selectedIndex: _b2,
            onChanged: (v) => setState(() => _b2 = v),
          ),
          const SizedBox(height: 20),
          _dropdown(
            label: 'Band 3 – Multiplier',
            items: _multipliers.map((e) => ('${e.$1}  ${e.$4}', e.$2, e.$3)).toList(),
            selectedIndex: _b3,
            onChanged: (v) => setState(() => _b3 = v),
          ),
          const SizedBox(height: 20),
          _dropdown(
            label: 'Band 4 – Tolerance',
            items: _tolerances.map((e) => ('${e.$1}  ${e.$3}', e.$2, e.$3)).toList(),
            selectedIndex: _b4,
            onChanged: (v) => setState(() => _b4 = v),
          ),
          const SizedBox(height: 20),

          // Result
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Resistance',
                    style: TextStyle(fontSize: 12, color: cs.onPrimaryContainer.withOpacity(0.8))),
                const SizedBox(height: 4),
                Text(_fmtR(r),
                    style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800,
                        color: cs.onPrimaryContainer)),
                const SizedBox(height: 4),
                Text('Tolerance: $_tolerance',
                    style: TextStyle(fontSize: 13, color: cs.onPrimaryContainer.withOpacity(0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
