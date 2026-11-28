import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;

class TtsService extends ChangeNotifier {
  // Opções de velocidade e tom (0.5 = velocidade normal do sistema)
  static const Map<String, double> velocidades = {
    'Devagar': 0.38,
    'Normal': 0.5,
    'Rápida': 0.62,
  };

  static const Map<String, double> tons = {
    'Grave': 0.85,
    'Normal': 1.0,
    'Agudo': 1.15,
  };

  final FlutterTts _tts = FlutterTts();

  bool _vozFeminina = true;
  double _velocidadeFala = 0.5;
  double _tomVoz = 1.0;
  double _volume = 1.0;
  bool _isInitialized = false;
  late Future<void> _inicializacao;

  // Texto que está sendo falado agora e número do pedido mais recente
  String? _falando;
  int _pedido = 0;

  /// Máximo de textos esperando a vez de ser falados
  static const limiteFila = 4;
  final Queue<String> _fila = Queue<String>();

  bool get vozFeminina => _vozFeminina;

  double get velocidadeFala => _velocidadeFala;

  double get tomVoz => _tomVoz;

  double get volume => _volume;

  FlutterTts get tts => _tts;

  TtsService() {
    _inicializacao = _inicializar();
  }

  Future<void> _inicializar() async {
    try {
      debugPrint('🔊 Inicializando TTS...');

      if (Platform.isAndroid) {
        await _tts.setSharedInstance(true);
        await _tts.awaitSpeakCompletion(true);
      }

      // Verifica se pt-BR está disponível
      final isAvailable = await _tts.isLanguageAvailable('pt-BR');

      if (isAvailable) {
        await _tts.setLanguage('pt-BR');
        debugPrint('✅ pt-BR disponível');
      } else {
        debugPrint('⚠️ pt-BR não disponível');
        await _tts.setLanguage('pt-BR'); // Tenta configurar mesmo assim
      }

      await _carregarConfiguracoes();
      await _aplicarConfiguracoes();

      _tts.setStartHandler(() {
        debugPrint('🔊 Iniciando fala');
      });

      _tts.setCompletionHandler(() {
        debugPrint('✅ Fala concluída');
      });

      _tts.setErrorHandler((msg) {
        debugPrint('❌ Erro TTS: $msg');
        // Em caso de erro o Android não encerra o speak: libera a palavra
        _falando = null;
      });

      _isInitialized = true;
      debugPrint('✅ TTS inicializado');

      // Se ninguém pediu uma fala ainda, deixa a voz pronta para a primeira
      if (Platform.isAndroid && _pedido == 0) _aquecerVoz();
    } catch (e) {
      debugPrint('❌ Erro ao inicializar TTS: $e');
      _isInitialized = false;
    }
  }

  // A primeira síntese é a mais lenta: faz uma sem som já na abertura. Os
  // pedidos vão sem esperar, em ordem, para um toque não ficar no meio deles.
  void _aquecerVoz() {
    _tts.setVolume(0).ignore();
    _tts.speak('a').ignore();
    _tts.setVolume(_volume).ignore();
  }

