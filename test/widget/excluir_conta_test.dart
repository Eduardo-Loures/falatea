import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:projeto/pages/configuracoes_page.dart';

import '../helpers/ambiente.dart';

/// Registra se a conta foi excluída: o MockUser não guarda essa informação.
// ignore: must_be_immutable
class UsuarioEspiao extends MockUser {
  // Email único: erros simulados ficam guardados por valor do usuário e
  // passariam de um teste para o outro.
  UsuarioEspiao()
    : super(uid: usuarioTeste, email: 'teste${_contador++}@exemplo.com');

  static int _contador = 0;

  bool excluido = false;

  @override
  Future<void> delete() async {
    await super.delete();
    excluido = true;
  }
}

Future<(Ambiente, UsuarioEspiao)> abrir(
  WidgetTester tester, {
  void Function(UsuarioEspiao)? preparar,
}) async {
  final usuario = UsuarioEspiao();
  preparar?.call(usuario);
  final ambiente = await Ambiente.criar(
    perfis: [perfilFicticio('p1', 'Ana')],
    authPersonalizado: MockFirebaseAuth(signedIn: true, mockUser: usuario),
  );
  await avancar(tester);
  await montar(
    tester,
    ambiente,
    const ConfiguracoesPage(),
    dp: const Size(800, 3000),
  );
  await tester.tap(find.text('Excluir Conta'));
  await avancar(tester);
  return (ambiente, usuario);
}

final campoConfirmacao = find.widgetWithText(
  TextField,
  'Digite EXCLUIR para confirmar',
);
final campoSenha = find.widgetWithText(TextField, 'Digite sua senha');
final botaoExcluir = find.widgetWithText(FilledButton, 'Excluir conta');

bool botaoLiberado(WidgetTester tester) =>
    tester.widget<FilledButton>(botaoExcluir).onPressed != null;

Future<void> confirmar(WidgetTester tester, String senha) async {
  await tester.enterText(campoConfirmacao, 'EXCLUIR');
  await tester.enterText(campoSenha, senha);
  await tester.pump();
  await tester.tap(botaoExcluir);
  await avancar(tester, ms: 2000);
}

Future<int> perfisNoBanco(Ambiente ambiente) async {
  final snap =
      await ambiente.db
          .collection('usuarios')
          .doc(usuarioTeste)
          .collection('perfis')
          .get();
  return snap.docs.length;
}

void main() {
  testWidgets('a senha certa apaga os dados e a conta', (tester) async {
    final (ambiente, usuario) = await abrir(tester);

    await confirmar(tester, 'senha-correta');

    expect(await perfisNoBanco(ambiente), 0);
    expect(usuario.excluido, isTrue);

    await encerrar(tester, ambiente);
  });

  testWidgets('a senha errada avisa e não apaga nada', (tester) async {
    final (ambiente, usuario) = await abrir(
      tester,
      preparar:
          (u) => whenCalling(
            Invocation.method(#reauthenticateWithCredential, null),
          ).on(u).thenThrow(FirebaseAuthException(code: 'invalid-credential')),
    );

    await confirmar(tester, 'senha-errada');

    expect(find.text('Senha incorreta.'), findsOneWidget);
    expect(await perfisNoBanco(ambiente), 1);
    expect(usuario.excluido, isFalse);

    await encerrar(tester, ambiente);
  });

  testWidgets('cancelar não apaga nada', (tester) async {
    final (ambiente, usuario) = await abrir(tester);

    await tester.tap(find.text('Cancelar'));
    await avancar(tester);

    expect(await perfisNoBanco(ambiente), 1);
    expect(usuario.excluido, isFalse);

    await encerrar(tester, ambiente);
  });

  testWidgets('o botão só libera com EXCLUIR e a senha digitados', (
    tester,
  ) async {
    final (ambiente, usuario) = await abrir(tester);

    expect(botaoLiberado(tester), isFalse);

    await tester.enterText(campoSenha, 'senha-correta');
    await tester.pump();
    expect(botaoLiberado(tester), isFalse, reason: 'falta digitar EXCLUIR');

    await tester.enterText(campoConfirmacao, 'excluir');
    await tester.pump();
    expect(botaoLiberado(tester), isTrue, reason: 'aceita minúsculas');

    await tester.enterText(campoSenha, '');
    await tester.pump();
    expect(botaoLiberado(tester), isFalse, reason: 'senha vazia');

    await tester.enterText(campoConfirmacao, 'APAGAR');
    await tester.enterText(campoSenha, 'senha-correta');
    await tester.pump();
    expect(botaoLiberado(tester), isFalse, reason: 'palavra errada');

    await tester.tap(botaoExcluir);
    await avancar(tester);
    expect(await perfisNoBanco(ambiente), 1);
    expect(usuario.excluido, isFalse);

    await encerrar(tester, ambiente);
  });

  testWidgets('falha ao excluir a conta mostra o erro', (tester) async {
    final (ambiente, _) = await abrir(
      tester,
      preparar:
          (u) => whenCalling(Invocation.method(#delete, null))
              .on(u)
              .thenThrow(FirebaseAuthException(code: 'network-request-failed')),
    );

    await confirmar(tester, 'senha-correta');

    expect(find.textContaining('Não foi possível excluir'), findsOneWidget);

    await encerrar(tester, ambiente);
  });

  testWidgets('o aviso diz que as imagens enviadas não são removidas', (
    tester,
  ) async {
    final (ambiente, _) = await abrir(tester);

    expect(
      find.textContaining('não são removidas automaticamente'),
      findsOneWidget,
    );

    await encerrar(tester, ambiente);
  });
}
