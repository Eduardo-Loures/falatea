import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/models/classe_palavra.dart';
import 'package:projeto/pages/home_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/utils/paleta_acessivel.dart';

import '../helpers/ambiente.dart';

/// Layout alto, para todas as categorias serem construídas sem rolar.
const telaAlta = Size(800, 3000);

const botoesFixos = {
  'Núcleo': [
    'Eu',
    'você',
    'quero',
    'mais',
    'não',
    'sim',
    'ajuda',
    'parar',
    'acabou',
    'gosto',
    'isso',
    'ir',
  ],
  'Pessoas': ['mamãe', 'papai', 'vovó', 'professor', 'amigo'],
  'Necessidades': ['comer', 'beber', 'dormir', 'banheiro'],
  'Sentimentos': [
    'feliz',
    'triste',
    'com raiva',
    'com medo',
    'cansado',
    'com dor',
  ],
  'Coisas e lugares': ['água', 'leite', 'brinquedo', 'bola', 'casa', 'escola'],
  'Social': ['oi', 'tchau', 'obrigado', 'por favor', 'desculpa'],
};

Finder botao(String texto) => find.widgetWithText(ElevatedButton, texto);

Color corDoBotao(WidgetTester tester, String texto) {
  final estilo = tester.widget<ElevatedButton>(botao(texto)).style!;
  return estilo.backgroundColor!.resolve({})!;
}

Future<Ambiente> abrirHome(WidgetTester tester) async {
  final ambiente = await Ambiente.criar(perfis: [perfilFicticio('p1', 'Ana')]);
  await montar(tester, ambiente, const HomePage(), dp: telaAlta);
  return ambiente;
}

DocumentReference<Map<String, dynamic>> docCategoria(
  Ambiente ambiente,
  String categoria,
) => ambiente.db
    .collection('usuarios')
    .doc(usuarioTeste)
    .collection('perfis')
    .doc('p1')
    .collection('categorias')
    .doc(categoria);

Future<void> criarBotaoPelaTela(WidgetTester tester, String texto) async {
  await tester.tap(find.byTooltip('Adicionar novo botão'));
  await avancar(tester);
  await tester.enterText(find.byType(TextField).first, texto);
  await tester.tap(find.text('Criar'));
  await avancar(tester, ms: 800);
}

