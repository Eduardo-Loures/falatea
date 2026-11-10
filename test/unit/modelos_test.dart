import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/models/perfil_model.dart';
import 'package:projeto/utils/icones_app.dart';

void main() {
  group('BotaoAAC', () {
    test('ida e volta em JSON preserva botão com imagem', () {
      final botao = BotaoAAC(
        'água',
        null,
        const Color(0xFF009688),
        imagePath: 'assets/imagens/agua.png',
        isFixo: true,
      );

      expect(BotaoAAC.fromJson(botao.toJson()), botao);
    });

    test('ida e volta em JSON preserva botão com ícone', () {
      final botao = BotaoAAC('casa', Icons.home, Colors.purple);
      final copia = BotaoAAC.fromJson(botao.toJson());

      expect(copia.icon?.codePoint, Icons.home.codePoint);
      expect(copia.imagePath, isNull);
      expect(copia.color.toARGB32(), Colors.purple.toARGB32());
    });

    test('acentos e caracteres especiais do rótulo são preservados', () {
      const rotulo = 'maçã, pão & ação!';
      final botao = BotaoAAC(rotulo, Icons.star, Colors.red);

      expect(BotaoAAC.fromJson(botao.toJson()).label, rotulo);
    });

    test('JSON antigo sem isFixo vira botão personalizado', () {
      final botao = BotaoAAC.fromJson({
        'label': 'bola',
        'colorValue': 0xFF00FF00,
      });

      expect(botao.isFixo, isFalse);
    });

    test('copyWith altera só o campo pedido', () {
      final original = BotaoAAC('eu', null, Colors.blue, isFixo: true);
      final copia = original.copyWith(color: Colors.red);

      expect(copia.color, Colors.red);
      expect(copia.label, 'eu');
      expect(copia.isFixo, isTrue);
      expect(original.color, Colors.blue);
    });

    test('igualdade considera os campos e é coerente com hashCode', () {
      final a = BotaoAAC('eu', null, Colors.blue);
      final b = BotaoAAC('eu', null, Colors.blue);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == BotaoAAC('você', null, Colors.blue), isFalse);
    });
  });

  group('Ícones salvos', () {
    test('todo ícone de botão oferecido volta igual do banco', () {
      for (final icone in IconesApp.botoes.values) {
        final botao = BotaoAAC('x', icone, Colors.red);
        expect(BotaoAAC.fromJson(botao.toJson()).icon, icone);
      }
    });

    test('todo ícone de perfil oferecido volta igual do banco', () {
      for (final icone in IconesApp.perfis) {
        final perfil = Perfil(
          id: 'p',
          nome: 'A',
          cor: Colors.red,
          icone: icone,
        );
        expect(Perfil.fromJson(perfil.toJson()).icone, icone);
      }
    });

    test('código desconhecido cai em um ícone padrão, sem erro', () {
      final botao = BotaoAAC.fromJson({
        'label': 'antigo',
        'iconCodePoint': 1,
        'colorValue': 0xFF00FF00,
      });

      expect(botao.icon, Icons.star);
    });
  });

  group('Perfil', () {
    final data = DateTime(2026, 3, 15, 10, 30);

    test('ida e volta em JSON preserva todos os campos', () {
      final perfil = Perfil(
        id: 'p1',
        nome: 'Ana',
        foto: 'https://exemplo.com/a.png',
        cor: Colors.orange,
        icone: Icons.face,
        dataCriacao: data,
      );

      final copia = Perfil.fromJson(perfil.toJson());

      expect(copia.id, 'p1');
      expect(copia.nome, 'Ana');
      expect(copia.foto, 'https://exemplo.com/a.png');
      expect(copia.cor.toARGB32(), Colors.orange.toARGB32());
      expect(copia.icone.codePoint, Icons.face.codePoint);
      expect(copia.dataCriacao, data);
    });

    test('foto é opcional', () {
      final perfil = Perfil(
        id: 'p1',
        nome: 'Ana',
        cor: Colors.blue,
        icone: Icons.person,
      );

      expect(Perfil.fromJson(perfil.toJson()).foto, isNull);
    });

    test('data de criação é preenchida automaticamente', () {
      final antes = DateTime.now();
      final perfil = Perfil(
        id: 'p1',
        nome: 'Ana',
        cor: Colors.blue,
        icone: Icons.person,
      );

      expect(perfil.dataCriacao.isBefore(antes), isFalse);
    });

    test('igualdade é definida pelo id', () {
      final a = Perfil(id: 'x', nome: 'A', cor: Colors.red, icone: Icons.face);
      final b = a.copyWith(nome: 'B');

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(b.nome, 'B');
    });
  });
}
