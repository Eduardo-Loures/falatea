import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ambiente.dart';
import 'telas.dart';

/// Monta cada tela em vários tamanhos e escalas de fonte e procura estouros de
/// layout (a faixa amarela e preta do Flutter em modo debug).
const aparelhos = <String, Size>{
  'celular pequeno 320x568': Size(320, 568),
  'celular comum 360x640': Size(360, 640),
  'Pixel 5 393x851': Size(393, 851),
  'tablet 800x1280': Size(800, 1280),
  'deitado 640x360': Size(640, 360),
  'Pixel 5 deitado 851x393': Size(851, 393),
};

// 1,3 é o maior valor permitido pelo limite em lib/main.dart
const escalas = [1.0, 1.3];

void registrar(String linha) {
  File('build/medicoes_layout.txt')
    ..createSync(recursive: true)
    ..writeAsStringSync('$linha\n', mode: FileMode.append);
}

void main() {
  setUpAll(() async {
    await carregarFontesReais();
    final arquivo = File('build/medicoes_layout.txt');
    if (arquivo.existsSync()) arquivo.deleteSync();
  });

  for (final tela in telas) {
    aparelhos.forEach((aparelho, tamanho) {
      for (final escala in escalas) {
        testWidgets('${tela.nome} | $aparelho | fonte $escala', (tester) async {
          final erros = <String>[];
          final original = FlutterError.onError;
          FlutterError.onError = (d) => erros.add(d.exceptionAsString());

          // O tamanho dos cartões da rotina depende do número de passos,
          // sorteado ao abrir. Repetir cobre as variações.
          final repeticoes = tela.nome == 'Jogo Rotina' ? 8 : 1;

          try {
            for (var i = 0; i < repeticoes; i++) {
              final ambiente = await Ambiente.criar(
                logado: !tela.deslogado,
                perfis:
                    tela.comPerfil
                        ? [
                          perfilFicticio('p1', 'Ana'),
                          perfilFicticio('p2', 'Maria Eduarda'),
                        ]
                        : const [],
              );
              await avancar(tester);
              await montar(
                tester,
                ambiente,
                KeyedSubtree(key: UniqueKey(), child: tela.widget),
                dp: tamanho,
                escalaTexto: escala,
              );
              await avancar(tester);
              if (tela.depois != null) await tela.depois!(tester);
              await encerrar(tester, ambiente);
            }
          } finally {
            FlutterError.onError = original;
          }

          final estouros =
              erros.where((e) => e.contains('overflowed')).toSet().toList();
          final outros = erros.where((e) => !e.contains('overflowed')).toList();

          final resumo = estouros.map((e) => e.split('\n').first).join(' / ');
          registrar(
            '${tela.nome};$aparelho;$escala;'
            '${estouros.isEmpty ? "OK" : "ESTOURO"};$resumo',
          );

          expect(estouros, isEmpty, reason: resumo);
          expect(outros, isEmpty, reason: outros.join('\n'));
        });
      }
    });
  }
}
