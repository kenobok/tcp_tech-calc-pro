import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../widgets/calc_widgets.dart';

class ChemicalCalculatorScreen extends StatelessWidget {
  const ChemicalCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chemical Calculator'),
          bottom: TabBar(
            unselectedLabelColor: Colors.grey.shade400,
            labelColor: Colors.grey.shade200,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Molarity'),
              Tab(text: 'Dilution'),
              Tab(text: 'pH / pOH'),
              Tab(text: 'Mass & Moles'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _MolarityTab(),
            _DilutionTab(),
            _PHTab(),
            _MassMolesTab(),
          ],
        ),
      ),
    );
  }
}

// ─── MOLARITY  C = n / V ─────────────────────────────────────────────────────

class _MolarityTab extends StatefulWidget {
  const _MolarityTab();
  @override
  State<_MolarityTab> createState() => _MolarityTabState();
}

class _MolarityTabState extends State<_MolarityTab> {
  String _solve = 'C';
  final _cCtrl = TextEditingController();
  final _nCtrl = TextEditingController();
  final _vCtrl = TextEditingController();
  String? _result;
  bool _err = false;

  @override
  void dispose() {
    _cCtrl.dispose();
    _nCtrl.dispose();
    _vCtrl.dispose();
    super.dispose();
  }

  Map<String, TextEditingController> get _ctrls =>
      {'C': _cCtrl, 'n': _nCtrl, 'V': _vCtrl};

  void _changeSolve(String s) {
    _ctrls[_solve]!.clear(); // clear the old output field
    setState(() {
      _solve = s;
      _result = null;
      _err = false;
    });
  }

  void _reset() {
    for (final c in _ctrls.values) {
      c.clear();
    }
    setState(() {
      _result = null;
      _err = false;
    });
  }

  void _calc() {
    try {
      final double result;
      final String label, unit;

      if (_solve == 'C') {
        final n = double.parse(_nCtrl.text.trim());
        final v = double.parse(_vCtrl.text.trim());
        if (v <= 0) throw ArgumentError();
        result = n / v;
        _cCtrl.text = fmtNum(result);
        label = 'Concentration';
        unit = 'mol/L';
      } else if (_solve == 'n') {
        final c = double.parse(_cCtrl.text.trim());
        final v = double.parse(_vCtrl.text.trim());
        if (c < 0 || v <= 0) throw ArgumentError();
        result = c * v;
        _nCtrl.text = fmtNum(result);
        label = 'Moles';
        unit = 'mol';
      } else {
        final c = double.parse(_cCtrl.text.trim());
        final n = double.parse(_nCtrl.text.trim());
        if (c <= 0) throw ArgumentError();
        result = n / c;
        _vCtrl.text = fmtNum(result);
        label = 'Volume';
        unit = 'L';
      }

      setState(() {
        _result = '$label = ${fmtNum(result)} $unit';
        _err = false;
      });
    } catch (_) {
      setState(() {
        _result = 'Please enter valid positive numbers for the input fields.';
        _err = true;
      });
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
            title: 'Molarity',
            formula: 'C = n / V',
            note: 'C = concentration (mol/L)  ·  n = moles  ·  V = volume (L)',
          ),
          const SizedBox(height: 20),
          kSolveLabel,
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'C', label: Text('Concentration')),
              ButtonSegment(value: 'n', label: Text('Moles')),
              ButtonSegment(value: 'V', label: Text('Volume')),
            ],
            selected: {_solve},
            onSelectionChanged: (s) => _changeSolve(s.first),
          ),
          const SizedBox(height: 20),
          CalcField(
            controller: _nCtrl,
            label: 'Moles (n)',
            unit: 'mol',
            isOutput: _solve == 'n',
          ),
          const SizedBox(height: 12),
          CalcField(
            controller: _vCtrl,
            label: 'Volume (V)',
            unit: 'L',
            isOutput: _solve == 'V',
          ),
          const SizedBox(height: 12),
          CalcField(
            controller: _cCtrl,
            label: 'Concentration (C)',
            unit: 'mol/L',
            isOutput: _solve == 'C',
          ),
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

// ─── DILUTION  C₁V₁ = C₂V₂ ──────────────────────────────────────────────────

class _DilutionTab extends StatefulWidget {
  const _DilutionTab();
  @override
  State<_DilutionTab> createState() => _DilutionTabState();
}

class _DilutionTabState extends State<_DilutionTab> {
  String _solve = 'C2';
  final _c1 = TextEditingController();
  final _v1 = TextEditingController();
  final _c2 = TextEditingController();
  final _v2 = TextEditingController();
  String? _result;
  bool _err = false;

  Map<String, TextEditingController> get _ctrls =>
      {'C1': _c1, 'V1': _v1, 'C2': _c2, 'V2': _v2};

