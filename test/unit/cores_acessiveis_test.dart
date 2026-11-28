import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/classe_palavra.dart';
import 'package:projeto/utils/paleta_acessivel.dart';

/// Contraste: fórmula da WCAG 2.2 (critérios 1.4.3 e 1.4.11).
/// Daltonismo: matrizes de Machado, Oliveira e Fernandes (2009), severidade 1.0,
/// aplicadas em RGB linear. Diferença entre cores: CIE76 (Delta E) em CIELAB.

double _paraLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();

double _paraSrgb(double c) {
  final v = c.clamp(0.0, 1.0);
  return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055;
}

double luminancia(Color c) =>
    0.2126 * _paraLinear(c.r) +
    0.7152 * _paraLinear(c.g) +
    0.0722 * _paraLinear(c.b);

double contraste(Color a, Color b) {
  final la = luminancia(a), lb = luminancia(b);
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

enum Visao { protanopia, deuteranopia, tritanopia }

const _matrizes = {
  Visao.protanopia: [
    [0.152286, 1.052583, -0.204868],
    [0.114503, 0.786281, 0.099216],
    [-0.003882, -0.048116, 1.051998],
  ],
  Visao.deuteranopia: [
    [0.367322, 0.860646, -0.227968],
    [0.280085, 0.672501, 0.047413],
    [-0.011820, 0.042940, 0.968881],
  ],
  Visao.tritanopia: [
    [1.255528, -0.076749, -0.178779],
    [-0.078411, 0.930809, 0.147602],
    [0.004733, 0.691367, 0.303900],
  ],
};

Color simular(Color c, Visao visao) {
  final m = _matrizes[visao]!;
  final r = _paraLinear(c.r), g = _paraLinear(c.g), b = _paraLinear(c.b);
  double canal(List<double> l) => _paraSrgb(l[0] * r + l[1] * g + l[2] * b);
  return Color.from(
    alpha: 1,
    red: canal(m[0]),
    green: canal(m[1]),
    blue: canal(m[2]),
  );
}

List<double> _lab(Color c) {
  final r = _paraLinear(c.r), g = _paraLinear(c.g), b = _paraLinear(c.b);
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}

double deltaE(Color a, Color b) {
  final la = _lab(a), lb = _lab(b);
  return sqrt(
    pow(la[0] - lb[0], 2) + pow(la[1] - lb[1], 2) + pow(la[2] - lb[2], 2),
  );
}

class ParMaisProximo {
  final String a, b;
  final double de;
  ParMaisProximo(this.a, this.b, this.de);
  @override
  String toString() => '$a x $b: ${de.toStringAsFixed(1)}';
}

ParMaisProximo parMaisProximo(Map<String, Color> cores, Visao visao) {
  final nomes = cores.keys.toList();
  ParMaisProximo? menor;
  for (var i = 0; i < nomes.length; i++) {
    for (var j = i + 1; j < nomes.length; j++) {
      final d = deltaE(
        simular(cores[nomes[i]]!, visao),
        simular(cores[nomes[j]]!, visao),
      );
      if (menor == null || d < menor.de) {
        menor = ParMaisProximo(nomes[i], nomes[j], d);
      }
    }
  }
  return menor!;
}

/// Critério definido antes da medição: Delta E >= 20 entre categorias.
const minimoDeltaE = 20.0;
const minimoContrasteTexto = 4.5;
const minimoContrasteIcone = 3.0;

void registrar(String linha) {
  File('build/medicoes_cores.txt')
    ..createSync(recursive: true)
    ..writeAsStringSync('$linha\n', mode: FileMode.append);
}

// Seletores definidos dentro de home_page.dart e perfis_page.dart
const seletorCategoriaPadrao = <String, Color>{
  'purple': Colors.purple,
  'indigo': Colors.indigo,
  'brown': Colors.brown,
  'deepPurple': Colors.deepPurple,
  'deepOrange': Colors.deepOrange,
  'amber': Colors.amber,
  'cyan': Colors.cyan,
  'pink': Colors.pink,
  'lime': Colors.lime,
};

const seletorPerfilPadrao = <String, Color>{
  'blue': Colors.blue,
  'red': Colors.red,
  'green': Colors.green,
  'orange': Colors.orange,
  'purple': Colors.purple,
  'pink': Colors.pink,
  'teal': Colors.teal,
  'amber': Colors.amber,
  'indigo': Colors.indigo,
  'cyan': Colors.cyan,
};

String hex(Color c) =>
    c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();

Map<String, Color> porNome(Map<ClassePalavra, Color> cores) => {
  for (final e in cores.entries) e.key.name: e.value,
};

Map<String, Color> seletorDaltonismo() => {
  for (final c in PaletaAcessivel.seletorDaltonismo) hex(c): c,
};

void main() {
  setUpAll(() {
    final arquivo = File('build/medicoes_cores.txt');
    if (arquivo.existsSync()) arquivo.deleteSync();
  });

  test('sanidade: contraste de preto e branco é 21:1', () {
    expect(contraste(Colors.black, Colors.white), closeTo(21, 0.01));
  });

  test('sanidade: Delta E de uma cor com ela mesma é 0', () {
    expect(deltaE(Colors.red, Colors.red), closeTo(0, 0.001));
  });

  group('Contraste do texto nos botões de comunicação, mínimo 4,5:1', () {
    void verificar(String nome, Map<String, Color> cores) {
      test(nome, () {
        final reprovadas = <String>[];
        for (final e in cores.entries) {
          final fundo = e.value;
          final c = contraste(PaletaAcessivel.textoSobre(fundo), fundo);
          registrar('CONTRASTE;$nome;${e.key};${c.toStringAsFixed(2)}');
          if (c < minimoContrasteTexto) {
            reprovadas.add('${e.key} (${c.toStringAsFixed(2)}:1)');
          }
        }
        expect(reprovadas, isEmpty, reason: 'Reprovadas: $reprovadas');
      });
    }

    verificar(
      'chave de Fitzgerald, paleta padrão',
      porNome(PaletaAcessivel.fitzgeraldPadrao),
    );
    verificar(
      'chave de Fitzgerald, modo daltonismo',
      porNome(PaletaAcessivel.fitzgeraldDaltonismo),
    );
    verificar('nova categoria, paleta padrão', seletorCategoriaPadrao);
    verificar('nova categoria, modo daltonismo', seletorDaltonismo());
  });

  group('Contraste do selo branco "EM USO" e do ícone de seleção', () {
    void verificar(String nome, Map<String, Color> cores, double minimo) {
      test(nome, () {
        final reprovadas = <String>[];
        for (final e in cores.entries) {
          final c = contraste(Colors.white, e.value);
          registrar('CONTRASTE;$nome;${e.key};${c.toStringAsFixed(2)}');
          if (c < minimo) {
            reprovadas.add('${e.key} (${c.toStringAsFixed(2)}:1)');
          }
        }
        expect(reprovadas, isEmpty, reason: 'Reprovadas: $reprovadas');
      });
    }

    verificar(
      'selo branco sobre a cor do perfil, paleta padrão (4,5:1)',
      seletorPerfilPadrao,
      minimoContrasteTexto,
    );
    verificar(
      'selo branco sobre a cor do perfil, modo daltonismo (4,5:1)',
      seletorDaltonismo(),
      minimoContrasteTexto,
    );
    verificar(
      'marca branca de seleção, nova categoria (3:1)',
      seletorCategoriaPadrao,
      minimoContrasteIcone,
    );
  });

  group('Distinção entre categorias com daltonismo simulado', () {
    for (final visao in Visao.values) {
      test('modo daltonismo, ${visao.name}: Delta E mínimo 20', () {
        final par = parMaisProximo(
          porNome(PaletaAcessivel.fitzgeraldDaltonismo),
          visao,
        );
        registrar('DELTAE;daltonismo;${visao.name};$par');
        expect(par.de, greaterThanOrEqualTo(minimoDeltaE), reason: '$par');
      });

      test('modo daltonismo supera a paleta padrão em ${visao.name}', () {
        final padrao = parMaisProximo(
          porNome(PaletaAcessivel.fitzgeraldPadrao),
          visao,
        );
        final daltonismo = parMaisProximo(
          porNome(PaletaAcessivel.fitzgeraldDaltonismo),
          visao,
        );
        registrar('DELTAE;padrao;${visao.name};$padrao');
        expect(
          daltonismo.de,
          greaterThan(padrao.de),
          reason: 'padrão: $padrao; daltonismo: $daltonismo',
        );
      });
    }
  });

  group('Paleta do modo daltonismo', () {
    test('as 6 categorias fixas têm cor nas duas paletas', () {
      const fixas = {
        'Núcleo',
        'Pessoas',
        'Necessidades',
        'Sentimentos',
        'Coisas e lugares',
        'Social',
      };

      expect(PaletaAcessivel.categoriasFixasPadrao.keys.toSet(), fixas);
      expect(PaletaAcessivel.categoriasFixasDaltonismo.keys.toSet(), fixas);
    });

    test('toda classe de palavra tem uma cor própria nas duas paletas', () {
      for (final paleta in [
        PaletaAcessivel.fitzgeraldPadrao,
        PaletaAcessivel.fitzgeraldDaltonismo,
      ]) {
        expect(paleta.keys.toSet(), ClassePalavra.values.toSet());
        expect(
          paleta.values.map((c) => c.toARGB32()).toSet().length,
          ClassePalavra.values.length,
        );
      }
    });

    test('o seletor não repete cores', () {
      final cores =
          PaletaAcessivel.seletorDaltonismo.map((c) => c.toARGB32()).toSet();

      expect(cores.length, PaletaAcessivel.seletorDaltonismo.length);
    });
  });
}
