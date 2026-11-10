import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:projeto/services/auth_services.dart';

AuthService servicoComErroNoLogin(String codigo) {
  final auth = MockFirebaseAuth();
  whenCalling(
    Invocation.method(#signInWithEmailAndPassword, null),
  ).on(auth).thenThrow(FirebaseAuthException(code: codigo));
  return AuthService(auth: auth);
}

AuthService servicoComErroNoCadastro(String codigo) {
  final auth = MockFirebaseAuth();
  whenCalling(
    Invocation.method(#createUserWithEmailAndPassword, null),
  ).on(auth).thenThrow(FirebaseAuthException(code: codigo));
  return AuthService(auth: auth);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Login', () {
    test('com sucesso devolve null e preenche o usuário', () async {
      final servico = AuthService(
        auth: MockFirebaseAuth(
          mockUser: MockUser(uid: 'u1', email: 'a@exemplo.com'),
        ),
      );

      final erro = await servico.login(email: 'a@exemplo.com', senha: '123456');

      expect(erro, isNull);
      expect(servico.usuario?.uid, 'u1');
    });

    final mensagens = {
      'user-not-found': 'Email não cadastrado',
      'wrong-password': 'Senha incorreta',
      'invalid-email': 'Email inválido',
      'user-disabled': 'desativada',
      'invalid-credential': 'Email ou senha incorretos',
      'too-many-requests': 'Muitas tentativas',
    };

    mensagens.forEach((codigo, trecho) {
      test('erro $codigo vira mensagem em português', () async {
        final erro = await servicoComErroNoLogin(
          codigo,
        ).login(email: 'a@exemplo.com', senha: '123456');

        expect(erro, contains(trecho));
      });
    });
  });

  group('Cadastro', () {
    test('com sucesso cria o usuário', () async {
      final servico = AuthService(auth: MockFirebaseAuth());

      final erro = await servico.registrar(
        email: 'novo@exemplo.com',
        senha: '123456',
        nome: 'Pessoa Nova',
      );

      expect(erro, isNull);
      expect(servico.usuario, isNotNull);
    });

    final mensagens = {
      'email-already-in-use': 'já está em uso',
      'invalid-email': 'inválido',
      'weak-password': 'muito fraca',
      'operation-not-allowed': 'desabilitado',
    };

    mensagens.forEach((codigo, trecho) {
      test('erro $codigo vira mensagem em português', () async {
        final erro = await servicoComErroNoCadastro(
          codigo,
        ).registrar(email: 'a@exemplo.com', senha: '123456', nome: 'Ana');

        expect(erro, contains(trecho));
      });
    });
  });

  group('Recuperação de senha', () {
    AuthService servicoComErro(String codigo) {
      final auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#sendPasswordResetEmail, null),
      ).on(auth).thenThrow(FirebaseAuthException(code: codigo));
      return AuthService(auth: auth);
    }

    test('envio aceito não devolve erro', () async {
      final servico = AuthService(auth: MockFirebaseAuth());

      expect(await servico.resetarSenha('a@exemplo.com'), isNull);
    });

    test('email sem conta não é revelado', () async {
      final servico = servicoComErro('user-not-found');

      expect(await servico.resetarSenha('a@exemplo.com'), isNull);
    });

    test('email inválido e falta de rede geram mensagem', () async {
      expect(
        await servicoComErro('invalid-email').resetarSenha('a@exemplo.com'),
        contains('inválido'),
      );
      expect(
        await servicoComErro(
          'network-request-failed',
        ).resetarSenha('a@exemplo.com'),
        contains('internet'),
      );
    });
  });

  group('Sessão', () {
    test('estado inicial é atualizado pelo Firebase', () async {
      final servico = AuthService(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'u1', email: 'a@exemplo.com'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(servico.isLoading, isFalse);
      expect(servico.usuario?.uid, 'u1');
    });

    test('logout encerra a sessão', () async {
      final servico = AuthService(
        auth: MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(uid: 'u1', email: 'a@exemplo.com'),
        ),
      );

      await servico.logout();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(servico.usuario, isNull);
    });
  });
}
