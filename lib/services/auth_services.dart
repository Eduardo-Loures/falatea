import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth;
  User? usuario;
  bool isLoading = true;

  // auth só é informado nos testes
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance {
    // A conta salva no aparelho já está disponível aqui. Sem isto a tela de
    // abertura via "ninguém logado" e pedia login toda vez.
    usuario = _auth.currentUser;
    _authCheck();
  }

  // Monitora mudanças no estado de autenticação
  void _authCheck() {
    _auth.authStateChanges().listen((User? user) {
      usuario = user;
      isLoading = false;
      notifyListeners();
    });
  }

  // MeTODO DE LOGIN (apenas emails que já foram registrados)
  Future<String?> login({required String email, required String senha}) async {
    try {
      // Firebase valida e realiza o login
      await _auth.signInWithEmailAndPassword(email: email, password: senha);

      // Recarrega dados do usuário (necessário para contas antigas)
      await _auth.currentUser?.reload();
      usuario = _auth.currentUser;

      notifyListeners();
      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'Email não cadastrado.\nCrie uma conta primeiro clicando em "Registrar".';
        case 'wrong-password':
          return 'Senha incorreta.\nTente novamente.';
        case 'invalid-email':
          return 'Email inválido.';
        case 'user-disabled':
          return 'Esta conta foi desativada.';
        case 'invalid-credential':
          return 'Email ou senha incorretos.';
        case 'too-many-requests':
          return 'Muitas tentativas de login.';
        default:
          return 'Erro ao fazer login: ${e.message}';
      }
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }

  // MeTODO DE REGISTRO (criar nova conta)
  Future<String?> registrar({
    required String email,
    required String senha,
    required String nome,
  }) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );

      // Atualiza o nome
      await cred.user!.updateDisplayName(nome);
      await _auth.currentUser!.reload();
      usuario = _auth.currentUser;

      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Este email já está em uso.\nTente fazer login.';
        case 'invalid-email':
          return 'O email informado é inválido.';
        case 'weak-password':
          return 'A senha é muito fraca.\nUse pelo menos 6 caracteres.';
        case 'operation-not-allowed':
          return 'Cadastro com email/senha está desabilitado.';
        default:
          return 'Erro ao criar conta: ${e.message}';
      }
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }

  // Metodo auxiliar para verificar se email existe
  Future<bool> emailExiste(String email) async {
    try {
      final methods = await _auth.fetchSignInMethodsForEmail(email);
      return methods.isNotEmpty;
    } catch (e) {
      debugPrint('Erro ao verificar email: $e');
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Confirma a senha antes de uma ação sensível. O Firebase também exige um
  // login recente para excluir a conta.
  Future<String?> reautenticar(String senha) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      return 'Sua sessão expirou. Entre novamente.';
    }

    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: senha),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          return 'Senha incorreta.';
        case 'too-many-requests':
          return 'Muitas tentativas. Tente novamente mais tarde.';
        case 'network-request-failed':
          return 'Sem conexão com a internet.';
        default:
          return 'Não foi possível confirmar a senha: ${e.message}';
      }
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }

  // Exclui o usuário do Firebase. Chame depois de apagar os dados dele.
  Future<String?> excluirUsuario() async {
    try {
      await _auth.currentUser?.delete();
      usuario = null;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return 'Não foi possível excluir a conta: ${e.message ?? e.code}';
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }

  // Resetar senha
  // Não informa se o email tem conta: isso protege quem está cadastrado e
  // funciona com a proteção contra enumeração de emails do Firebase.
  Future<String?> resetarSenha(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return null;
        case 'invalid-email':
          return 'Email inválido.';
        case 'too-many-requests':
          return 'Muitas tentativas. Tente novamente mais tarde.';
        case 'network-request-failed':
          return 'Sem conexão com a internet.';
        default:
          return 'Erro ao enviar email: ${e.message}';
      }
    } catch (e) {
      return 'Erro inesperado: $e';
    }
  }
}
