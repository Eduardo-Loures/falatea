import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/games/cores_game.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/rotina_game.dart';
import 'package:projeto/pages/home_page.dart';
import 'package:projeto/pages/login_page.dart';
import 'package:projeto/pages/perfis_page.dart';
import 'package:projeto/utils/icones_app.dart';
import 'package:projeto/utils/paleta_acessivel.dart';

import '../helpers/ambiente.dart';

/// O guia oficial do Flutter só confere se existe algum nome. Aqui se confere
/// se é o nome certo, que é o que o leitor de tela vai anunciar.
void main() {
  group('Chave de dica nos jogos', () {
    final jogos = <String, Widget>{
      'Qual é?': const EscolherPictogramaGame(),
      'Emoções': const EmocoesGame(),
      'Cores': const CoresGame(),
      'Minha Rotina': const RotinaGame(),
    };

    jogos.forEach((nome, jogo) {
      testWidgets('$nome anuncia para que serve a chave', (tester) async {
        final semantica = tester.ensureSemantics();
        final ambiente = await Ambiente.criar();
        await montar(tester, ambiente, jogo);

        expect(
          find.bySemanticsLabel(RegExp('^Dica: destacar a resposta certa')),
          findsOneWidget,
        );

        await encerrar(tester, ambiente);
        semantica.dispose();
      });
    });

    testWidgets('ligar a chave continua funcionando', (tester) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const CoresGame());

      await tester.tap(find.byType(Switch));
      await avancar(tester, ms: 100);

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await encerrar(tester, ambiente);
    });
  });

  testWidgets('o botão de senha anuncia a ação e muda ao tocar', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    final ambiente = await Ambiente.criar(logado: false);
    await montar(tester, ambiente, const LoginPage());

    expect(find.byTooltip('Mostrar senha'), findsOneWidget);

    await tester.tap(find.byTooltip('Mostrar senha'));
    await avancar(tester, ms: 100);

    expect(find.byTooltip('Ocultar senha'), findsOneWidget);

    await encerrar(tester, ambiente);
    semantica.dispose();
  });

  testWidgets('o botão de limpar a barra de fala anuncia a ação', (
    tester,
  ) async {
    final ambiente = await Ambiente.criar(
      perfis: [perfilFicticio('p1', 'Ana')],
    );
    await avancar(tester);
    await montar(tester, ambiente, const HomePage());

    await tester.tap(find.widgetWithText(ElevatedButton, 'quero'));
    await avancar(tester, ms: 100);

    expect(find.byTooltip('Limpar'), findsOneWidget);

    await encerrar(tester, ambiente);
  });

  group('Seletores nos diálogos', () {
    testWidgets('novo perfil nomeia cada cor e cada ícone', (tester) async {
      final semantica = tester.ensureSemantics();
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(tester, ambiente, const PerfisPage());

      await tester.tap(find.text('Novo Perfil'));
      await avancar(tester);

      expect(find.bySemanticsLabel('Cor vermelho'), findsOneWidget);
      expect(find.bySemanticsLabel('Ícone sorriso'), findsOneWidget);

      await encerrar(tester, ambiente);
      semantica.dispose();
    });

    testWidgets('a cor escolhida é anunciada como selecionada', (tester) async {
      final semantica = tester.ensureSemantics();
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(tester, ambiente, const PerfisPage());
      await tester.tap(find.text('Novo Perfil'));
      await avancar(tester);

      await tester.tap(find.bySemanticsLabel('Cor vermelho'));
      await avancar(tester, ms: 100);

      expect(
        tester.getSemantics(find.bySemanticsLabel('Cor vermelho')),
        containsSemantics(
          label: 'Cor vermelho',
          isSelected: true,
          isButton: true,
        ),
      );

      await encerrar(tester, ambiente);
      semantica.dispose();
    });

    testWidgets('nova categoria nomeia cada cor', (tester) async {
      final semantica = tester.ensureSemantics();
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await montar(tester, ambiente, const HomePage());

      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
      await tester.tap(find.text('Nova'));
      await avancar(tester);

      expect(find.bySemanticsLabel('Cor roxo'), findsOneWidget);

      await encerrar(tester, ambiente);
      semantica.dispose();
    });
  });

  group('Nomes das cores e dos ícones', () {
    // Mesmas listas de home_page.dart e perfis_page.dart
    const seletores = <Color>[
      Colors.purple,
      Colors.indigo,
      Colors.brown,
      Colors.deepPurple,
      Colors.deepOrange,
      Colors.amber,
      Colors.cyan,
      Colors.pink,
      Colors.lime,
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.teal,
    ];

    test('toda cor oferecida tem nome próprio', () {
      final cores = [...seletores, ...PaletaAcessivel.seletorDaltonismo];
      final semNome =
          cores
              .where((c) => PaletaAcessivel.nomeDaCor(c) == 'personalizada')
              .toList();

      expect(semNome, isEmpty);
    });

    test('dentro de cada seletor, nenhuma cor repete o nome', () {
      final daltonismo = PaletaAcessivel.seletorDaltonismo.map(
        PaletaAcessivel.nomeDaCor,
      );
      final padrao = seletores.map(PaletaAcessivel.nomeDaCor);

      expect(daltonismo.toSet().length, daltonismo.length);
      expect(padrao.toSet().length, padrao.length);
    });

    test('cor fora das listas recebe um nome genérico', () {
      expect(
        PaletaAcessivel.nomeDaCor(const Color(0xFF123456)),
        'personalizada',
      );
    });

    test('ícones de perfil não repetem o nome', () {
      expect(IconesApp.perfisComNome.length, IconesApp.perfis.length);
    });
  });
}
