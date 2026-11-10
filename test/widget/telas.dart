import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/games/cores_game.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/rotina_game.dart';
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
      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
    },
  ),
  Tela(
    'Dialogo nova categoria',
    const HomePage(),
    depois: (tester) async {
      await tester.tap(find.byTooltip('Adicionar novo botão'));
      await avancar(tester);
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
  const Tela('Gerenciar categorias', GerenciarCategoriasPage()),
  const Tela('Menu de jogos', JogosPage()),
  const Tela('Jogo Qual e', EscolherPictogramaGame()),
  const Tela('Jogo Emocoes', EmocoesGame()),
  const Tela('Jogo Cores', CoresGame()),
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
