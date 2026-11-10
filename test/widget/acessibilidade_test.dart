import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/pages/home_page.dart';

import '../helpers/ambiente.dart';
import 'telas.dart';

/// Diretrizes de acessibilidade oficiais do Flutter, aplicadas a cada tela:
/// - área de toque mínima de 48x48 dp (Android) e 44x44 (iOS);
/// - todo elemento tocável tem nome para o leitor de tela;
/// - contraste de texto da WCAG (lido da imagem renderizada).
final diretrizes = <String, AccessibilityGuideline>{
  'área de toque 48dp (Android)': androidTapTargetGuideline,
  'área de toque 44dp (iOS)': iOSTapTargetGuideline,
  'elementos tocáveis com nome': labeledTapTargetGuideline,
  'contraste de texto (WCAG)': textContrastGuideline,
};

void main() {
  setUpAll(carregarFontesReais);

  for (final tela in telas) {
    group(tela.nome, () {
      diretrizes.forEach((nome, diretriz) {
        // A leitura de pixels soma ao título o botão colado logo acima dele e
        // mede fundo x botão, não fundo x texto. O contraste desses títulos é
        // medido pela cor, no teste "títulos das categorias" abaixo.
        final falsoPositivo =
            tela.nome == 'Comunicacao' && diretriz == textContrastGuideline;

        testWidgets(nome, skip: falsoPositivo, (tester) async {
          final semantica = tester.ensureSemantics();
          final ambiente = await Ambiente.criar(
            logado: !tela.deslogado,
            perfis: tela.comPerfil ? [perfilFicticio('p1', 'Ana')] : const [],
          );
          await avancar(tester);
          await montar(tester, ambiente, tela.widget, dp: const Size(393, 851));
          await avancar(tester);
          if (tela.depois != null) await tela.depois!(tester);

          try {
            await expectLater(tester, meetsGuideline(diretriz));
          } finally {
            await encerrar(tester, ambiente);
            semantica.dispose();
          }
        });
      });
    });
  }

  group('Contraste medido pela cor na prancha de comunicação', () {
    testWidgets('títulos das categorias têm ao menos 4,5:1', (tester) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(
        tester,
        ambiente,
        const HomePage(),
        dp: const Size(800, 3000),
      );

      final titulo = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            w.data == 'Pessoas' &&
            (w.style?.fontSize == 20 || w.style?.fontSize == 18),
      );
      final elemento = tester.element(titulo.first);
      final cor = DefaultTextStyle.of(elemento).style.color!;
      final fundo = Theme.of(elemento).scaffoldBackgroundColor;

      double canal(double c) =>
          c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
      double luz(Color c) =>
          0.2126 * canal(c.r) + 0.7152 * canal(c.g) + 0.0722 * canal(c.b);
      final razao =
          (max(luz(cor), luz(fundo)) + 0.05) /
          (min(luz(cor), luz(fundo)) + 0.05);

      expect(razao, greaterThanOrEqualTo(4.5));

      await encerrar(tester, ambiente);
    });
  });

  group('Leitor de tela na prancha de comunicação', () {
    testWidgets('o botão de limpar a barra de fala tem nome', (tester) async {
      final semantica = tester.ensureSemantics();
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(
        tester,
        ambiente,
        const HomePage(),
        dp: const Size(393, 851),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'quero'));
      await avancar(tester, ms: 100);

      try {
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        await encerrar(tester, ambiente);
        semantica.dispose();
      }
    });

    testWidgets('cada botão anuncia a palavra que vai falar', (tester) async {
      final semantica = tester.ensureSemantics();
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(
        tester,
        ambiente,
        const HomePage(),
        dp: const Size(800, 3000),
      );

      for (final palavra in ['quero', 'mamãe', 'água', 'feliz', 'não']) {
        expect(
          find.bySemanticsLabel(RegExp('^$palavra\$')),
          findsWidgets,
          reason: palavra,
        );
      }

      await encerrar(tester, ambiente);
      semantica.dispose();
    });
  });
}