  @override
  void dispose() {
    _c1.dispose();
    _v1.dispose();
    _c2.dispose();
    _v2.dispose();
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
    for (final c in _ctrls.values) {
      c.clear();
    }
    setState(() {
      _result = null;
      _err = false;
    });
  }

  void _calc() {
    try {
      final double result;
      final String label, unit;

      if (_solve == 'C2') {
        final c1v = double.parse(_c1.text.trim());
        final v1v = double.parse(_v1.text.trim());
        final v2v = double.parse(_v2.text.trim());
        if (v2v <= 0) throw ArgumentError();
        result = (c1v * v1v) / v2v;
        _c2.text = fmtNum(result);
        label = 'C₂';
        unit = 'mol/L';
      } else if (_solve == 'V2') {
        final c1v = double.parse(_c1.text.trim());
        final v1v = double.parse(_v1.text.trim());
        final c2v = double.parse(_c2.text.trim());
        if (c2v <= 0) throw ArgumentError();
        result = (c1v * v1v) / c2v;
        _v2.text = fmtNum(result);
        label = 'V₂';
        unit = 'L';
      } else if (_solve == 'C1') {
        final v1v = double.parse(_v1.text.trim());
        final c2v = double.parse(_c2.text.trim());
        final v2v = double.parse(_v2.text.trim());
        if (v1v <= 0) throw ArgumentError();
        result = (c2v * v2v) / v1v;
        _c1.text = fmtNum(result);
        label = 'C₁';
        unit = 'mol/L';
      } else {
        final c1v = double.parse(_c1.text.trim());
        final c2v = double.parse(_c2.text.trim());
        final v2v = double.parse(_v2.text.trim());
        if (c1v <= 0) throw ArgumentError();
        result = (c2v * v2v) / c1v;
        _v1.text = fmtNum(result);
        label = 'V₁';
        unit = 'L';
      }

      setState(() {
        _result = '$label = ${fmtNum(result)} $unit';
        _err = false;
      });
    } catch (_) {
      setState(() {
        _result = 'Please enter valid positive numbers for the input fields.';
        _err = true;
      });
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
            title: 'Dilution',
            formula: 'C₁V₁ = C₂V₂',
            note:
                'C = concentration  ·  V = volume  ·  subscript 1 = initial, 2 = final',
          ),
          const SizedBox(height: 20),
          kSolveLabel,
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'C1', label: Text('C₁')),
              ButtonSegment(value: 'V1', label: Text('V₁')),
              ButtonSegment(value: 'C2', label: Text('C₂')),
              ButtonSegment(value: 'V2', label: Text('V₂')),
            ],
            selected: {_solve},
            onSelectionChanged: (s) => _changeSolve(s.first),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: CalcField(
                  controller: _c1,
                  label: 'C₁',
                  unit: 'mol/L',
                  isOutput: _solve == 'C1',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcField(
                  controller: _v1,
                  label: 'V₁',
                  unit: 'L',
                  isOutput: _solve == 'V1',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CalcField(
                  controller: _c2,
                  label: 'C₂',
                  unit: 'mol/L',
                  isOutput: _solve == 'C2',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CalcField(
                  controller: _v2,
                  label: 'V₂',
                  unit: 'L',
                  isOutput: _solve == 'V2',
                ),
              ),
            ],
          ),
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

// ─── pH / pOH ────────────────────────────────────────────────────────────────

class _PHTab extends StatefulWidget {
  const _PHTab();
  @override
  State<_PHTab> createState() => _PHTabState();
}

class _PHTabState extends State<_PHTab> {
  bool _phMode = true; // true = enter pH, false = enter [H+]
  final _inputCtrl = TextEditingController();
  List<String>? _results;
  bool _err = false;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _reset() {
    _inputCtrl.clear();
    setState(() {
      _results = null;
      _err = false;
    });
  }

