import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/pages/home_page.dart';
import 'package:projeto/utils/paleta_acessivel.dart';

import '../helpers/ambiente.dart';

const telaAlta = Size(800, 3000);

Finder botao(String texto) => find.widgetWithText(ElevatedButton, texto);

int corDoBotao(WidgetTester tester, String texto) =>
    tester
        .widget<ElevatedButton>(botao(texto))
        .style!
        .backgroundColor!
        .resolve({})!
        .toARGB32();

int corDoTexto(WidgetTester tester, String texto) =>
    tester.widget<Text>(find.text(texto)).style!.color!.toARGB32();

/// Abre a prancha com a categoria "Comida" (roxa) e um botão dentro dela.
Future<Ambiente> abrirComCategoria(
  WidgetTester tester, {
  Map<String, Object> preferencias = const {},
}) async {
  final ambiente = await Ambiente.criar(
    perfis: [perfilFicticio('p1', 'Ana')],
    preferencias: preferencias,
  );
  await avancar(tester);
  await ambiente.perfilService.salvarCategoriasPerfilAtivo({
    'Comida': const Color(0xFF9C27B0),
    'Lazer': const Color(0xFF00BCD4),
  });
  await ambiente.perfilService.salvarBotoesPerfilAtivo({
    'Comida': [BotaoAAC('pizza', Icons.star, const Color(0xFF9C27B0))],
  });
  await montar(tester, ambiente, const HomePage(), dp: telaAlta);
  return ambiente;
}

void main() {
  group('Exclusão de categoria com a prancha aberta', () {
    testWidgets('some da lista e das abas, sem afetar as outras', (
      tester,
    ) async {
      final ambiente = await abrirComCategoria(tester);
      expect(find.text('Comida'), findsWidgets);
      expect(find.byType(Tab), findsNWidgets(8));

      await ambiente.perfilService.excluirCategoria('Comida');
      await avancar(tester);

      expect(find.text('Comida'), findsNothing);
      expect(botao('pizza'), findsNothing);
      expect(find.text('Lazer'), findsWidgets);
      expect(find.byType(Tab), findsNWidgets(7));
      expect(botao('água'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('categoria recriada com o mesmo nome volta vazia', (
      tester,
    ) async {
      final ambiente = await abrirComCategoria(tester);

      await ambiente.perfilService.excluirCategoria('Comida');
      await avancar(tester);
      await ambiente.perfilService.salvarCategoriasPerfilAtivo({
        'Comida': const Color(0xFF9C27B0),
      });
      await avancar(tester);

      expect(find.text('Comida'), findsWidgets);
      expect(botao('pizza'), findsNothing);

      await encerrar(tester, ambiente);
    });

    testWidgets('categorias fixas nunca são removidas', (tester) async {
      final ambiente = await abrirComCategoria(tester);

      await ambiente.perfilService.salvarBotoesPerfilAtivo({});
      await avancar(tester);

      for (final fixa in PaletaAcessivel.categoriasFixasPadrao.keys) {
        expect(find.text(fixa), findsWidgets, reason: fixa);
      }

      await encerrar(tester, ambiente);
    });
  });

  group('Botões personalizados no modo daltonismo', () {
    testWidgets('categoria personalizada troca para a cor equivalente', (
      tester,
    ) async {
      final ambiente = await abrirComCategoria(tester);
      expect(corDoBotao(tester, 'pizza'), 0xFF9C27B0);

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);

      expect(corDoBotao(tester, 'pizza'), 0xFF785EF0);

      await encerrar(tester, ambiente);
    });

    testWidgets('desligar restaura a cor original, sem alterar o banco', (
      tester,
    ) async {
      final ambiente = await abrirComCategoria(tester);

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);
      await ambiente.acessibilidadeService.definirModoDaltonismo(false);
      await avancar(tester, ms: 100);

      expect(corDoBotao(tester, 'pizza'), 0xFF9C27B0);
      final salvos = await ambiente.perfilService.getBotoesPerfilAtivoAsync();
      expect(salvos['Comida']!.single.color.toARGB32(), 0xFF9C27B0);

      await encerrar(tester, ambiente);
    });

    testWidgets('botão personalizado em categoria fixa segue a paleta ativa', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await ambiente.perfilService.salvarBotoesPerfilAtivo({
        'Coisas e lugares': [BotaoAAC('padrinho', Icons.star, Colors.blue)],
      });
      await montar(tester, ambiente, const HomePage(), dp: telaAlta);

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);

      final laranja =
          PaletaAcessivel.categoriasFixasDaltonismo['Coisas e lugares']!;
      expect(corDoBotao(tester, 'padrinho'), laranja.toARGB32());
      // O texto acompanha o contraste do novo fundo
      expect(
        corDoTexto(tester, 'padrinho'),
        PaletaAcessivel.textoSobre(laranja).toARGB32(),
      );

      await ambiente.acessibilidadeService.definirModoDaltonismo(false);
      await avancar(tester, ms: 100);

      expect(
        corDoBotao(tester, 'padrinho'),
        PaletaAcessivel.categoriasFixasPadrao['Coisas e lugares']!.toARGB32(),
      );

      await encerrar(tester, ambiente);
    });
  });

  group('Equivalência de cores', () {
    const seletorPadrao = <Color>[
      Color(0xFF9C27B0),
      Color(0xFF3F51B5),
      Color(0xFF795548),
      Color(0xFF673AB7),
      Color(0xFFFF5722),
      Color(0xFFFFC107),
      Color(0xFF00BCD4),
      Color(0xFFE91E63),
      Color(0xFFCDDC39),
    ];

    test('toda cor do seletor padrão vira uma cor do seletor acessível', () {
      final acessiveis =
          PaletaAcessivel.seletorDaltonismo.map((c) => c.toARGB32()).toSet();

      for (final cor in seletorPadrao) {
        final nova = PaletaAcessivel.paraDaltonismo(cor).toARGB32();
        expect(acessiveis, contains(nova));
      }
    });

    test('cores diferentes continuam diferentes', () {
      final novas =
          seletorPadrao
              .map((c) => PaletaAcessivel.paraDaltonismo(c).toARGB32())
              .toSet();

      expect(novas.length, seletorPadrao.length);
    });

    test('cor já acessível ou desconhecida não muda', () {
      for (final cor in [...PaletaAcessivel.seletorDaltonismo, Colors.teal]) {
        expect(PaletaAcessivel.paraDaltonismo(cor).toARGB32(), cor.toARGB32());
      }
    });
  });
}
