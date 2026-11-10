import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Lê o código-fonte para achar toda referência a arquivos em assets/.
/// A checagem respeita maiúsculas e minúsculas: o Windows ignora a diferença,
/// mas o Android não, e o erro só apareceria no celular.
Set<String> referenciasNoCodigo() {
  final padrao = RegExp(r'''assets/[\w/.\-]+\.(png|jpg|jpeg|webp)''');
  final referencias = <String>{};

  for (final arquivo in Directory('lib').listSync(recursive: true)) {
    if (arquivo is! File || !arquivo.path.endsWith('.dart')) continue;
    final codigo = arquivo.readAsStringSync();
    referencias.addAll(padrao.allMatches(codigo).map((m) => m.group(0)!));
  }

  // Passos da rotina montam o caminho em tempo de execução
  final rotina = File('lib/games/rotina_game.dart').readAsStringSync();
  referencias.addAll(
    RegExp(
      r"'imagem': '([\w]+)'",
    ).allMatches(rotina).map((m) => 'assets/jogos/rotina/${m.group(1)}.png'),
  );

  return referencias;
}

bool existeComGrafiaExata(String caminho) {
  final barra = caminho.lastIndexOf('/');
  final pasta = Directory(caminho.substring(0, barra));
  if (!pasta.existsSync()) return false;

  final nome = caminho.substring(barra + 1);
  return pasta.listSync().map((e) => e.uri.pathSegments.last).contains(nome);
}

void main() {
  final referencias = referenciasNoCodigo();

  test('o código referencia imagens (a varredura está funcionando)', () {
    expect(referencias.length, greaterThan(50));
  });

  test('toda imagem usada existe, com a grafia exata do nome', () {
    final faltando =
        referencias.where((r) => !existeComGrafiaExata(r)).toList();

    expect(faltando, isEmpty, reason: 'Imagens ausentes: $faltando');
  });

  test('toda pasta de imagem usada está declarada no pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final pastas = referencias.map(
      (r) => r.substring(0, r.lastIndexOf('/') + 1),
    );

    final naoDeclaradas =
        pastas.toSet().where((p) => !pubspec.contains('- $p')).toList();

    expect(naoDeclaradas, isEmpty, reason: 'Fora do pubspec: $naoDeclaradas');
  });

  test('todo arquivo de imagem nas pastas de assets é usado pelo app', () {
    final arquivos =
        Directory('assets')
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => f.path.replaceAll(r'\', '/'))
            .where((p) => RegExp(r'\.(png|jpg|jpeg|webp)$').hasMatch(p))
            .toSet();

    final naoUsados = arquivos.difference(referencias).toList()..sort();

    expect(naoUsados, isEmpty, reason: 'Sem uso no código: $naoUsados');
  });

  test('o código não cria IconData em tempo de execução', () {
    // IconData dinâmico faz "flutter build apk --release" falhar
    final comProblema =
        Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .where(
              (f) => RegExp(r'\bIconData\(').hasMatch(f.readAsStringSync()),
            )
            .map((f) => f.path)
            .toList();

    expect(comProblema, isEmpty, reason: 'IconData dinâmico em: $comProblema');
  });

  test('toda fonte empacotada no pubspec.yaml é usada pelo app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final familias = RegExp(
      r'- family: (\S+)',
    ).allMatches(pubspec).map((m) => m.group(1)!);

    final codigo =
        Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .map((f) => f.readAsStringSync())
            .join();

    final naoUsadas = familias.where((f) => !codigo.contains(f)).toList();

    expect(naoUsadas, isEmpty, reason: 'Fontes sem uso: $naoUsadas');
  });
}
