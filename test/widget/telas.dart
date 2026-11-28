import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/rotina_game.dart';
import 'package:projeto/pages/ajuda_pictogramas_page.dart';
import 'package:projeto/pages/configuracoes_page.dart';
import 'package:projeto/pages/gerenciar_categorias_page.dart';
import 'package:projeto/pages/home_page.dart';
import 'package:projeto/pages/jogos_page.dart';
import 'package:projeto/pages/login_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/pages/perfis_page.dart';
import 'package:projeto/pages/selecao_perfil_page.dart';
import 'package:projeto/widgets/avisos.dart';

import '../helpers/ambiente.dart';

class Tela {
  final String nome;
  final Widget widget;
  final bool comPerfil;
  final bool deslogado;

  /// Ação depois de montar, para telas que abrem por cima de outra.
  final Future<void> Function(WidgetTester)? depois;

  const Tela(
    this.nome,
    this.widget, {
    this.comPerfil = true,
    this.deslogado = false,
    this.depois,
  });
}

/// Toda tela abre em cima de um botão que dispara o diálogo de resultado.
class _AberturaResultado extends StatelessWidget {
  const _AberturaResultado();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => mostrarResultadoJogo(context, acertou: true),
          child: const Text('abrir resultado'),
        ),
      ),
    );
  }
}

final telas = <Tela>[
  const Tela('Login', LoginPage(), comPerfil: false, deslogado: true),
  const Tela('Modo', ModoPage()),
  const Tela(
    'Selecao de perfil (vazia)',
    SelecaoPerfilPage(),
    comPerfil: false,
  ),
  const Tela('Selecao de perfil', SelecaoPerfilPage()),
  const Tela('Gerenciar perfis (vazia)', PerfisPage(), comPerfil: false),
  const Tela('Gerenciar perfis', PerfisPage()),
  const Tela('Comunicacao', HomePage()),
  Tela(
    'Dialogo novo botao',
    const HomePage(),
    depois: (tester) async {
      await abrirNovoBotao(tester);
    },
  ),
  Tela(
    'Dialogo nova categoria',
    const HomePage(),
    depois: (tester) async {
      await abrirNovoBotao(tester);
      await tester.tap(find.text('Nova'));
      await avancar(tester);
    },
  ),
  Tela(
    'Dialogo novo perfil',
    const PerfisPage(),
    depois: (tester) async {
      await tester.tap(find.text('Novo Perfil'));
      await avancar(tester);
    },
  ),
  const Tela('Configuracoes', ConfiguracoesPage()),
  const Tela('Ajuda pictogramas', AjudaPictogramasPage()),
  const Tela('Gerenciar categorias', GerenciarCategoriasPage()),
  const Tela('Menu de jogos', JogosPage()),
  const Tela('Jogo Qual e', EscolherPictogramaGame()),
  const Tela('Jogo Emocoes', EmocoesGame()),
  const Tela('Jogo Rotina', RotinaGame()),
  Tela(
    'Dialogo resultado do jogo',
    const _AberturaResultado(),
    depois: (tester) async {
      await tester.tap(find.text('abrir resultado'));
      await avancar(tester);
    },
  ),
];

/// Abre o diálogo de novo botão. No celular deitado a tela de comunicação não
/// tem cabeçalho (nem o "+"): o responsável abre em retrato e pode girar o
/// aparelho com o diálogo aberto. O teste reproduz isso e volta ao tamanho
/// original, para medir o diálogo em paisagem.
Future<void> abrirNovoBotao(WidgetTester tester) async {
  final botao = find.byTooltip('Adicionar novo botão');
  if (botao.evaluate().isNotEmpty) {
    await tester.tap(botao);
    await avancar(tester);
    return;
  }
  final original = tester.view.physicalSize;
  tester.view.physicalSize = original.flipped;
  await avancar(tester);
  await tester.tap(botao);
  await avancar(tester);
  tester.view.physicalSize = original;
  await avancar(tester);
}
