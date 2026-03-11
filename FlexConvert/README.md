# 💱 FlexConvert

Conversor de moedas simples, limpo e intuitivo feito com **Flutter** + **tema escuro**.

## ✨ Funcionalidades

- Conversão entre 10 moedas populares (USD, BRL, EUR, GBP, JPY, CAD, AUD, CHF, ARS, MXN)
- Troca rápida entre moedas com botão animado ↕
- Resultado animado com fade-in
- Campo de entrada com borda animada ao focar
- Informação da taxa de câmbio em tempo real (valores simulados)

## 🏗️ Conceitos aplicados

| Conceito | Onde é usado |
|---|---|
| `StatelessWidget` | `_HeaderWidget`, `_CurrencyRow`, `_ResultWidget`, `_RateInfoWidget` |
| `StatefulWidget` | `HomeScreen`, `_ConversionCard`, `_InputField` |
| Gestão de estado | `setState()` para conversão, seleção de moedas, troca |
| Animações | `AnimationController`, `CurvedAnimation`, `AnimatedBuilder`, `AnimatedRotation`, `AnimatedContainer` |
| `DropdownButton` | Seleção de moedas |
| `TextEditingController` | Campo de valor |

## 🚀 Como rodar

```bash
flutter pub get
flutter run
```

## 📁 Estrutura

```
FlexConvert/
├── lib/
│   └── main.dart        # Todo o app em um único arquivo
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

> **Nota:** As taxas de câmbio são valores simulados/fixos para fins educacionais. 
> Para taxas em tempo real, integre uma API como ExchangeRate-API ou Open Exchange Rates.
