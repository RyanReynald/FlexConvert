import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const FlexConvertApp());
}

class FlexConvertApp extends StatelessWidget {
  const FlexConvertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlexConvert',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5A0),
          secondary: Color(0xFF0077FF),
          surface: Color(0xFF1A1A1A),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ─────────────────────────────────────────
//  MODELO DE DADOS
// ─────────────────────────────────────────
class Currency {
  final String code;
  final String name;
  final String flag;
  final double rateToUSD; // taxa em relação ao USD

  const Currency({
    required this.code,
    required this.name,
    required this.flag,
    required this.rateToUSD,
  });
}

// ─────────────────────────────────────────
//  TELA PRINCIPAL (StatefulWidget)
// ─────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // Lista de moedas disponíveis
  static const List<Currency> currencies = [
    Currency(code: 'USD', name: 'Dólar Americano', flag: '🇺🇸', rateToUSD: 1.0),
    Currency(code: 'BRL', name: 'Real Brasileiro',  flag: '🇧🇷', rateToUSD: 5.05),
    Currency(code: 'EUR', name: 'Euro',             flag: '🇪🇺', rateToUSD: 0.92),
    Currency(code: 'GBP', name: 'Libra Esterlina',  flag: '🇬🇧', rateToUSD: 0.79),
    Currency(code: 'JPY', name: 'Iene Japonês',     flag: '🇯🇵', rateToUSD: 149.5),
    Currency(code: 'CAD', name: 'Dólar Canadense',  flag: '🇨🇦', rateToUSD: 1.36),
    Currency(code: 'AUD', name: 'Dólar Australiano',flag: '🇦🇺', rateToUSD: 1.53),
    Currency(code: 'CHF', name: 'Franco Suíço',     flag: '🇨🇭', rateToUSD: 0.90),
    Currency(code: 'ARS', name: 'Peso Argentino',   flag: '🇦🇷', rateToUSD: 870.0),
    Currency(code: 'MXN', name: 'Peso Mexicano',    flag: '🇲🇽', rateToUSD: 17.1),
  ];

  // Estado da conversão
  Currency _from = currencies[0]; // USD
  Currency _to   = currencies[1]; // BRL
  String   _inputValue  = '';
  double   _result      = 0.0;

  // Controller do campo de texto
  final TextEditingController _controller = TextEditingController();

  // Animação do resultado
  late AnimationController _animController;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ── Lógica de conversão ──────────────────
  void _convert(String value) {
    setState(() {
      _inputValue = value;
      if (value.isEmpty) {
        _result = 0;
        _animController.reset();
        return;
      }
      final double amount = double.tryParse(value.replaceAll(',', '.')) ?? 0;
      // amount → USD → moeda destino
      final double inUSD = amount / _from.rateToUSD;
      _result = inUSD * _to.rateToUSD;
    });
    _animController.forward(from: 0);
  }

  // ── Trocar moedas ────────────────────────
  void _swap() {
    setState(() {
      final temp = _from;
      _from = _to;
      _to   = temp;
    });
    _convert(_inputValue);
  }

  // ── Formatar resultado ───────────────────
  String get _formattedResult {
    if (_result == 0) return '0,00';
    if (_result >= 1000000) {
      return '${(_result / 1000000).toStringAsFixed(2)}M';
    }
    if (_result >= 1000) {
      final parts = _result.toStringAsFixed(2).split('.');
      final intPart = parts[0];
      final decPart = parts[1];
      final formatted = intPart.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => '.',
      );
      return '$formatted,$decPart';
    }
    return _result.toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────
              _HeaderWidget(),
              const SizedBox(height: 40),

              // ── Card de conversão ───────────────────
              _ConversionCard(
                from: _from,
                to: _to,
                currencies: currencies,
                controller: _controller,
                onFromChanged: (c) {
                  setState(() => _from = c);
                  _convert(_inputValue);
                },
                onToChanged: (c) {
                  setState(() => _to = c);
                  _convert(_inputValue);
                },
                onInputChanged: _convert,
                onSwap: _swap,
              ),

              const SizedBox(height: 28),

              // ── Resultado ───────────────────────────
              _ResultWidget(
                animation: _fadeAnim,
                result: _formattedResult,
                currency: _to,
                hasValue: _inputValue.isNotEmpty && _result > 0,
              ),

              const SizedBox(height: 28),

              // ── Taxa de câmbio info ──────────────────
              _RateInfoWidget(from: _from, to: _to),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Header
// ─────────────────────────────────────────
class _HeaderWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF00E5A0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.currency_exchange,
              color: Color(0xFF0D0D0D), size: 22),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'FlexConvert',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Conversor de Moedas',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Card de Conversão (StatefulWidget)
// ─────────────────────────────────────────
class _ConversionCard extends StatefulWidget {
  final Currency from;
  final Currency to;
  final List<Currency> currencies;
  final TextEditingController controller;
  final ValueChanged<Currency> onFromChanged;
  final ValueChanged<Currency> onToChanged;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onSwap;

