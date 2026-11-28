import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/services/acessibilidade_service.dart';
import 'package:projeto/services/tts_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/ambiente.dart';

Future<void> aguardar() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MotorVozFalso voz;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    voz = MotorVozFalso()..instalar();
  });
  tearDown(() => voz.remover());

  group('TtsService', () {
    test('valores padrão correspondem às opções "Normal"', () async {
      final tts = TtsService();
      await aguardar();

      expect(tts.vozFeminina, isTrue);
      expect(tts.velocidadeFala, TtsService.velocidades['Normal']);
      expect(tts.tomVoz, TtsService.tons['Normal']);
      expect(tts.volume, 1.0);
    });

    test('configura o idioma pt-BR na inicialização', () async {
      TtsService();
      await aguardar();

      final idiomas = voz.chamadas.where((c) => c.method == 'setLanguage');
      expect(idiomas, isNotEmpty);
      expect(idiomas.every((c) => c.arguments == 'pt-BR'), isTrue);
    });

    test('falar interrompe a fala anterior antes de iniciar a nova', () async {
      final tts = TtsService();
      await aguardar();
      voz.chamadas.clear();

      await tts.falar('água');

      expect(voz.chamadas.map((c) => c.method).toList(), ['stop', 'speak']);
      expect(voz.falas, ['água']);
    });

    test('texto vazio ou só com espaços não é falado', () async {
      final tts = TtsService();
      await aguardar();

      await tts.falar('');
      await tts.falar('   ');

      expect(voz.falas, isEmpty);
    });

    test('toques repetidos durante a fala são ignorados', () async {
      final tts = TtsService();
      await aguardar();
      voz.falaEmCurso = Completer<void>();

      final primeira = tts.falar('comer');
      tts.falar('comer');
      tts.falar('comer');
      await aguardar();
      expect(voz.falas, ['comer']);

      voz.falaEmCurso!.complete();
      await primeira;
      await tts.falar('comer');
      expect(voz.falas, ['comer', 'comer']);
    });

    test('outra palavra interrompe a que está sendo falada', () async {
      final tts = TtsService();
      await aguardar();
      voz.falaEmCurso = Completer<void>();

      tts.falar('comer');
      await aguardar();
      tts.falar('beber');
      await aguardar();

      expect(voz.falas, ['comer', 'beber']);
      expect(tts.estaFalando('beber'), isTrue);
      voz.falaEmCurso!.complete();
    });

    test('palavras enfileiradas são faladas em ordem, sem cortar', () async {
      final tts = TtsService();
      await aguardar();
      voz.falaEmCurso = Completer<void>();

      expect(tts.enfileirar('eu'), isTrue);
      expect(tts.enfileirar('quero'), isTrue);
      expect(tts.enfileirar('água'), isTrue);
      await aguardar();
      expect(voz.falas, ['eu']);

      voz.falaEmCurso!.complete();
      await aguardar();
      expect(voz.falas, ['eu', 'quero', 'água']);
    });

    test('a fila ignora repetição seguida e respeita o limite', () async {
      final tts = TtsService();
      await aguardar();
      voz.falaEmCurso = Completer<void>();

      expect(tts.enfileirar('eu'), isTrue);
      expect(tts.enfileirar('eu'), isFalse);
      for (var i = 0; i < TtsService.limiteFila; i++) {
        expect(tts.enfileirar('palavra $i'), isTrue);
      }
      expect(tts.enfileirar('sobrando'), isFalse);

      voz.falaEmCurso!.complete();
      await aguardar();
      expect(voz.falas, hasLength(TtsService.limiteFila + 1));
    });

    test('parar descarta as palavras que estavam esperando', () async {
      final tts = TtsService();
      await aguardar();
      voz.falaEmCurso = Completer<void>();

      tts.enfileirar('eu');
      tts.enfileirar('quero');
      await aguardar();
      await tts.parar();
      voz.falaEmCurso!.complete();
      await aguardar();

      expect(voz.falas, ['eu']);
    });

    test('falha do motor de voz não derruba o app', () async {
      final tts = TtsService();
      await aguardar();
      voz.falharAoFalar = true;

      await expectLater(tts.falar('água'), completes);
    });

    test('velocidade é ajustada para a opção mais próxima e salva', () async {
      final tts = TtsService();
      await aguardar();

      await tts.setVelocidade(0.6);

      expect(tts.velocidadeFala, TtsService.velocidades['Rápida']);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getDouble('tts_velocidade'),
        TtsService.velocidades['Rápida'],
      );
    });

    test('tom é ajustado para a opção mais próxima e salvo', () async {
      final tts = TtsService();
      await aguardar();

      await tts.setTom(0.8);

      expect(tts.tomVoz, TtsService.tons['Grave']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('tts_tom'), TtsService.tons['Grave']);
    });

    test('volume é limitado ao intervalo de 0 a 1', () async {
      final tts = TtsService();
      await aguardar();

      await tts.setVolume(3);
      expect(tts.volume, 1.0);

      await tts.setVolume(-1);
      expect(tts.volume, 0.0);
    });

    test('alternar a voz persiste a escolha', () async {
      final tts = TtsService();
      await aguardar();

      await tts.alternarVoz();

      expect(tts.vozFeminina, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('tts_voz_feminina'), isFalse);
    });

    test('configurações salvas são restauradas ao reabrir', () async {
      SharedPreferences.setMockInitialValues({
        'tts_voz_feminina': false,
        'tts_velocidade': 0.38,
        'tts_tom': 1.15,
        'tts_volume': 0.5,
      });

      final tts = TtsService();
      await aguardar();

      expect(tts.vozFeminina, isFalse);
      expect(tts.velocidadeFala, 0.38);
      expect(tts.tomVoz, 1.15);
      expect(tts.volume, 0.5);
    });

    test(
      'valor salvo por versão antiga vai para a opção mais próxima',
      () async {
        SharedPreferences.setMockInitialValues({'tts_velocidade': 0.9});

        final tts = TtsService();
        await aguardar();

        expect(tts.velocidadeFala, TtsService.velocidades['Rápida']);
      },
    );

    test('resetar volta aos valores padrão', () async {
      final tts = TtsService();
      await aguardar();
      await tts.setVelocidade(0.38);
      await tts.setTom(0.85);
      await tts.setVolume(0.2);

      await tts.resetarConfiguracoes();

      expect(tts.vozFeminina, isTrue);
      expect(tts.velocidadeFala, 0.5);
      expect(tts.tomVoz, 1.0);
      expect(tts.volume, 1.0);
    });

    test(
      'sem a voz de rede no aparelho, usa uma voz em português instalada',
      () async {
        // O plugin no Android devolve 0 (não lança exceção) se a voz não existe.
        voz.retornoSetVoice = 0;
        voz.vozes = [
          {'name': 'pt-br-x-afs-local', 'locale': 'pt-BR'},
        ];

        TtsService();
        await aguardar();

        final tentativas =
            voz.chamadas
                .where((c) => c.method == 'setVoice')
                .map((c) => (c.arguments as Map)['name'])
                .toList();
        expect(tentativas, contains('pt-br-x-afs-local'));
      },
    );
  });

  group('TtsService: escolha entre vozes instaladas', () {
    Future<String?> ultimaVoz() async {
      await aguardar();
      final tentativas = voz.chamadas.where((c) => c.method == 'setVoice');
      return (tentativas.last.arguments as Map)['name'] as String?;
    }

    setUp(() {
      voz.retornoSetVoice = 0;
      voz.vozes = [
        {'name': 'pt-br-female-1', 'locale': 'pt-BR'},
        {'name': 'pt-br-male-1', 'locale': 'pt-BR'},
        {'name': 'en-us-male-1', 'locale': 'en-US'},
      ];
    });

    test('voz masculina não escolhe uma voz "female"', () async {
      SharedPreferences.setMockInitialValues({'tts_voz_feminina': false});
      TtsService();

      expect(await ultimaVoz(), 'pt-br-male-1');
    });

    test('voz feminina escolhe uma voz "female"', () async {
      TtsService();

      expect(await ultimaVoz(), 'pt-br-female-1');
    });

    test('prefere a voz instalada no aparelho à voz de rede', () async {
      voz.retornoSetVoice = 1;
      voz.vozes = [
        {'name': 'pt-br-x-pte-local', 'locale': 'pt-BR'},
      ];
      TtsService();

      expect(await ultimaVoz(), 'pt-br-x-pte-local');
    });

    test('voz local não baixada dá lugar à voz de rede', () async {
      voz.retornoSetVoice = 1;
      voz.vozes = [
        {
          'name': 'pt-br-x-pte-local',
          'locale': 'pt-BR',
          'features': 'notInstalled',
        },
      ];
      TtsService();

      expect(await ultimaVoz(), 'pt-br-x-pte-network');
    });
  });

  group('AcessibilidadeService', () {
    test('modo daltonismo começa desligado', () async {
      final servico = AcessibilidadeService();
      await aguardar();

      expect(servico.modoDaltonismo, isFalse);
      expect(servico.carregado, isTrue);
    });

    test('ativar notifica a interface e persiste', () async {
      final servico = AcessibilidadeService();
      await aguardar();
      var notificacoes = 0;
      servico.addListener(() => notificacoes++);

      await servico.definirModoDaltonismo(true);

      expect(servico.modoDaltonismo, isTrue);
      expect(notificacoes, greaterThan(0));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('modo_daltonismo'), isTrue);
    });

    test('preferência salva é restaurada ao reabrir', () async {
      SharedPreferences.setMockInitialValues({'modo_daltonismo': true});

      final servico = AcessibilidadeService();
      await aguardar();

      expect(servico.modoDaltonismo, isTrue);
    });
  });
}
