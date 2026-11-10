import 'package:flutter/material.dart';

/// Paletas de cor do modo daltonismo (baseadas na Okabe-Ito)
class PaletaAcessivel {
  PaletaAcessivel._();

  /// Preto ou branco, o que tiver mais contraste com [fundo] opaco.
  /// O melhor dos dois nunca fica abaixo de 4,58:1 (mínimo da WCAG: 4,5:1).
  static Color textoSobre(Color fundo) {
    final luminancia = fundo.computeLuminance();
    final comPreto = (luminancia + 0.05) / 0.05;
    final comBranco = 1.05 / (luminancia + 0.05);
    return comPreto >= comBranco ? Colors.black : Colors.white;
  }

  static const Map<int, String> _nomesDasCores = {
    // Seletores da paleta padrão
    0xFF9C27B0: 'roxo',
    0xFF3F51B5: 'índigo',
    0xFF795548: 'marrom',
    0xFF673AB7: 'roxo escuro',
    0xFFFF5722: 'laranja escuro',
    0xFFFFC107: 'âmbar',
    0xFF00BCD4: 'ciano',
    0xFFE91E63: 'rosa',
    0xFFCDDC39: 'lima',
    0xFF2196F3: 'azul',
    0xFFF44336: 'vermelho',
    0xFF4CAF50: 'verde',
    0xFFFF9800: 'laranja',
    0xFF009688: 'verde-azulado',
    // Seletor do modo daltonismo
    0xFFE69F00: 'laranja',
    0xFF0072B2: 'azul',
    0xFF009E73: 'verde-azulado',
    0xFFF0E442: 'amarelo',
    0xFFCC79A7: 'roxo-avermelhado',
    0xFF56B4E9: 'azul-céu',
    0xFFD55E00: 'vermelho-alaranjado',
    0xFF785EF0: 'roxo',
    0xFFDC267F: 'magenta',
    0xFF000000: 'preto',
  };

  /// Nome da cor para o leitor de tela, nos seletores de cor.
  static String nomeDaCor(Color cor) =>
      _nomesDasCores[cor.toARGB32()] ?? 'personalizada';

  // Cada cor do seletor padrão de categorias e a equivalente no modo daltonismo
  static const Map<int, Color> _equivalentesDaltonismo = {
    0xFF9C27B0: Color(0xFF785EF0), // roxo
    0xFF3F51B5: Color(0xFF0072B2), // índigo -> azul
    0xFF795548: Color(0xFF000000), // marrom -> preto
    0xFF673AB7: Color(0xFFCC79A7), // roxo escuro -> roxo-avermelhado
    0xFFFF5722: Color(0xFFD55E00), // laranja escuro -> vermelho-alaranjado
    0xFFFFC107: Color(0xFFE69F00), // âmbar -> laranja
    0xFF00BCD4: Color(0xFF56B4E9), // ciano -> azul-céu
    0xFFE91E63: Color(0xFFDC267F), // rosa -> magenta
    0xFFCDDC39: Color(0xFFF0E442), // lima -> amarelo
  };

  /// Cor a exibir no modo daltonismo. A cor salva não muda, então desligar o
  /// modo restaura a original. Cores já acessíveis continuam iguais.
  static Color paraDaltonismo(Color cor) =>
      _equivalentesDaltonismo[cor.toARGB32()] ?? cor;

  /// Cores padrão das categorias fixas
  static const Map<String, Color> categoriasFixasPadrao = {
    'Núcleo': Colors.amber,
    'Pessoas': Colors.orange,
    'Necessidades': Colors.green,
    'Sentimentos': Colors.pink,
    'Coisas e lugares': Colors.blue,
    'Social': Colors.purple,
  };

  /// Cores das categorias fixas no modo daltonismo
  static const Map<String, Color> categoriasFixasDaltonismo = {
    'Núcleo': Color(0xFFF0E442), // amarelo
    'Pessoas': Color(0xFFD55E00), // vermelho-alaranjado
    'Necessidades': Color(0xFF785EF0), // roxo
    'Sentimentos': Color(0xFFCC79A7), // roxo-avermelhado
    'Coisas e lugares': Color(0xFF0072B2), // azul
    'Social': Color(0xFF009E73), // verde-azulado
  };

  /// Cores dos seletores no modo daltonismo
  static const List<Color> seletorDaltonismo = [
    Color(0xFFE69F00), // laranja
    Color(0xFF0072B2), // azul
    Color(0xFF009E73), // verde-azulado
    Color(0xFFF0E442), // amarelo
    Color(0xFFCC79A7), // roxo-avermelhado
    Color(0xFF56B4E9), // azul-céu
    Color(0xFFD55E00), // vermelho-alaranjado
    Color(0xFF785EF0), // roxo
    Color(0xFFDC267F), // magenta
    Color(0xFF000000), // preto
  ];
}