  Future<void> _carregarConfiguracoes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _vozFeminina = prefs.getBool('tts_voz_feminina') ?? true;
      _velocidadeFala = _maisProximo(
        prefs.getDouble('tts_velocidade') ?? 0.5,
        velocidades.values,
      );
      _tomVoz = _maisProximo(prefs.getDouble('tts_tom') ?? 1.0, tons.values);
      _volume = prefs.getDouble('tts_volume') ?? 1.0;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erro ao carregar config: $e');
    }
  }

  // Ajusta valores salvos por versões antigas (sliders) para a opção mais próxima
  double _maisProximo(double valor, Iterable<double> opcoes) {
    return opcoes.reduce(
      (a, b) => (valor - a).abs() <= (valor - b).abs() ? a : b,
    );
  }

  Future<void> _salvarConfiguracoes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('tts_voz_feminina', _vozFeminina);
      await prefs.setDouble('tts_velocidade', _velocidadeFala);
      await prefs.setDouble('tts_tom', _tomVoz);
      await prefs.setDouble('tts_volume', _volume);
      debugPrint('✅ Configurações salvas');
    } catch (e) {
      debugPrint('❌ Erro ao salvar config: $e');
    }
  }

  Future<void> _aplicarConfiguracoes() async {
    try {
      await _tts.setLanguage('pt-BR');
      await _tts.setSpeechRate(_velocidadeFala);
      await _tts.setVolume(_volume);

      await _tts.setPitch(_tomVoz);

      // Prefere a voz instalada no aparelho, que responde sem depender da
      // internet; a voz de rede fica como reserva
      final nomeBase = _vozFeminina ? 'pt-br-x-pte' : 'pt-br-x-ptd';
      bool vozDefinida = false;

      try {
        if (await _vozInstalada('$nomeBase-local')) {
          vozDefinida = await _definirVoz('$nomeBase-local');
        }
        if (!vozDefinida) {
          vozDefinida = await _definirVoz('$nomeBase-network');
        }
      } catch (e) {
        debugPrint('⚠️ Vozes preferidas não disponíveis: $e');
        vozDefinida = false;
      }

      // FALLBACK: sem as vozes preferidas, procura outra voz em português
      if (!vozDefinida) {
        try {
          final voices = await _tts.getVoices;
          if (voices != null && voices.isNotEmpty) {
            debugPrint('📋 Procurando vozes offline...');

            // Procura vozes PT (qualquer uma disponível)
            final ptVoices =
                voices.where((v) {
                  final locale = v['locale']?.toString().toLowerCase() ?? '';
                  return locale.startsWith('pt');
                }).toList();

            if (ptVoices.isNotEmpty) {
              debugPrint('✅ ${ptVoices.length} vozes PT encontradas');

              // Tenta filtrar por gênero
              final filteredVoices =
                  ptVoices.where((v) {
                    final name = v['name']?.toString().toLowerCase() ?? '';
                    if (_vozFeminina) {
                      return name.contains('female') ||
                          name.contains('pte') ||
                          name.contains('f0');
                    } else {
                      // "female" contém "male", por isso a exclusão explícita
                      return !name.contains('female') &&
                          (name.contains('male') ||
                              name.contains('ptd') ||
                              name.contains('m0'));
                    }
                  }).toList();

              if (filteredVoices.isNotEmpty) {
                await _tts.setVoice({
                  'name': filteredVoices.first['name'],
                  'locale': filteredVoices.first['locale'],
                });
                debugPrint(
                  '✅ Voz ${_vozFeminina ? "feminina" : "masculina"} offline: ${filteredVoices.first['name']}',
                );
              } else {
                // Usa primeira voz PT disponível
                await _tts.setVoice({
                  'name': ptVoices.first['name'],
                  'locale': ptVoices.first['locale'],
                });
                debugPrint('✅ Voz PT padrão: ${ptVoices.first['name']}');
              }
            } else {
              debugPrint('⚠️ Nenhuma voz PT, usando padrão do sistema');
            }
          }
        } catch (e) {
          debugPrint('⚠️ Erro ao buscar vozes offline: $e');
        }
      }

      debugPrint(
        '✅ Config aplicadas → Voz: ${_vozFeminina ? "Feminina" : "Masculina"}',
      );
    } catch (e) {
      debugPrint('❌ Erro ao aplicar config: $e');
    }
  }

  // O Android lista também vozes que ainda não foram baixadas
  Future<bool> _vozInstalada(String nome) async {
    final voices = await _tts.getVoices;
    if (voices == null) return false;
    return voices.any(
      (v) =>
          v['name'] == nome &&
          !(v['features']?.toString().contains('notInstalled') ?? false),
    );
  }

  // O plugin devolve 1 se trocou a voz e 0 se ela não existe no aparelho
  Future<bool> _definirVoz(String nome) async {
    final resultado = await _tts.setVoice({'name': nome, 'locale': 'pt-BR'});
    if (resultado == 1) debugPrint('✅ Voz definida: $nome');
    return resultado == 1;
  }

  Future<void> alternarVoz() async {
    _vozFeminina = !_vozFeminina;
    await _aplicarConfiguracoes();
    await _salvarConfiguracoes();
    notifyListeners();
  }

  Future<void> setVelocidade(double velocidade) async {
    _velocidadeFala = _maisProximo(velocidade, velocidades.values);
    notifyListeners();
    await _tts.setSpeechRate(_velocidadeFala);
    await _salvarConfiguracoes();
  }

  Future<void> setTom(double tom) async {
    _tomVoz = _maisProximo(tom, tons.values);
    notifyListeners();
    await _tts.setPitch(_tomVoz);
    await _salvarConfiguracoes();
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _tts.setVolume(_volume);
    await _salvarConfiguracoes();
    notifyListeners();
  }

  /// Se este texto ainda está sendo falado.
  bool estaFalando(String texto) => _falando == texto;

  /// Fala o texto depois dos que já foram pedidos, sem cortar nenhum.
  /// Devolve false se ele foi ignorado: repetição seguida do mesmo texto
  /// (para não virar "comer comer comer") ou fila cheia.
  bool enfileirar(String texto) {
    if (texto.trim().isEmpty) return false;
    if (_falando == null) {
      falar(texto);
      return true;
    }
    final ultimo = _fila.isEmpty ? _falando : _fila.last;
    if (texto == ultimo || _fila.length >= limiteFila) return false;
    _fila.add(texto);
    return true;
  }

  /// Fala o texto agora, interrompendo o anterior e esvaziando a fila.
  /// Pedidos do mesmo texto feitos antes de a fala terminar são ignorados,
  /// para toques repetidos não recomeçarem a palavra ("co-co-co-comer").
  Future<void> falar(String texto) async {
    if (!estaFalando(texto)) _fila.clear();
    await _falarAgora(texto);
  }

  Future<void> _falarAgora(String texto) async {
    if (texto.trim().isEmpty) {
      debugPrint('⚠️ Texto vazio');
      return;
    }
    if (estaFalando(texto)) return;

    final pedido = ++_pedido;
    _falando = texto;

    try {
      // Aproveita a preparação em andamento; só repete se ela tiver falhado
      await _inicializacao;
      if (!_isInitialized) {
        debugPrint('⚠️ Reinicializando TTS...');
        _inicializacao = _inicializar();
        await _inicializacao;
      }

      await _tts.stop();
      // Outro texto foi pedido enquanto este esperava
      if (pedido != _pedido) return;
      debugPrint('🔊 Falando: "$texto"');

      // No Android, só retorna quando a fala termina ou é interrompida. O
      // limite de tempo evita que a palavra fique travada se o aviso falhar.
      final result = await _tts
          .speak(texto)
          .timeout(Duration(milliseconds: 5000 + texto.length * 150));

      if (result == 1) {
        debugPrint('✅ Fala concluída');
      } else {
        debugPrint('⚠️ Código: $result');
      }
    } on TimeoutException {
      debugPrint('⚠️ A voz não avisou o fim da fala');
    } catch (e) {
      debugPrint('❌ Erro ao falar: $e');
      _isInitialized = false;
      _inicializacao = _inicializar();
      await _inicializacao;
    } finally {
      // Se ninguém interrompeu esta fala, passa para a próxima da fila
      if (pedido == _pedido) {
        _falando = null;
        if (_fila.isNotEmpty) unawaited(_falarAgora(_fila.removeFirst()));
      }
    }
  }

  /// Interrompe a fala atual e descarta as que estavam esperando.
  Future<void> parar() async {
    _fila.clear();
    _pedido++;
    _falando = null;
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('❌ Erro ao parar: $e');
    }
  }

  Future<void> testarVoz() async {
    String textoTeste =
        _vozFeminina
            ? "Olá! Esta é a voz feminina do FalaTEA."
            : "Olá! Esta é a voz masculina do FalaTEA.";
    await _aplicarConfiguracoes();
    await falar(textoTeste);
  }

  Future<void> resetarConfiguracoes() async {
    _vozFeminina = true;
    _velocidadeFala = 0.5;
    _tomVoz = 1.0;
    _volume = 1.0;
    await _aplicarConfiguracoes();
    await _salvarConfiguracoes();
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
