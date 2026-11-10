import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/games/cores_game.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/rotina_game.dart';
import 'package:projeto/pages/jogos_page.dart';

import '../helpers/ambiente.dart';

const palavras = [
  'MAÇÃ',
  'ÁGUA',
  'BOLA',
  'LEITE',
  'CARRO',
  'PÃO',
  'SUCO',
  'CAMA',
  'CANETA',
];
const emocoes = ['FELIZ', 'TRISTE', 'BRAVO', 'CANSADO'];
const cores = [
  'VERMELHO',
  'AZUL',
  'AMARELO',
  'VERDE',
  'LARANJA',
  'ROXO',
  'ROSA',
  'MARROM',
  'PRETO',
];

/// Ordem correta de cada rotina, conforme a especificação do jogo.
const rotinas = {
  'Escovar os dentes': [
    'Pegar a escova',
    'Pôr a pasta',
    'Escovar',
    'Enxaguar a boca',
  ],
  'Ir ao banheiro': ['Usar o vaso', 'Dar descarga', 'Lavar as mãos'],
  'Hora de comer': ['Lavar as mãos', 'Sentar à mesa', 'Comer'],
  'Tomar banho': [
    'Tirar a roupa',
    'Tomar banho',
    'Secar com a toalha',
    'Vestir a roupa',
  ],
  'Hora de dormir': [
    'Vestir o pijama',
    'Escovar os dentes',
    'Deitar na cama',
    'Dormir',
  ],
};

Finder botao(String texto) => find.widgetWithText(ElevatedButton, texto);

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await tester.tap(alvo);
  await avancar(tester, ms: 400);
}

/// Pontuação exibida na barra superior, ao lado da estrela.
int estrelas(WidgetTester tester) {
  final linha = find.ancestor(
    of: find.byIcon(Icons.star),
    matching: find.byType(Row),
  );
  final texto = find.descendant(of: linha.first, matching: find.byType(Text));
  return int.parse(tester.widget<Text>(texto).data!);
}

/// Sombra verde pulsante: é assim que a dica destaca uma alternativa.
bool estaDestacado(WidgetTester tester, String texto) {
  final caixas = find.ancestor(
    of: botao(texto),
    matching: find.byType(Container),
  );
  return tester.widgetList<Container>(caixas).any((c) {
    final d = c.decoration;
    return d is BoxDecoration && (d.boxShadow?.isNotEmpty ?? false);
  });
}

