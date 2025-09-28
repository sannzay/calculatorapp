import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CalculatorApp',
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String displayText = '0';
  String _firstOperand = '';
  String _secondOperand = '';
  String _operator = '';

  String get _activeInput => _operator.isEmpty ? _firstOperand : _secondOperand;

  void _updateDisplay(String text) {
    setState(() {
      displayText = text;
    });
  }

  void _onNumberTap(String value) {
    setState(() {
      if (displayText.startsWith('Error')) {
        _clearAll();
      }

      if (_operator.isEmpty) {
        if (value == '.') {
          if (_firstOperand.contains('.')) return;
          _firstOperand = _firstOperand.isEmpty ? '0.' : '$_firstOperand.';
        } else {
          _firstOperand = (_firstOperand == '0') ? value : '$_firstOperand$value';
        }
        _updateDisplay(_firstOperand.isEmpty ? '0' : _firstOperand);
      } else {
        if (value == '.') {
          if (_secondOperand.contains('.')) return;
          _secondOperand = _secondOperand.isEmpty ? '0.' : '$_secondOperand.';
        } else {
          _secondOperand = (_secondOperand == '0') ? value : '$_secondOperand$value';
        }
        _updateDisplay(_secondOperand.isEmpty ? '0' : _secondOperand);
      }
    });
  }

  void _onOperatorTap(String op) {
    setState(() {
      if (_operator.isNotEmpty && _secondOperand.isNotEmpty) {
        final computation = _computeResult();
        if (computation == null) return;
        _firstOperand = computation;
        _secondOperand = '';
        _operator = op;
        _updateDisplay(_firstOperand);
      } else {
        if (_firstOperand.isEmpty) _firstOperand = '0';
        _operator = op;
      }
    });
  }

  String? _computeResult() {
    double left = double.tryParse(_firstOperand) ?? 0.0;
    double right = double.tryParse(_secondOperand) ?? 0.0;
    double result;

    switch (_operator) {
      case '+':
        result = left + right;
        break;
      case '-':
        result = left - right;
        break;
      case '*':
        result = left * right;
        break;
      case '/':
        if (right == 0.0) {
          _clearAll();
          _updateDisplay('Error: Division by zero');
          return null;
        }
        result = left / right;
        break;
      default:
        final current = _activeInput.isEmpty ? '0' : _activeInput;
        _updateDisplay(current);
        return current;
    }

    final formatted = _formatResult(result);
    _firstOperand = formatted;
    _operator = '';
    _secondOperand = '';
    _updateDisplay(formatted);
    return formatted;
  }

  String _formatResult(double value) {
    if (value.isInfinite || value.isNaN) return 'Error';
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    } else {
      String s = value.toStringAsFixed(10);
      s = s.replaceFirst(RegExp(r'\.?0+$'), '');
      return s;
    }
  }

  void _clearAll() {
    setState(() {
      _firstOperand = '';
      _secondOperand = '';
      _operator = '';
      displayText = '0';
    });
  }

  void _onEqualsTap() {
    setState(() {
      if (_operator.isEmpty) {
        _updateDisplay(_firstOperand.isEmpty ? '0' : _firstOperand);
        return;
      }
      if (_secondOperand.isEmpty) _secondOperand = '0';
      _computeResult();
    });
  }

  Widget _calcButton({
    required String label,
    required VoidCallback onTap,
    BoxDecoration? decoration,
    TextStyle? textStyle,
    EdgeInsetsGeometry? margin,
    double height = 72,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: margin ?? const EdgeInsets.all(8),
        height: height,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Ink(
              decoration: decoration ??
                  BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        offset: const Offset(0, 6),
                        blurRadius: 12,
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.6),
                        offset: const Offset(0, -2),
                        blurRadius: 4,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
              child: Center(
                child: Text(
                  label,
                  style: textStyle ??
                      const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF222222),
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const darkBg = Color(0xFF0F1113);
    const panelBg = Color(0xFF141518);
    const softCard = Color(0xFFF3F5F7);
    final operatorGradient = LinearGradient(colors: [Color(0xFFFE8C00), Color(0xFFFD6A02)]);
    final equalsGradient = LinearGradient(colors: [Color(0xFF34D399), Color(0xFF10B981)]);
    final clearGradient = LinearGradient(colors: [Color(0xFFFB7185), Color(0xFFEF4444)]);
    final displayGradient = LinearGradient(
      colors: [Color(0xFF202428), Color(0xFF0F1113)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    final operatorTextStyle = const TextStyle(
      color: Colors.white,
      fontSize: 24,
      fontWeight: FontWeight.w700,
    );
    final numberTextStyle = const TextStyle(
      color: Color(0xFF111827),
      fontSize: 22,
      fontWeight: FontWeight.w600,
    );
    final subduedNumberStyle = numberTextStyle.copyWith(color: Color(0xFF374151));

    return Scaffold(
      backgroundColor: darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (_operator.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Text(
                          '$_operator',
                          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                      decoration: BoxDecoration(
                        gradient: displayGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.03),
                            blurRadius: 2,
                            offset: const Offset(0, -1),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        reverse: true,
                        scrollDirection: Axis.horizontal,
                        child: Text(
                          displayText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: panelBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.6),
                    blurRadius: 20,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _calcButton(
                        label: 'Clear',
                        onTap: _clearAll,
                        flex: 2,
                        margin: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        decoration: BoxDecoration(
                          gradient: clearGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              offset: const Offset(0, 8),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _calcButton(
                        label: '/',
                        onTap: () => _onOperatorTap('/'),
                        decoration: BoxDecoration(
                          gradient: operatorGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              offset: const Offset(0, 8),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        textStyle: operatorTextStyle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      _calcButton(label: '7', onTap: () => _onNumberTap('7'), textStyle: numberTextStyle),
                      _calcButton(label: '8', onTap: () => _onNumberTap('8'), textStyle: numberTextStyle),
                      _calcButton(label: '9', onTap: () => _onNumberTap('9'), textStyle: numberTextStyle),
                      _calcButton(
                        label: '*',
                        onTap: () => _onOperatorTap('*'),
                        decoration: BoxDecoration(
                          gradient: operatorGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              offset: const Offset(0, 8),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        textStyle: operatorTextStyle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      _calcButton(label: '4', onTap: () => _onNumberTap('4'), textStyle: numberTextStyle),
                      _calcButton(label: '5', onTap: () => _onNumberTap('5'), textStyle: numberTextStyle),
                      _calcButton(label: '6', onTap: () => _onNumberTap('6'), textStyle: numberTextStyle),
                      _calcButton(
                        label: '-',
                        onTap: () => _onOperatorTap('-'),
                        decoration: BoxDecoration(
                          gradient: operatorGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              offset: const Offset(0, 8),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        textStyle: operatorTextStyle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      _calcButton(label: '1', onTap: () => _onNumberTap('1'), textStyle: numberTextStyle),
                      _calcButton(label: '2', onTap: () => _onNumberTap('2'), textStyle: numberTextStyle),
                      _calcButton(label: '3', onTap: () => _onNumberTap('3'), textStyle: numberTextStyle),
                      _calcButton(
                        label: '+',
                        onTap: () => _onOperatorTap('+'),
                        decoration: BoxDecoration(
                          gradient: operatorGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              offset: const Offset(0, 8),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        textStyle: operatorTextStyle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      _calcButton(
                        label: '0',
                        onTap: () => _onNumberTap('0'),
                        flex: 2,
                        textStyle: subduedNumberStyle,
                      ),
                      _calcButton(
                        label: '.',
                        onTap: () => _onNumberTap('.'),
                        textStyle: subduedNumberStyle,
                      ),
                      _calcButton(
                        label: '=',
                        onTap: _onEqualsTap,
                        decoration: BoxDecoration(
                          gradient: equalsGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.22),
                              offset: const Offset(0, 8),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        textStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