  const _ConversionCard({
    required this.from,
    required this.to,
    required this.currencies,
    required this.controller,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onInputChanged,
    required this.onSwap,
  });

  @override
  State<_ConversionCard> createState() => _ConversionCardState();
}

class _ConversionCardState extends State<_ConversionCard> {
  bool _swapping = false;

  Future<void> _handleSwap() async {
    setState(() => _swapping = true);
    await Future.delayed(const Duration(milliseconds: 200));
    widget.onSwap();
    setState(() => _swapping = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // ── De ──────────────────────────────────
          _CurrencyRow(
            label: 'De',
            currency: widget.from,
            currencies: widget.currencies,
            onChanged: widget.onFromChanged,
          ),
          const SizedBox(height: 16),

          // ── Campo de entrada ─────────────────────
          _InputField(
            controller: widget.controller,
            currencyCode: widget.from.code,
            onChanged: widget.onInputChanged,
          ),

          const SizedBox(height: 16),

          // ── Botão de troca ───────────────────────
          Center(
            child: GestureDetector(
              onTap: _handleSwap,
              child: AnimatedRotation(
                turns: _swapping ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5A0).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFF00E5A0).withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.swap_vert_rounded,
                    color: Color(0xFF00E5A0),
                    size: 22,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Para ─────────────────────────────────
          _CurrencyRow(
            label: 'Para',
            currency: widget.to,
            currencies: widget.currencies,
            onChanged: widget.onToChanged,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Linha de Moeda com Dropdown
// ─────────────────────────────────────────
class _CurrencyRow extends StatelessWidget {
  final String label;
  final Currency currency;
  final List<Currency> currencies;
  final ValueChanged<Currency> onChanged;

  const _CurrencyRow({
    required this.label,
    required this.currency,
    required this.currencies,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF666666), fontSize: 13),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF242424),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Currency>(
              value: currency,
              dropdownColor: const Color(0xFF242424),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF666666), size: 18),
              items: currencies.map((c) {
                return DropdownMenuItem<Currency>(
                  value: c,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(c.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(c.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (c) {
                if (c != null) onChanged(c);
              },
              selectedItemBuilder: (context) {
                return currencies.map((c) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(c.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(c.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  );
                }).toList();
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Campo de Entrada (StatefulWidget)
// ─────────────────────────────────────────
class _InputField extends StatefulWidget {
  final TextEditingController controller;
  final String currencyCode;
  final ValueChanged<String> onChanged;

  const _InputField({
    required this.controller,
    required this.currencyCode,
    required this.onChanged,
  });

  @override
  State<_InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<_InputField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused
              ? const Color(0xFF00E5A0)
              : const Color(0xFF2A2A2A),
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: Focus(
        onFocusChange: (f) => setState(() => _focused = f),
        child: TextField(
          controller: widget.controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.15),
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
            prefixText: '  ',
            suffixText: '${widget.currencyCode}  ',
            suffixStyle: const TextStyle(
              color: Color(0xFF00E5A0),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          ),
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Resultado (com AnimatedBuilder)
// ─────────────────────────────────────────
class _ResultWidget extends StatelessWidget {
  final Animation<double> animation;
  final String result;
  final Currency currency;
  final bool hasValue;

  const _ResultWidget({
    required this.animation,
    required this.result,
    required this.currency,
    required this.hasValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00E5A0), Color(0xFF0077FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(1.5),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          borderRadius: BorderRadius.circular(18.5),
        ),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resultado',
              style: TextStyle(color: Color(0xFF666666), fontSize: 12),
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Opacity(
                  opacity: hasValue ? animation.value : 1.0,
                  child: child,
                );
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currency.flag,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      result,
                      style: const TextStyle(
                        color: Color(0xFF00E5A0),
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2,
                      ),
                    ),
                  ),
                  Text(
                    currency.code,
                    style: const TextStyle(
                      color: Color(0xFF444444),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              currency.name,
              style: const TextStyle(color: Color(0xFF444444), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
//  WIDGET: Informação de Taxa
// ─────────────────────────────────────────
class _RateInfoWidget extends StatelessWidget {
  final Currency from;
  final Currency to;

  const _RateInfoWidget({required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    final double rate = to.rateToUSD / from.rateToUSD;
    final String rateStr = rate >= 100
        ? rate.toStringAsFixed(0)
        : rate >= 10
            ? rate.toStringAsFixed(2)
            : rate.toStringAsFixed(4);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFF444444), size: 16),
          const SizedBox(width: 10),
          Text(
            '1 ${from.code} = $rateStr ${to.code}',
            style: const TextStyle(
              color: Color(0xFF888888),
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF00E5A0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Simulado',
              style: TextStyle(
                color: Color(0xFF00E5A0),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
