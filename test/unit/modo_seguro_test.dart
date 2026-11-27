import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> aguardar() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pedidos = <String>[];
  final mensageiro =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    pedidos.clear();
    mensageiro.setMockMethodCallHandler(ModoSegurancaService.canalFixarTela, (
      chamada,
    ) async {
      pedidos.add(chamada.method);
      return null;
    });
  });
  tearDown(
    () => mensageiro.setMockMethodCallHandler(
      ModoSegurancaService.canalFixarTela,
      null,
    ),
  );

  test('o cadeado fixa o app na tela e o solta ao desativar', () async {
    SharedPreferences.setMockInitialValues({});
    final modo = ModoSegurancaService();
    await aguardar();
    expect(pedidos, isEmpty);

    await modo.definirPin('1234');
    await modo.bloquear();
    await modo.desbloquear();

    expect(pedidos, ['fixar', 'soltar']);
    modo.dispose();
  });

  test('reabrir o app travado fixa a tela de novo', () async {
    SharedPreferences.setMockInitialValues({
      'modo_seguro_bloqueado': true,
      'modo_seguro_pin': '1234',
    });
    final modo = ModoSegurancaService();
    await aguardar();

    expect(pedidos, ['fixar']);
    modo.dispose();
  });
}
