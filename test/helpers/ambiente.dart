import 'dart:async';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/models/perfil_model.dart';
import 'package:projeto/services/acessibilidade_service.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/services/tts_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Infraestrutura comum dos testes. Nenhum teste acessa o Firebase real: tudo
/// roda em memória (fake_cloud_firestore e firebase_auth_mocks).

const canalTts = MethodChannel('flutter_tts');

/// Simula o motor de voz do dispositivo e registra tudo o que o app pediu.
class MotorVozFalso {
  final List<MethodCall> chamadas = [];

  /// Valor devolvido por setVoice. O Android devolve 0 se a voz não existe.
  int retornoSetVoice = 1;
  List<Map<String, String>> vozes = [];
  bool falharAoFalar = false;

  /// Quando definido, "speak" só termina ao completar, como uma fala em curso.
  Completer<void>? falaEmCurso;

  List<String> get falas => [
    for (final c in chamadas)
      if (c.method == 'speak') c.arguments as String,
  ];

  void instalar() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalTts, (call) async {
          chamadas.add(call);
          switch (call.method) {
            case 'isLanguageAvailable':
              return true;
            case 'getVoices':
              return vozes;
            case 'setVoice':
              return retornoSetVoice;
            case 'speak':
              if (falharAoFalar) {
                throw PlatformException(code: 'tts', message: 'falha simulada');
              }
              await falaEmCurso?.future;
              return 1;
            default:
              return 1;
          }
        });
  }

  void remover() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalTts, null);
  }
}

const usuarioTeste = 'usuario-teste';

Perfil perfilFicticio(String id, String nome, {DateTime? criadoEm}) => Perfil(
  id: id,
  nome: nome,
  cor: Colors.blue,
  icone: Icons.person,
  dataCriacao: criadoEm ?? DateTime(2026, 1, 1),
);

/// Serviços reais do app ligados a um backend falso.
class Ambiente {
  final MockFirebaseAuth auth;
  final FakeFirebaseFirestore db;
  final MotorVozFalso voz;
  final AuthService authService;
  final PerfilService perfilService;
  final TtsService ttsService;
  final AcessibilidadeService acessibilidadeService;
  final ModoSegurancaService modoSegurancaService;

  Ambiente._(
    this.auth,
    this.db,
    this.voz,
    this.authService,
    this.perfilService,
    this.ttsService,
    this.acessibilidadeService,
    this.modoSegurancaService,
  );

  static Future<Ambiente> criar({
    bool logado = true,
    List<Perfil> perfis = const [],
    Map<String, Object> preferencias = const {},
    MockFirebaseAuth? authPersonalizado,
  }) async {
    SharedPreferences.setMockInitialValues(preferencias);

    final voz = MotorVozFalso()..instalar();
    final auth =
        authPersonalizado ??
        MockFirebaseAuth(
          signedIn: logado,
          mockUser: MockUser(
            uid: usuarioTeste,
            email: 'teste@exemplo.com',
            displayName: 'Pessoa Teste',
          ),
        );
    final db = FakeFirebaseFirestore();

    for (final perfil in perfis) {
      await db
          .collection('usuarios')
          .doc(usuarioTeste)
          .collection('perfis')
          .doc(perfil.id)
          .set(perfil.toJson());
    }

    return Ambiente._(
      auth,
      db,
      voz,
      AuthService(auth: auth),
      PerfilService(auth: auth, db: db),
      TtsService(),
      AcessibilidadeService(),
      ModoSegurancaService(),
    );
  }

  Widget envolver(Widget tela) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider<PerfilService>.value(value: perfilService),
        ChangeNotifierProvider<TtsService>.value(value: ttsService),
        ChangeNotifierProvider<AcessibilidadeService>.value(
          value: acessibilidadeService,
        ),
        ChangeNotifierProvider<ModoSegurancaService>.value(
          value: modoSegurancaService,
        ),
      ],
      // Mesmo tema e mesmo limite de fonte de lib/main.dart
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          dialogTheme: DialogThemeData(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            titleTextStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        builder:
            (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: child!,
            ),
        home: tela,
      ),
    );
  }
}

/// Define o tamanho da tela em dp, como em um aparelho com densidade 3x.
void definirTela(WidgetTester tester, Size dp, {double escalaTexto = 1.0}) {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = dp * 3.0;
  tester.platformDispatcher.textScaleFactorTestValue = escalaTexto;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Avança o relógio em passos curtos. Os jogos têm animação infinita, por isso
/// pumpAndSettle nunca terminaria.
Future<void> avancar(WidgetTester tester, {int ms = 600}) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> montar(
  WidgetTester tester,
  Ambiente ambiente,
  Widget tela, {
  Size dp = const Size(800, 1280),
  double escalaTexto = 1.0,
}) async {
  definirTela(tester, dp, escalaTexto: escalaTexto);
  await tester.pumpWidget(ambiente.envolver(tela));
  await avancar(tester);
}

/// Desmonta a árvore e esvazia os temporizadores pendentes.
Future<void> encerrar(WidgetTester tester, Ambiente ambiente) async {
  await tester.pumpWidget(const SizedBox());
  await avancar(tester, ms: 1000);
  ambiente.voz.remover();
}

/// Carrega Roboto real. A fonte padrão dos testes é mais larga que a de um
/// celular e geraria falsos estouros de layout.
Future<void> carregarFontesReais() async {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  if (flutter == null) {
    throw StateError('FLUTTER_ROOT indisponível: rode com "flutter test".');
  }
  final pasta = '$flutter/bin/cache/artifacts/material_fonts';

  Future<void> carregar(String familia, List<String> arquivos) async {
    final loader = FontLoader(familia);
    for (final arquivo in arquivos) {
      final bytes = File('$pasta/$arquivo').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await carregar('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]);
  await carregar('MaterialIcons', ['materialicons-regular.otf']);
}