  void _calc() {
    try {
      double ph, h, oh, poh;

      if (_phMode) {
        ph = double.parse(_inputCtrl.text.trim());
        if (ph < 0 || ph > 14) throw ArgumentError('pH out of range');
        h = math.pow(10, -ph).toDouble();
        poh = 14 - ph;
        oh = math.pow(10, -poh).toDouble();
      } else {
        h = double.parse(_inputCtrl.text.trim());
        if (h <= 0) throw ArgumentError('[H+] must be positive');
        ph = -math.log(h) / math.ln10;
        poh = 14 - ph;
        oh = math.pow(10, -poh).toDouble();
      }

      setState(() {
        _results = [
          'pH  =  ${fmtNum(ph)}',
          '[H⁺]  =  ${fmtNum(h)} mol/L',
          'pOH  =  ${fmtNum(poh)}',
          '[OH⁻]  =  ${fmtNum(oh)} mol/L',
        ];
        _err = false;
      });
    } catch (_) {
      setState(() {
        _results = [
          'Invalid input.${_phMode ? ' pH must be between 0 and 14.' : ' [H+] must be a positive number.'}',
        ];
        _err = true;
      });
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
            title: 'pH / pOH Calculator',
            formula: 'pH = −log[H⁺]',
            note: 'At 25 °C  ·  Kw = 1×10⁻¹⁴  ·  pH + pOH = 14',
          ),
          const SizedBox(height: 20),
          const Text(
            'Input mode:',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Enter pH')),
              ButtonSegment(value: false, label: Text('Enter [H⁺]')),
            ],
            selected: {_phMode},
            onSelectionChanged: (s) {
              _inputCtrl.clear();
              setState(() {
                _phMode = s.first;
                _results = null;
                _err = false;
              });
            },
          ),
          const SizedBox(height: 20),
          CalcField(
            controller: _inputCtrl,
            label: _phMode ? 'pH value (0 – 14)' : '[H⁺] concentration',
            unit: _phMode ? '' : 'mol/L',
          ),
          const SizedBox(height: 24),
          CalcButtons(onCalculate: _calc, onReset: _reset),
          if (_results != null) ...[
            const SizedBox(height: 16),
            _err
                ? ResultCard(text: _results!.first, isError: true)
                : MultiResultCard(lines: _results!),
          ],
        ],
      ),
    );
  }
}

// ─── MASS & MOLES  n = m / MW ─────────────────────────────────────────────────

class _MassMolesTab extends StatefulWidget {
  const _MassMolesTab();
  @override
  State<_MassMolesTab> createState() => _MassMolesTabState();
}

class _MassMolesTabState extends State<_MassMolesTab> {
  String _solve = 'n';
  final _nCtrl = TextEditingController();
  final _mCtrl = TextEditingController();
  final _mwCtrl = TextEditingController();
  String? _result;
  bool _err = false;

  Map<String, TextEditingController> get _ctrls =>
      {'n': _nCtrl, 'm': _mCtrl, 'MW': _mwCtrl};

  @override
  void dispose() {
    _nCtrl.dispose();
    _mCtrl.dispose();
    _mwCtrl.dispose();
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
    for (final c in _ctrls.values) {
      c.clear();
    }
    setState(() {
      _result = null;
      _err = false;
    });
  }

  void _calc() {
    try {
      final double result;
      final String label, unit;

      if (_solve == 'n') {
        final m = double.parse(_mCtrl.text.trim());
        final mw = double.parse(_mwCtrl.text.trim());
        if (mw <= 0 || m < 0) throw ArgumentError();
        result = m / mw;
        _nCtrl.text = fmtNum(result);
        label = 'Moles';
        unit = 'mol';
      } else if (_solve == 'm') {
        final n = double.parse(_nCtrl.text.trim());
        final mw = double.parse(_mwCtrl.text.trim());
        if (n < 0 || mw <= 0) throw ArgumentError();
        result = n * mw;
        _mCtrl.text = fmtNum(result);
        label = 'Mass';
        unit = 'g';
      } else {
        final m = double.parse(_mCtrl.text.trim());
        final n = double.parse(_nCtrl.text.trim());
        if (n <= 0 || m < 0) throw ArgumentError();
        result = m / n;
        _mwCtrl.text = fmtNum(result);
        label = 'Molar Mass';
        unit = 'g/mol';
      }

      setState(() {
        _result = '$label = ${fmtNum(result)} $unit';
        _err = false;
      });
    } catch (_) {
      setState(() {
        _result = 'Please enter valid positive numbers for the input fields.';
        _err = true;
      });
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
            title: 'Mass & Moles',
            formula: 'n = m / MW',
            note: 'n = moles (mol)  ·  m = mass (g)  ·  MW = molar mass (g/mol)',
          ),
          const SizedBox(height: 20),
          kSolveLabel,
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'n', label: Text('Moles')),
              ButtonSegment(value: 'm', label: Text('Mass')),
              ButtonSegment(value: 'MW', label: Text('Molar Mass')),
            ],
            selected: {_solve},
            onSelectionChanged: (s) => _changeSolve(s.first),
          ),
          const SizedBox(height: 20),
          CalcField(
            controller: _nCtrl,
            label: 'Moles (n)',
            unit: 'mol',
            isOutput: _solve == 'n',
          ),
          const SizedBox(height: 12),
          CalcField(
            controller: _mCtrl,
            label: 'Mass (m)',
            unit: 'g',
            isOutput: _solve == 'm',
          ),
          const SizedBox(height: 12),
          CalcField(
            controller: _mwCtrl,
            label: 'Molar Mass (MW)',
            unit: 'g/mol',
            isOutput: _solve == 'MW',
          ),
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
