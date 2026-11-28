import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/pages/ajuda_pictogramas_page.dart';

const abrirSite = 'Abrir o site do ARASAAC';
const falha = 'Não foi possível abrir o navegador. Copie o endereço do site.';

Future<void> tocarEmAbrir(
  WidgetTester tester,
  Future<bool> Function(Uri) abrir,
) async {
  await tester.pumpWidget(
    MaterialApp(home: AjudaPictogramasPage(abrirNoNavegador: abrir)),
  );
  await tester.scrollUntilVisible(find.text(abrirSite), 200);
  await tester.tap(find.text(abrirSite));
  await tester.pump();
}

void main() {
  testWidgets('o botão abre a pesquisa de pictogramas do ARASAAC', (
    tester,
  ) async {
    final abertos = <Uri>[];

    await tocarEmAbrir(tester, (uri) async {
      abertos.add(uri);
      return true;
    });

    expect(abertos, [Uri.parse('https://arasaac.org/pictograms/search')]);
    expect(find.text(falha), findsNothing);
  });

  testWidgets('sem navegador, orienta a copiar o endereço', (tester) async {
    await tocarEmAbrir(tester, (uri) async => throw Exception('sem app'));

    expect(find.text(falha), findsOneWidget);

    // Deixa o aviso terminar antes de encerrar o teste
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
