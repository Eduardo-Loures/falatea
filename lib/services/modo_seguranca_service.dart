import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Modo seguro (cadeado): quando ativo, a criança só usa os botões de fala.
/// O estado e o PIN ficam salvos no aparelho, então o bloqueio sobrevive a
/// fechar e reabrir o app.
class ModoSegurancaService extends ChangeNotifier {
  static const _chaveBloqueado = 'modo_seguro_bloqueado';
  static const _chavePin = 'modo_seguro_pin';
  static const _chaveMostrar = 'modo_seguro_mostrar_cadeado';

  /// Ponte com o Android (MainActivity) para fixar o app na tela.
  static const canalFixarTela = MethodChannel('falatea/fixar_tela');

  AppLifecycleListener? _cicloDeVida;

  bool _bloqueado = false;
  String? _pin;
  bool _mostrarCadeado = true;

  /// Se o cadeado aparece nas barras. Pais e professores podem esconder.
  bool get mostrarCadeado => _mostrarCadeado;
  bool get bloqueado => _bloqueado;
  bool get temPin => _pin != null;

  ModoSegurancaService() {
    // Se a fixação for desfeita pelo gesto do sistema, volta a fixar quando
    // o app reaparece. Não usa onResume: fechar o aviso do Android também
    // "retoma" o app, e recusar o aviso o faria abrir sem parar.
    _cicloDeVida = AppLifecycleListener(
      onShow: () {
        if (_bloqueado) _fixarTela(true);
      },
    );
    _carregar();
  }

  @override
  void dispose() {
    _cicloDeVida?.dispose();
    super.dispose();
  }

  /// Fixa (ou solta) o app na tela, impedindo a saída para outros apps.
  /// Em aparelhos sem esse recurso o cadeado continua valendo dentro do app.
  Future<void> _fixarTela(bool fixar) async {
    try {
      await canalFixarTela.invokeMethod(fixar ? 'fixar' : 'soltar');
    } on MissingPluginException {
      debugPrint('Fixação de tela indisponível nesta plataforma');
    } on PlatformException catch (e) {
      debugPrint('Erro ao fixar a tela: ${e.message}');
    }
  }

  Future<void> _carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _pin = prefs.getString(_chavePin);
      _mostrarCadeado = prefs.getBool(_chaveMostrar) ?? true;
      _bloqueado = (prefs.getBool(_chaveBloqueado) ?? false) && _pin != null;
    } catch (e) {
      debugPrint('Erro ao carregar modo seguro: $e');
    }
    notifyListeners();
    if (_bloqueado) await _fixarTela(true);
  }

  static bool pinValido(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  bool pinCorreto(String pin) => _pin != null && pin == _pin;

  Future<void> definirPin(String pin) async {
    if (!pinValido(pin)) return;
    _pin = pin;
    await _salvar();
    notifyListeners();
  }

  /// Ativa o cadeado. Exige PIN já definido.
  Future<void> bloquear() async {
    if (_pin == null) return;
    _bloqueado = true;
    await _salvar();
    notifyListeners();
    await _fixarTela(true);
  }

  /// Desativa o cadeado. Chamado depois de validar o PIN ou a senha da conta.
  Future<void> desbloquear() async {
    _bloqueado = false;
    await _salvar();
    notifyListeners();
    await _fixarTela(false);
  }

  Future<void> definirMostrarCadeado(bool mostrar) async {
    _mostrarCadeado = mostrar;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_chaveMostrar, mostrar);
    } catch (e) {
      debugPrint('Erro ao salvar preferência do cadeado: $e');
    }
  }

  Future<void> _salvar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_chaveBloqueado, _bloqueado);
      if (_pin != null) await prefs.setString(_chavePin, _pin!);
    } catch (e) {
      debugPrint('Erro ao salvar modo seguro: $e');
    }
  }
}
