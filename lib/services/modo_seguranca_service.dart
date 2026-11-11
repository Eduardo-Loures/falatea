import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Modo seguro (cadeado): quando ativo, a criança só usa os botões de fala.
/// O estado e o PIN ficam salvos no aparelho, então o bloqueio sobrevive a
/// fechar e reabrir o app.
class ModoSegurancaService extends ChangeNotifier {
  static const _chaveBloqueado = 'modo_seguro_bloqueado';
  static const _chavePin = 'modo_seguro_pin';
  static const _chaveMostrar = 'modo_seguro_mostrar_cadeado';

  bool _bloqueado = false;
  String? _pin;
  bool _mostrarCadeado = true;

  /// Se o cadeado aparece nas barras. Pais e professores podem esconder.
  bool get mostrarCadeado => _mostrarCadeado;
  bool get bloqueado => _bloqueado;
  bool get temPin => _pin != null;

  ModoSegurancaService() {
    _carregar();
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
  }

  /// Desativa o cadeado. Chamado depois de validar o PIN ou a senha da conta.
  Future<void> desbloquear() async {
    _bloqueado = false;
    await _salvar();
    notifyListeners();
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
