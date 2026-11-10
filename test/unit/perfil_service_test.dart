import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/ambiente.dart';

Future<void> aguardar() =>
    Future<void>.delayed(const Duration(milliseconds: 150));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebaseFirestore db;
  late MockFirebaseAuth auth;
  late PerfilService servico;

  CollectionReference<Map<String, dynamic>> perfisDe(String uid) =>
      db.collection('usuarios').doc(uid).collection('perfis');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = FakeFirebaseFirestore();
    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: usuarioTeste, email: 'teste@exemplo.com'),
    );
    servico = PerfilService(auth: auth, db: db);
    await aguardar();
  });

  group('Perfis', () {
    test('primeiro perfil criado vira o ativo', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));

      expect(servico.perfilAtivo?.id, 'p1');
      expect(servico.temPerfis, isTrue);
      final usuario = await db.collection('usuarios').doc(usuarioTeste).get();
      expect(usuario.data()?['perfilAtivoId'], 'p1');
    });

    test('segundo perfil não troca o perfil ativo', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      await servico.criarPerfil(perfilFicticio('p2', 'Bia'));

      expect(servico.perfilAtivo?.id, 'p1');
      expect(servico.quantidadePerfis, 2);
    });

    test('atualizar grava no banco e na memória', () async {
      final perfil = perfilFicticio('p1', 'Ana');
      await servico.criarPerfil(perfil);

      await servico.atualizarPerfil(perfil.copyWith(nome: 'Ana Clara'));

      expect(servico.perfilAtivo?.nome, 'Ana Clara');
      final doc = await perfisDe(usuarioTeste).doc('p1').get();
      expect(doc.data()?['nome'], 'Ana Clara');
    });

    test('selecionar troca o ativo e persiste', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      await servico.criarPerfil(perfilFicticio('p2', 'Bia'));

      await servico.selecionarPerfil('p2');

      expect(servico.perfilAtivo?.id, 'p2');
      final usuario = await db.collection('usuarios').doc(usuarioTeste).get();
      expect(usuario.data()?['perfilAtivoId'], 'p2');
    });

    test('selecionar perfil inexistente lança erro', () async {
      await expectLater(
        servico.selecionarPerfil('nao-existe'),
        throwsException,
      );
    });

    test('excluir o ativo promove outro perfil', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      await servico.criarPerfil(perfilFicticio('p2', 'Bia'));

      await servico.excluirPerfil('p1');

      expect(servico.perfilAtivo?.id, 'p2');
      expect((await perfisDe(usuarioTeste).doc('p1').get()).exists, isFalse);
    });

    test('excluir o último perfil deixa o app sem perfil ativo', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));

      await servico.excluirPerfil('p1');

      expect(servico.perfilAtivo, isNull);
      expect(servico.temPerfis, isFalse);
    });

    test('excluir perfil também apaga suas categorias e botões', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      await servico.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});

      await servico.excluirPerfil('p1');

      final categorias =
          await perfisDe(usuarioTeste).doc('p1').collection('categorias').get();
      expect(categorias.docs, isEmpty);
    });

    test('perfilAtivoId inválido cai no primeiro perfil', () async {
      await perfisDe(
        usuarioTeste,
      ).doc('p1').set(perfilFicticio('p1', 'Ana').toJson());
      await db.collection('usuarios').doc(usuarioTeste).set({
        'perfilAtivoId': 'apagado',
      });

      await servico.carregarDadosUsuario();

      expect(servico.perfilAtivo?.id, 'p1');
    });

    test('perfis são carregados por ordem de criação', () async {
      await perfisDe(usuarioTeste)
          .doc('b')
          .set(
            perfilFicticio('b', 'Novo', criadoEm: DateTime(2026, 5)).toJson(),
          );
      await perfisDe(usuarioTeste)
          .doc('a')
          .set(
            perfilFicticio('a', 'Antigo', criadoEm: DateTime(2026, 1)).toJson(),
          );

      await servico.carregarDadosUsuario();

      expect(servico.perfis.map((p) => p.id), ['a', 'b']);
    });
  });

  group('Botões e categorias', () {
    setUp(() async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
    });

    test('botões personalizados voltam iguais após recarregar', () async {
      final botao = BotaoAAC('pizza', Icons.star, Colors.purple);

      await servico.salvarBotoesPerfilAtivo({
        'Objetos': [botao],
      });
      final carregados = await servico.getBotoesPerfilAtivoAsync();

      expect(carregados['Objetos']?.single.label, 'pizza');
      expect(carregados['Objetos']?.single.isFixo, isFalse);
    });

    test('salvar mapa vazio zera os botões e mantém a cor', () async {
      await servico.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});
      await servico.salvarBotoesPerfilAtivo({
        'Comida': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });

      await servico.salvarBotoesPerfilAtivo({});

      expect(await servico.getBotoesPerfilAtivoAsync(), isEmpty);
      final cores = await servico.carregarCategoriasPerfilAtivo();
      expect(cores['Comida']?.toARGB32(), Colors.purple.toARGB32());
    });

    test('salvar botões preserva a cor da categoria', () async {
      await servico.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});

      await servico.salvarBotoesPerfilAtivo({
        'Comida': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });

      final cores = await servico.carregarCategoriasPerfilAtivo();
      expect(cores['Comida']?.toARGB32(), Colors.purple.toARGB32());
    });

    test('excluir categoria remove a cor e os botões', () async {
      await servico.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});
      await servico.salvarBotoesPerfilAtivo({
        'Comida': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });

      await servico.excluirCategoria('Comida');

      expect(await servico.carregarCategoriasPerfilAtivo(), isEmpty);
      expect(await servico.getBotoesPerfilAtivoAsync(), isEmpty);
      expect(servico.categoriasSalvas.containsKey('Comida'), isFalse);
    });

    test('botões de um perfil não aparecem em outro', () async {
      await servico.salvarBotoesPerfilAtivo({
        'Objetos': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });
      await servico.criarPerfil(perfilFicticio('p2', 'Bia'));

      await servico.selecionarPerfil('p2');

      expect(await servico.getBotoesPerfilAtivoAsync(), isEmpty);

      await servico.selecionarPerfil('p1');
      expect(await servico.getBotoesPerfilAtivoAsync(), contains('Objetos'));
    });

    test('sem perfil ativo, salvar botões não grava nada', () async {
      await servico.excluirPerfil('p1');

      await servico.salvarBotoesPerfilAtivo({
        'Objetos': [BotaoAAC('pizza', Icons.star, Colors.purple)],
      });

      expect(await servico.getBotoesPerfilAtivoAsync(), isEmpty);
    });
  });

  group('Conta do usuário', () {
    test('dados de outra conta não são carregados', () async {
      await perfisDe(
        'outra-conta',
      ).doc('x').set(perfilFicticio('x', 'De Outra Pessoa').toJson());

      await servico.carregarDadosUsuario();

      expect(servico.perfis, isEmpty);
    });

    test('sair limpa a memória, mas mantém os dados no banco', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));

      await auth.signOut();
      await aguardar();

      expect(servico.perfis, isEmpty);
      expect(servico.perfilAtivo, isNull);
      expect((await perfisDe(usuarioTeste).doc('p1').get()).exists, isTrue);
    });

    test('deslogado, criar perfil não grava nada', () async {
      await auth.signOut();
      await aguardar();

      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));

      expect(servico.perfis, isEmpty);
      expect((await perfisDe(usuarioTeste).get()).docs, isEmpty);
    });

    test('apagar todos os dados remove perfis e o usuário', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));

      await servico.deletarTodosDadosUsuario();

      expect(servico.perfis, isEmpty);
      expect((await perfisDe(usuarioTeste).get()).docs, isEmpty);
      final usuario = await db.collection('usuarios').doc(usuarioTeste).get();
      expect(usuario.exists, isFalse);
    });
  });

  group('Exclusão completa dos dados', () {
    test('apaga perfis que não estavam carregados na memória', () async {
      await perfisDe(
        usuarioTeste,
      ).doc('fora').set(perfilFicticio('fora', 'Fora da Memória').toJson());

      await servico.deletarTodosDadosUsuario();

      expect((await perfisDe(usuarioTeste).get()).docs, isEmpty);
    });

    test('apaga as categorias e os botões dos perfis', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      await servico.salvarCategoriasPerfilAtivo({'Comida': Colors.purple});

      await servico.deletarTodosDadosUsuario();

      final categorias =
          await perfisDe(usuarioTeste).doc('p1').collection('categorias').get();
      expect(categorias.docs, isEmpty);
    });

    test('remove dados antigos do aparelho e mantém as preferências', () async {
      await servico.criarPerfil(perfilFicticio('p1', 'Ana'));
      SharedPreferences.setMockInitialValues({
        'perfis_user_$usuarioTeste': '[]',
        'categorias_p1': '{}',
        'modo_daltonismo': true,
      });

      await servico.deletarTodosDadosUsuario();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {'modo_daltonismo'});
    });

    test('não mexe nos dados de outra conta', () async {
      await perfisDe(
        'outra-conta',
      ).doc('x').set(perfilFicticio('x', 'De Outra Pessoa').toJson());

      await servico.deletarTodosDadosUsuario();

      expect((await perfisDe('outra-conta').get()).docs, hasLength(1));
    });
  });

  group('Nome de categoria', () {
    test('nomes comuns são aceitos', () {
      for (final nome in ['Comida', 'Comida e Bebida', 'Lição 1', 'a.b']) {
        expect(PerfilService.erroNoNomeCategoria(nome), isNull, reason: nome);
      }
    });

    test('nomes que o Firestore não aceita são recusados', () {
      for (final nome in ['Comida/Bebida', '/', '.', '..', '__x__']) {
        expect(
          PerfilService.erroNoNomeCategoria(nome),
          isNotNull,
          reason: nome,
        );
      }
    });
  });

  group('Migração de dados locais antigos', () {
    PerfilService iniciarCom(Map<String, Object> prefs) {
      SharedPreferences.setMockInitialValues(prefs);
      db = FakeFirebaseFirestore();
      return PerfilService(auth: auth, db: db);
    }

    test('perfis, categorias e botões locais vão para o banco', () async {
      final perfil = perfilFicticio('local', 'Local');
      final botao = BotaoAAC('pizza', Icons.star, Colors.purple);

      final migrado = iniciarCom({
        'perfis_user_$usuarioTeste': jsonEncode([perfil.toJson()]),
        'categorias_local': jsonEncode({'Comida': 0xFF9C27B0}),
        'botoes_perfil_local_user_$usuarioTeste': jsonEncode({
          'Comida': [botao.toJson()],
        }),
        'perfil_ativo_user_$usuarioTeste': 'local',
      });
      // Espera explícita: um tempo fixo falha com a máquina sobrecarregada
      await aguardar();
      await migrado.carregarDadosUsuario();

      expect(migrado.perfilAtivo?.id, 'local');
      expect(migrado.botoesSalvos['Comida']?.single.label, 'pizza');
      expect(migrado.categoriasSalvas['Comida']?.toARGB32(), 0xFF9C27B0);
    });

    test('migração roda uma vez e não sobrescreve dados novos', () async {
      final perfil = perfilFicticio('local', 'Nome Antigo');
      final migrado = iniciarCom({
        'perfis_user_$usuarioTeste': jsonEncode([perfil.toJson()]),
      });
      await aguardar();
      await migrado.carregarDadosUsuario();

      await migrado.atualizarPerfil(perfil.copyWith(nome: 'Nome Novo'));
      await migrado.carregarDadosUsuario();

      expect(migrado.perfilAtivo?.nome, 'Nome Novo');
    });

    test('dados locais corrompidos não impedem o app de abrir', () async {
      final migrado = iniciarCom({
        'perfis_user_$usuarioTeste': '{isso nao e json',
      });
      await aguardar();

      expect(migrado.perfis, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('migrado_firestore_user_$usuarioTeste'), isNull);
    });
  });
}