/// Regras comuns aos jogos de "escolher a resposta certa".
void testarJogoDeEscolha({
  required String nome,
  required Widget Function() jogo,
  required List<String> alternativas,
  required bool falaAoAbrir,
  required String botaoOuvir,
  String Function(String fala)? falaParaResposta,
}) {
  final resposta = falaParaResposta ?? (String fala) => fala;

  Future<(Ambiente, String)> abrir(WidgetTester tester) async {
    final ambiente = await Ambiente.criar();
    await montar(tester, ambiente, jogo());
    if (!falaAoAbrir) {
      await tocar(tester, find.text(botaoOuvir));
    }
    return (ambiente, resposta(ambiente.voz.falas.last));
  }

  group(nome, () {
    testWidgets('a palavra falada é uma resposta válida', (tester) async {
      final (ambiente, certa) = await abrir(tester);

      expect(alternativas, contains(certa));
      expect(botao(certa), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('acerto dá estrela, parabeniza e avança', (tester) async {
      final (ambiente, certa) = await abrir(tester);

      await tocar(tester, botao(certa));

      expect(find.text('Muito bem!'), findsOneWidget);
      expect(estrelas(tester), 1);

      await tocar(tester, find.text('Continuar'));
      expect(find.text('Muito bem!'), findsNothing);

      if (!falaAoAbrir) await tocar(tester, find.text(botaoOuvir));
      expect(resposta(ambiente.voz.falas.last), isNot(certa));

      await encerrar(tester, ambiente);
    });

    testWidgets('erro não dá estrela e repete a mesma fase', (tester) async {
      final (ambiente, certa) = await abrir(tester);
      final opcoes = alternativas.where(
        (a) => a != certa && botao(a).evaluate().isNotEmpty,
      );

      await tocar(tester, botao(opcoes.first));

      expect(find.text('Quase lá!'), findsOneWidget);
      expect(estrelas(tester), 0);

      await tocar(tester, find.text('Tentar de novo'));
      await tocar(tester, find.text(botaoOuvir));
      expect(resposta(ambiente.voz.falas.last), certa);

      await encerrar(tester, ambiente);
    });

    testWidgets('o botão de ouvir repete a palavra atual', (tester) async {
      final (ambiente, certa) = await abrir(tester);
      final antes = ambiente.voz.falas.length;

      await tocar(tester, find.text(botaoOuvir));

      expect(ambiente.voz.falas.length, antes + 1);
      expect(resposta(ambiente.voz.falas.last), certa);

      await encerrar(tester, ambiente);
    });

    testWidgets('um ciclo completo passa por todas as fases sem repetir', (
      tester,
    ) async {
      final (ambiente, primeira) = await abrir(tester);
      final vistas = <String>[primeira];

      for (var i = 0; i < alternativas.length; i++) {
        await tocar(tester, botao(vistas.last));
        await tocar(tester, find.text('Continuar'));
        if (!falaAoAbrir) await tocar(tester, find.text(botaoOuvir));
        if (i < alternativas.length - 1) {
          vistas.add(resposta(ambiente.voz.falas.last));
        }
      }

      expect(vistas.toSet(), alternativas.toSet());
      expect(vistas.length, alternativas.length);
      expect(estrelas(tester), alternativas.length);

      await encerrar(tester, ambiente);
    });

    testWidgets('a dica destaca só a resposta certa', (tester) async {
      final (ambiente, certa) = await abrir(tester);
      final visiveis = alternativas.where(
        (a) => botao(a).evaluate().isNotEmpty,
      );

      expect(visiveis.any((a) => estaDestacado(tester, a)), isFalse);

      await tester.tap(find.byType(Switch));
      await avancar(tester, ms: 100);

      for (final alternativa in visiveis) {
        expect(
          estaDestacado(tester, alternativa),
          alternativa == certa,
          reason: alternativa,
        );
      }

      await encerrar(tester, ambiente);
    });
  });
}

String? rotinaNaTela() {
  for (final nome in rotinas.keys) {
    final titulo = find.byWidgetPredicate(
      (w) => w is Text && w.data == nome && w.style?.fontSize == 24,
    );
    if (titulo.evaluate().isNotEmpty) return nome;
  }
  return null;
}

void main() {
  testarJogoDeEscolha(
    nome: 'Jogo "Qual é?"',
    jogo: EscolherPictogramaGame.new,
    alternativas: palavras,
    falaAoAbrir: true,
    botaoOuvir: 'Ouvir Palavra',
  );

  testarJogoDeEscolha(
    nome: 'Jogo "Emoções"',
    jogo: EmocoesGame.new,
    alternativas: emocoes,
    falaAoAbrir: true,
    botaoOuvir: 'Ouvir Emoção',
  );

  testarJogoDeEscolha(
    nome: 'Jogo "Cores"',
    jogo: CoresGame.new,
    alternativas: cores,
    falaAoAbrir: false,
    botaoOuvir: 'Ouvir Cor',
    falaParaResposta: (fala) => fala.toUpperCase(),
  );

  group('Jogo "Cores": alternativas', () {
    testWidgets('mostra 4 alternativas diferentes, incluindo a certa', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const CoresGame());
      await tocar(tester, find.text('Ouvir Cor'));

      final visiveis = cores.where((c) => botao(c).evaluate().isNotEmpty);

      expect(visiveis.length, 4);
      expect(visiveis, contains(ambiente.voz.falas.last.toUpperCase()));

      await encerrar(tester, ambiente);
    });
  });

  group('Jogo "Minha Rotina"', () {
    testWidgets('os cartões nunca começam já na ordem certa', (tester) async {
      for (var i = 0; i < 15; i++) {
        final ambiente = await Ambiente.criar();
        await montar(tester, ambiente, RotinaGame(key: UniqueKey()));

        final passos = rotinas[rotinaNaTela()]!;
        final naTela =
            tester
                .widgetList<Text>(
                  find.descendant(
                    of: find.byType(GridView),
                    matching: find.byType(Text),
                  ),
                )
                .map((t) => t.data)
                .toList();

        expect(naTela, unorderedEquals(passos));
        expect(naTela, isNot(equals(passos)));

        await encerrar(tester, ambiente);
      }
    });

    testWidgets('passo fora de ordem é recusado sem perder o progresso', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const RotinaGame());
      final passos = rotinas[rotinaNaTela()]!;

      await tocar(tester, botao(passos.last));

      expect(find.text('Esse não é o próximo passo.'), findsOneWidget);
      expect(ambiente.voz.falas.last, 'Não é esse');

      await tocar(tester, find.text('Tentar de novo'));
      expect(botao(passos.last), findsOneWidget);
      expect(estrelas(tester), 0);

      await encerrar(tester, ambiente);
    });

    testWidgets('passo certo sai da lista e é falado em voz alta', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const RotinaGame());
      final passos = rotinas[rotinaNaTela()]!;

      await tocar(tester, botao(passos.first));

      expect(botao(passos.first), findsNothing);
      expect(ambiente.voz.falas.last, passos.first);

      await encerrar(tester, ambiente);
    });

    testWidgets('as 5 rotinas podem ser concluídas na ordem certa', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const RotinaGame());
      final concluidas = <String>{};

      for (var i = 0; i < rotinas.length; i++) {
        final nome = rotinaNaTela()!;
        concluidas.add(nome);

        for (final passo in rotinas[nome]!) {
          await tocar(tester, botao(passo));
        }

        await avancar(tester, ms: 1000);
        expect(find.text('Você completou a rotina!'), findsOneWidget);
        await tocar(tester, find.text('Continuar'));
        expect(estrelas(tester), i + 1);
      }

      expect(concluidas, rotinas.keys.toSet());

      await encerrar(tester, ambiente);
    });

    testWidgets('a dica destaca só o próximo passo', (tester) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const RotinaGame());
      final passos = rotinas[rotinaNaTela()]!;

      await tester.tap(find.byType(Switch));
      await avancar(tester, ms: 100);

      for (final passo in passos) {
        expect(
          estaDestacado(tester, passo),
          passo == passos.first,
          reason: passo,
        );
      }

      await encerrar(tester, ambiente);
    });
  });

  group('Menu de jogos', () {
    final destinos = <String, Type>{
      'Qual é?': EscolherPictogramaGame,
      'Emoções': EmocoesGame,
      'Cores': CoresGame,
      'Minha Rotina': RotinaGame,
    };

    destinos.forEach((titulo, tela) {
      testWidgets('o cartão "$titulo" abre o jogo certo', (tester) async {
        final ambiente = await Ambiente.criar();
        await montar(tester, ambiente, const JogosPage());

        await tocar(tester, find.text(titulo));
        await avancar(tester);

        expect(find.byType(tela), findsOneWidget);

        await encerrar(tester, ambiente);
      });
    });

    testWidgets('sair do jogo interrompe a fala', (tester) async {
      final ambiente = await Ambiente.criar();
      await montar(tester, ambiente, const JogosPage());
      await tocar(tester, find.text('Emoções'));
      await avancar(tester);
      ambiente.voz.chamadas.clear();

      await tester.pageBack();
      await avancar(tester);

      expect(ambiente.voz.chamadas.map((c) => c.method), contains('stop'));

      await encerrar(tester, ambiente);
    });
  });
}
