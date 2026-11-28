import 'package:flutter/material.dart';
import 'package:projeto/models/classe_palavra.dart';

/// Cores dos botões (chave de Fitzgerald) e dos seletores. Os seletores do
/// modo daltonismo são baseados na Okabe-Ito.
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

  /// Chave de Fitzgerald modificada, o padrão de cores da CAA
  static const Map<ClassePalavra, Color> fitzgeraldPadrao = {
    ClassePalavra.pessoa: Color(0xFFFFEB3B), // amarelo
    ClassePalavra.verbo: Color(0xFF66BB6A), // verde
    ClassePalavra.substantivo: Color(0xFFFFA726), // laranja
    ClassePalavra.descritor: Color(0xFF64B5F6), // azul
    ClassePalavra.social: Color(0xFFF48FB1), // rosa
    ClassePalavra.negacao: Color(0xFFEF5350), // vermelho
    ClassePalavra.pergunta: Color(0xFFBA68C8), // roxo
    ClassePalavra.outra: Color(0xFFFFFFFF), // branco
  };

  /// A mesma chave no modo daltonismo: cada classe mantém o nome da cor, com
  /// brilho ajustado para continuar distinta nos três tipos de daltonismo
  static const Map<ClassePalavra, Color> fitzgeraldDaltonismo = {
    ClassePalavra.pessoa: Color(0xFFF3D62B), // amarelo
    ClassePalavra.verbo: Color(0xFF0F7251), // verde escuro
    ClassePalavra.substantivo: Color(0xFFFA9F5F), // laranja claro
    ClassePalavra.descritor: Color(0xFF63A0FB), // azul
    ClassePalavra.social: Color(0xFFFA58AB), // rosa
    ClassePalavra.negacao: Color(0xFFC22409), // vermelho escuro
    ClassePalavra.pergunta: Color(0xFFAC0BFC), // roxo
    ClassePalavra.outra: Color(0xFFFFFFFF), // branco
  };

  static Color corDaClasse(ClassePalavra classe, bool daltonismo) =>
      (daltonismo ? fitzgeraldDaltonismo : fitzgeraldPadrao)[classe]!;

  /// Classe predominante de cada categoria fixa: cor do bloco e dos botões sem
  /// classe definida. O Núcleo mistura classes, por isso é neutro.
  static const Map<String, ClassePalavra> classeDasCategoriasFixas = {
    'Núcleo': ClassePalavra.outra,
    'Pessoas': ClassePalavra.pessoa,
    'Necessidades': ClassePalavra.verbo,
    'Sentimentos': ClassePalavra.descritor,
    'Coisas e lugares': ClassePalavra.substantivo,
    'Social': ClassePalavra.social,
  };

  /// Cores padrão das categorias fixas
  static final Map<String, Color> categoriasFixasPadrao = {
    for (final e in classeDasCategoriasFixas.entries)
      e.key: corDaClasse(e.value, false),
  };

  /// Cores das categorias fixas no modo daltonismo
  static final Map<String, Color> categoriasFixasDaltonismo = {
    for (final e in classeDasCategoriasFixas.entries)
      e.key: corDaClasse(e.value, true),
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
