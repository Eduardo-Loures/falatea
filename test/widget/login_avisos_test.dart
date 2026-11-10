import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:projeto/pages/login_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/widgets/avisos.dart';

import '../helpers/ambiente.dart';

Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

Future<void> preencherLogin(
  WidgetTester tester,
  String email,
  String senha,
) async {
  await tester.enterText(campo('Email'), email);
  await tester.enterText(campo('Senha'), senha);
  await tester.tap(find.text('Entrar'));
  await avancar(tester);
}

Future<Ambiente> abrirLogin(
  WidgetTester tester, {
  MockFirebaseAuth? auth,
}) async {
  final ambiente = await Ambiente.criar(logado: false, authPersonalizado: auth);
  await montar(tester, ambiente, const LoginPage());
  return ambiente;
}

void main() {
  group('Validação do formulário de login', () {
    testWidgets('campos vazios mostram mensagens e não entram', (tester) async {
      final ambiente = await abrirLogin(tester);

      await tester.tap(find.text('Entrar'));
      await avancar(tester);

      expect(find.text('Informe o email'), findsOneWidget);
      expect(find.text('Informe sua senha'), findsOneWidget);
      expect(find.byType(ModoPage), findsNothing);

      await encerrar(tester, ambiente);
    });

    testWidgets('senha curta é recusada', (tester) async {
      final ambiente = await abrirLogin(tester);

      await preencherLogin(tester, 'a@exemplo.com', '123');

      expect(
        find.text('Sua senha deve ter no mínimo 6 caracteres'),
        findsOneWidget,
      );

      await encerrar(tester, ambiente);
    });

    const emailsInvalidos = ['semarroba', 'a@b', '@exemplo.com', 'a b@c.com'];
    for (final email in emailsInvalidos) {
      testWidgets('email inválido é recusado: $email', (tester) async {
        final ambiente = await abrirLogin(tester);

        await preencherLogin(tester, email, '123456');

        expect(find.text('Informe um email válido'), findsOneWidget);

        await encerrar(tester, ambiente);
      });
    }

    const emailsValidos = [
      'nome@exemplo.com',
      'nome.sobrenome@empresa.com.br',
      'nome+escola@gmail.com',
      'contato@clinica.online',
      'contato@terapia.saude',
    ];
    for (final email in emailsValidos) {
      testWidgets('email válido é aceito: $email', (tester) async {
        final ambiente = await abrirLogin(tester);

        await preencherLogin(tester, email, '123456');

        expect(find.text('Informe um email válido'), findsNothing);

        await encerrar(tester, ambiente);
      });
    }
  });

  group('Fluxo de login', () {
    testWidgets('credenciais certas levam à escolha de modo', (tester) async {
      final ambiente = await abrirLogin(tester);

      await preencherLogin(tester, 'a@exemplo.com', '123456');
      await avancar(tester);

      expect(find.byType(ModoPage), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('credenciais erradas mostram aviso e ficam no login', (
      tester,
    ) async {
      final auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null),
      ).on(auth).thenThrow(FirebaseAuthException(code: 'invalid-credential'));
      final ambiente = await abrirLogin(tester, auth: auth);

      await preencherLogin(tester, 'a@exemplo.com', '123456');

      expect(find.text('Email ou senha incorretos.'), findsOneWidget);
      expect(find.byType(LoginPage), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('quem esqueceu a senha tem como recuperá-la', (tester) async {
      final ambiente = await abrirLogin(tester);

      expect(
        find.textContaining(RegExp('esque', caseSensitive: false)),
        findsWidgets,
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('email com espaço no fim, comum no celular, é aceito', (
      tester,
    ) async {
      final ambiente = await abrirLogin(tester);

      await preencherLogin(tester, 'nome@exemplo.com ', '123456');

      expect(find.text('Informe um email válido'), findsNothing);

      await encerrar(tester, ambiente);
    });
  });

  group('Recuperação de senha', () {
    Future<void> abrirDialogo(WidgetTester tester) async {
      await tester.tap(find.text('Esqueci minha senha'));
      await avancar(tester);
    }

    Finder campoDoDialogo() => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );

    testWidgets('o email já digitado vem preenchido', (tester) async {
      final ambiente = await abrirLogin(tester);
      await tester.enterText(campo('Email'), 'nome@exemplo.com');

      await abrirDialogo(tester);

      expect(
        tester.widget<TextField>(campoDoDialogo()).controller?.text,
        'nome@exemplo.com',
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('email inválido não é enviado', (tester) async {
      final ambiente = await abrirLogin(tester);
      await abrirDialogo(tester);

      await tester.enterText(campoDoDialogo(), 'semarroba');
      await tester.tap(find.text('Enviar'));
      await avancar(tester);

      expect(find.text('Informe um email válido'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('envio aceito fecha o diálogo e confirma', (tester) async {
      final ambiente = await abrirLogin(tester);
      await abrirDialogo(tester);

      await tester.enterText(campoDoDialogo(), 'nome@exemplo.com');
      await tester.tap(find.text('Enviar'));
      await avancar(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('enviamos um link'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('falha de rede mantém o diálogo e mostra o erro', (
      tester,
    ) async {
      final auth = MockFirebaseAuth();
      whenCalling(Invocation.method(#sendPasswordResetEmail, null))
          .on(auth)
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final ambiente = await abrirLogin(tester, auth: auth);
      await abrirDialogo(tester);

      await tester.enterText(campoDoDialogo(), 'nome@exemplo.com');
      await tester.tap(find.text('Enviar'));
      await avancar(tester);

      expect(find.text('Sem conexão com a internet.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('cancelar fecha sem confirmar envio', (tester) async {
      final ambiente = await abrirLogin(tester);
      await abrirDialogo(tester);

      await tester.tap(find.text('Cancelar'));
      await avancar(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('enviamos um link'), findsNothing);

      await encerrar(tester, ambiente);
    });

    testWidgets('a opção não aparece na tela de cadastro', (tester) async {
      final ambiente = await abrirLogin(tester);

      await tester.tap(find.text('Ainda não tem conta? Cadastre-se agora.'));
      await avancar(tester);

      expect(find.text('Esqueci minha senha'), findsNothing);

      await encerrar(tester, ambiente);
    });
  });

  group('Fluxo de cadastro', () {
    Future<Ambiente> abrirCadastro(WidgetTester tester) async {
      final ambiente = await abrirLogin(tester);
      await tester.tap(find.text('Ainda não tem conta? Cadastre-se agora.'));
      await avancar(tester);
      return ambiente;
    }

    testWidgets('alternar para cadastro mostra os campos extras', (
      tester,
    ) async {
      final ambiente = await abrirCadastro(tester);

      expect(find.text('Crie sua conta'), findsOneWidget);
      expect(campo('Nome'), findsOneWidget);
      expect(campo('Confirme sua senha'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('senhas diferentes são recusadas', (tester) async {
      final ambiente = await abrirCadastro(tester);

      await tester.enterText(campo('Nome'), 'Pessoa Nova');
      await tester.enterText(campo('Email'), 'nova@exemplo.com');
      await tester.enterText(campo('Senha'), '123456');
      await tester.enterText(campo('Confirme sua senha'), '654321');
      await tester.tap(find.text('Cadastrar'));
      await avancar(tester);

      expect(find.text('As senhas não são iguais'), findsOneWidget);

      await encerrar(tester, ambiente);
    });

    testWidgets('nome curto é recusado', (tester) async {
      final ambiente = await abrirCadastro(tester);

      await tester.enterText(campo('Nome'), 'Jo');
      await tester.tap(find.text('Cadastrar'));
      await avancar(tester);

      expect(
        find.text('Nome deve ter pelo menos 3 caracteres'),
        findsOneWidget,
      );

      await encerrar(tester, ambiente);
    });

    testWidgets('cadastro válido dá boas-vindas e entra no app', (
      tester,
    ) async {
      final ambiente = await abrirCadastro(tester);

      await tester.enterText(campo('Nome'), 'Pessoa Nova');
      await tester.enterText(campo('Email'), 'nova@exemplo.com');
      await tester.enterText(campo('Senha'), '123456');
      await tester.enterText(campo('Confirme sua senha'), '123456');
      await tester.tap(find.text('Cadastrar'));
      await avancar(tester, ms: 200);

      expect(find.textContaining('Conta criada com sucesso'), findsOneWidget);

      await avancar(tester, ms: 1500);
      expect(find.byType(ModoPage), findsOneWidget);

      await encerrar(tester, ambiente);
    });
  });

  group('Avisos e confirmações', () {
    Future<bool?> abrirConfirmacao(WidgetTester tester, String acao) async {
      bool? resposta;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed: () async {
                      resposta = await confirmarAcao(
                        context,
                        titulo: 'Excluir',
                        mensagem: 'Tem certeza?',
                        textoConfirmar: 'Excluir',
                      );
                    },
                    child: const Text('abrir'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await avancar(tester);
      if (acao == 'fora') {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(find.text(acao).last);
      }
      await avancar(tester);
      return resposta;
    }

    testWidgets('confirmar devolve verdadeiro', (tester) async {
      expect(await abrirConfirmacao(tester, 'Excluir'), isTrue);
    });

    testWidgets('cancelar devolve falso', (tester) async {
      expect(await abrirConfirmacao(tester, 'Cancelar'), isFalse);
    });

    testWidgets('tocar fora do diálogo devolve falso', (tester) async {
      expect(await abrirConfirmacao(tester, 'fora'), isFalse);
    });

    testWidgets('resultado do jogo só fecha pelo botão', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => mostrarResultadoJogo(context, acertou: true),
                    child: const Text('abrir'),
                  ),
                ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await avancar(tester);

      await tester.tapAt(const Offset(5, 5));
      await avancar(tester);
      expect(find.text('Muito bem!'), findsOneWidget);

      await tester.tap(find.text('Continuar'));
      await avancar(tester);
      expect(find.text('Muito bem!'), findsNothing);
    });

    testWidgets('aviso novo substitui o anterior', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: Column(
                    children: [
                      TextButton(
                        onPressed: () => mostrarAviso(context, 'primeiro'),
                        child: const Text('a'),
                      ),
                      TextButton(
                        onPressed: () => mostrarAviso(context, 'segundo'),
                        child: const Text('b'),
                      ),
                    ],
                  ),
                ),
          ),
        ),
      );

      await tester.tap(find.text('a'));
      await avancar(tester);
      await tester.tap(find.text('b'));
      await avancar(tester);

      expect(find.text('primeiro'), findsNothing);
      expect(find.text('segundo'), findsOneWidget);
    });
  });
}