void main() {
  group('Prancha de comunicação', () {
    testWidgets('mostra as 6 categorias e os 38 botões fixos', (tester) async {
      final ambiente = await abrirHome(tester);

      botoesFixos.forEach((categoria, botoes) {
        expect(find.text(categoria), findsWidgets, reason: categoria);
        for (final texto in botoes) {
          expect(botao(texto), findsOneWidget, reason: texto);
        }
      });
      expect(botoesFixos.values.expand((b) => b).length, 38);

      await encerrar(tester, ambiente);
    });

    testWidgets('todos os botões fixos falam a própria palavra', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);
      final palavras = botoesFixos.values.expand((b) => b);

      for (final palavra in palavras) {
        await tester.tap(botao(palavra));
        await avancar(tester, ms: 100);
        expect(ambiente.voz.falas.last, palavra);
      }
      expect(ambiente.voz.falas.length, palavras.length);

      await encerrar(tester, ambiente);
    });

    testWidgets('a barra mostra a última palavra e pode ser limpa', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);
      expect(find.text('Clique em um botão para falar...'), findsOneWidget);

      await tester.tap(botao('água'));
      await avancar(tester, ms: 100);

      final barra = find.byWidgetPredicate(
        (w) => w is Text && w.data == 'água' && w.style?.fontSize != null,
      );
      expect(barra, findsWidgets);

      await tester.tap(find.byIcon(Icons.clear));
      await avancar(tester, ms: 100);
      expect(find.text('Clique em um botão para falar...'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('a barra acumula a frase e limpa sozinha', (tester) async {
      final ambiente = await abrirHome(tester);

      for (final palavra in ['Eu', 'quero', 'mais']) {
        await tester.tap(botao(palavra));
        await avancar(tester, ms: 100);
      }
      expect(find.text('Eu quero mais'), findsOneWidget);

      await avancar(tester, ms: 15000);
      expect(find.text('Clique em um botão para falar...'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('a seta volta para a escolha de modo', (tester) async {
      final ambiente = await abrirHome(tester);

      await tester.tap(find.byTooltip('Voltar para os modos'));
      await avancar(tester);

      expect(find.byType(ModoPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);

      await encerrar(tester, ambiente);
    });

    testWidgets('botão fixo não pode ser excluído', (tester) async {
      final ambiente = await abrirHome(tester);

      await tester.longPress(botao('água'));
      await avancar(tester);

      expect(find.text('Este botão não pode ser excluído.'), findsOneWidget);
      expect(botao('água'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('o nome do perfil ativo aparece no topo', (tester) async {
      final ambiente = await abrirHome(tester);

      expect(find.text('Ana'), findsOneWidget);

      await encerrar(tester, ambiente);
    });
  });

  group('Botões personalizados', () {
    testWidgets('botão criado aparece, fala e é salvo no banco', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);

      await criarBotaoPelaTela(tester, 'pizza');

      expect(botao('pizza'), findsOneWidget);
      await tester.tap(botao('pizza'));
      await avancar(tester, ms: 100);
      expect(ambiente.voz.falas.last, 'pizza');

      final doc = await docCategoria(ambiente, 'Núcleo').get();
      expect((doc.data()?['botoes'] as List).single['label'], 'pizza');

      await encerrar(tester, ambiente);
    });

    testWidgets('o diálogo ensina a buscar pictogramas e não perde o texto', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);
      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
      await tester.enterText(find.byType(TextField).first, 'pizza');

      final atalho = find.text('Como baixar mais pictogramas');
      await tester.ensureVisible(atalho);
      await avancar(tester);
      await tester.tap(atalho);
      await avancar(tester);
      expect(find.text('Copiar endereço do site'), findsOneWidget);

      await tester.pageBack();
      await avancar(tester);
      expect(find.widgetWithText(TextField, 'pizza'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('texto vazio é recusado com mensagem', (tester) async {
      final ambiente = await abrirHome(tester);

      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
      await tester.tap(find.text('Criar'));
      await avancar(tester);

      expect(find.text('Digite o texto do botão'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('botão salvo reaparece ao reabrir a tela', (tester) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      await ambiente.perfilService.salvarBotoesPerfilAtivo({
        'Objetos': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });

      await montar(tester, ambiente, const HomePage(), dp: telaAlta);

      expect(botao('pizza'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('pressão longa exclui depois de confirmar', (tester) async {
      final ambiente = await abrirHome(tester);
      await criarBotaoPelaTela(tester, 'pizza');
      await avancar(tester, ms: 3500);

      await tester.longPress(botao('pizza'));
      await avancar(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
      await avancar(tester, ms: 800);

      expect(botao('pizza'), findsNothing);
      final doc = await docCategoria(ambiente, 'Núcleo').get();
      expect(doc.data()?['botoes'], isEmpty);

      await encerrar(tester, ambiente);
    });

    testWidgets('cancelar mantém o botão', (tester) async {
      final ambiente = await abrirHome(tester);
      await criarBotaoPelaTela(tester, 'pizza');
      await avancar(tester, ms: 3500);

      await tester.longPress(botao('pizza'));
      await avancar(tester);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancelar'));
      await avancar(tester);

      expect(botao('pizza'), findsOneWidget);

      await encerrar(tester, ambiente);
    });
  });

  group('Contraste do conteúdo dos botões', () {
    testWidgets('botão escuro usa texto branco e botão claro, preto', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      // Em categoria personalizada, porque nas fixas vale a cor da categoria
      await ambiente.perfilService.salvarCategoriasPerfilAtivo({
        'Escura': const Color(0xFF000000),
        'Clara': const Color(0xFFF0E442),
      });
      await ambiente.perfilService.salvarBotoesPerfilAtivo({
        'Escura': [BotaoAAC('escuro', Icons.star, const Color(0xFF000000))],
        'Clara': [BotaoAAC('claro', Icons.star, const Color(0xFFF0E442))],
      });
      await montar(tester, ambiente, const HomePage(), dp: telaAlta);

      Color corDoTexto(String texto) =>
          tester.widget<Text>(find.text(texto)).style!.color!;

      expect(corDoTexto('escuro'), Colors.white);
      expect(corDoTexto('claro'), Colors.black);

      await encerrar(tester, ambiente);
    });
  });

  group('Categorias personalizadas', () {
    Future<void> criarCategoria(WidgetTester tester, String nome) async {
      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
      await tester.tap(find.text('Nova'));
      await avancar(tester);
      await tester.enterText(find.byType(TextField).last, nome);
      await tester.tap(find.text('Criar').last);
      await avancar(tester, ms: 800);
    }

    testWidgets('categoria nova é salva e aparece na prancha', (tester) async {
      final ambiente = await abrirHome(tester);

      await criarCategoria(tester, 'Comida');

      final doc = await docCategoria(ambiente, 'Comida').get();
      expect(doc.exists, isTrue);
      expect(find.text('Comida'), findsWidgets);

      await encerrar(tester, ambiente);
    });

    testWidgets('nome repetido é recusado', (tester) async {
      final ambiente = await abrirHome(tester);

      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
      await tester.tap(find.text('Nova'));
      await avancar(tester);
      await tester.enterText(find.byType(TextField).last, 'Núcleo');
      await tester.tap(find.text('Criar').last);
      await avancar(tester);

      expect(find.text('Essa categoria já existe'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('nome com barra é salvo ou recusado com mensagem', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);

      await criarCategoria(tester, 'Comida/Bebida');
      final erroCapturado = tester.takeException();

      final recusado = find.textContaining('barra').evaluate().isNotEmpty;
      final cores =
          await ambiente.perfilService.carregarCategoriasPerfilAtivo();
      final salvo = cores.containsKey('Comida/Bebida');

      expect(
        recusado || salvo,
        isTrue,
        reason:
            'Categoria aparece na tela, mas não foi salva. Erro: $erroCapturado',
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('categoria excluída some da prancha já aberta', (tester) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      await avancar(tester);
      final PerfilService perfis = ambiente.perfilService;
      await perfis.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});
      await montar(tester, ambiente, const HomePage(), dp: telaAlta);
      expect(find.text('Comida'), findsWidgets);

      // Mesmo fluxo de Configurações > Gerenciar Categorias > voltar
      await perfis.excluirCategoria('Comida');
      await avancar(tester);

      expect(find.text('Comida'), findsNothing);

      await encerrar(tester, ambiente);
    });
  });

  group('Modo daltonismo na prancha', () {
    testWidgets('ativar troca a cor dos botões fixos na hora', (tester) async {
      final ambiente = await abrirHome(tester);
      expect(
        corDoBotao(tester, 'água').toARGB32(),
        PaletaAcessivel.categoriasFixasPadrao['Coisas e lugares']!.toARGB32(),
      );

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);

      expect(
        corDoBotao(tester, 'água').toARGB32(),
        PaletaAcessivel.categoriasFixasDaltonismo['Coisas e lugares']!
            .toARGB32(),
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('desativar restaura a paleta padrão', (tester) async {
      final ambiente = await abrirHome(tester);

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);
      await ambiente.acessibilidadeService.definirModoDaltonismo(false);
      await avancar(tester, ms: 100);

      expect(
        corDoBotao(tester, 'não').toARGB32(),
        PaletaAcessivel.corDaClasse(ClassePalavra.negacao, false).toARGB32(),
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('cada botão fixo segue a chave de Fitzgerald', (tester) async {
      final ambiente = await abrirHome(tester);
      const exemplos = {
        'Eu': ClassePalavra.pessoa,
        'mamãe': ClassePalavra.pessoa,
        'quero': ClassePalavra.verbo,
        'água': ClassePalavra.substantivo,
        'feliz': ClassePalavra.descritor,
        'oi': ClassePalavra.social,
        'não': ClassePalavra.negacao,
      };

      for (final daltonismo in [false, true]) {
        await ambiente.acessibilidadeService.definirModoDaltonismo(daltonismo);
        await avancar(tester, ms: 100);
        exemplos.forEach((palavra, classe) {
          expect(
            corDoBotao(tester, palavra).toARGB32(),
            PaletaAcessivel.corDaClasse(classe, daltonismo).toARGB32(),
            reason: '$palavra, daltonismo: $daltonismo',
          );
        });
      }

      await encerrar(tester, ambiente);
    });

    testWidgets('abrir com o modo já ativo usa a paleta acessível', (
      tester,
    ) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
        preferencias: {'modo_daltonismo': true},
      );
      await avancar(tester);

      await montar(tester, ambiente, const HomePage(), dp: telaAlta);

      expect(
        corDoBotao(tester, 'quero').toARGB32(),
        PaletaAcessivel.corDaClasse(ClassePalavra.verbo, true).toARGB32(),
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('botão personalizado também segue a paleta acessível', (
      tester,
    ) async {
      final ambiente = await abrirHome(tester);
      await criarBotaoPelaTela(tester, 'pizza');

      await ambiente.acessibilidadeService.definirModoDaltonismo(true);
      await avancar(tester, ms: 100);

      expect(
        corDoBotao(tester, 'pizza').toARGB32(),
        PaletaAcessivel.categoriasFixasDaltonismo['Núcleo']!.toARGB32(),
      );

      await encerrar(tester, ambiente);
    });

    testWidgets(
      'botão criado no modo ativo usa a paleta, mesmo com cores já salvas',
      (tester) async {
        final ambiente = await Ambiente.criar(
          perfis: [perfilFicticio('p1', 'Ana')],
          preferencias: {'modo_daltonismo': true},
        );
        await avancar(tester);
        // Criar qualquer categoria grava as cores das categorias fixas também
        await ambiente.perfilService.salvarCategoriasPerfilAtivo({
          'Núcleo': PaletaAcessivel.categoriasFixasPadrao['Núcleo']!,
        });
        await montar(tester, ambiente, const HomePage(), dp: telaAlta);

        await criarBotaoPelaTela(tester, 'pizza');

        expect(
          corDoBotao(tester, 'pizza').toARGB32(),
          PaletaAcessivel.categoriasFixasDaltonismo['Núcleo']!.toARGB32(),
        );

        await encerrar(tester, ambiente);
      },
    );
  });
}
