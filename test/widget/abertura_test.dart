import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/pages/login_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/pages/splash_page.dart';

import '../helpers/ambiente.dart';

void main() {
  group('Abertura do app', () {
    testWidgets('conta já conectada não pede login de novo', (tester) async {
      final ambiente = await Ambiente.criar(
        perfis: [perfilFicticio('p1', 'Ana')],
      );
      // O usuário precisa estar disponível assim que o serviço é criado
      expect(ambiente.authService.usuario, isNotNull);

      await montar(tester, ambiente, const SplashPage());
      await avancar(tester, ms: 2500);

      expect(find.byType(ModoPage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);

      await encerrar(tester, ambiente);
    });

    testWidgets('sem conta conectada vai para o login', (tester) async {
      final ambiente = await Ambiente.criar(logado: false);

      await montar(tester, ambiente, const SplashPage());
      await avancar(tester, ms: 2500);

      expect(find.byType(LoginPage), findsOneWidget);

      await encerrar(tester, ambiente);
    });
  });
}
