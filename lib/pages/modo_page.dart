import 'package:flutter/material.dart';

import 'package:projeto/pages/home_page.dart';
import 'package:provider/provider.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/pages/selecao_perfil_page.dart';
import 'package:projeto/pages/jogos_page.dart';

class ModoPage extends StatelessWidget {
  const ModoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,

            colors: [
              Colors.indigo[800]!,
              Colors.indigo[600]!,
              Colors.indigo[300]!,
            ],
          ),
        ),

        child: SafeArea(
          child: LayoutBuilder(
            builder:
                (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(24),

                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 48,
                        maxWidth: 640,
                      ),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          // LOGO
                          SizedBox(
                            height: (MediaQuery.sizeOf(context).height * 0.27)
                                .clamp(140.0, 240.0),

                            child: Image.asset(
                              'assets/logo/falatea.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                              semanticLabel: 'Logo do FalaTEA',
                            ),
                          ),

                          const SizedBox(height: 0),
                          const Text(
                            'Escolha um modo',

                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),

                          const SizedBox(height: 60),

                          // BOTÃO AAC
                          _buildModoButton(
                            context: context,

                            titulo: 'Comunicação',

                            subtitulo:
                                'Utilize os botões AAC para comunicação.',

                            imagem: 'assets/logo/comunicacao.png',

                            onTap: () async {
                              final perfilService =
                                  context.read<PerfilService>();

                              // Com os perfis já na memória, abre na hora e
                              // atualiza em segundo plano; senão, espera o banco
                              final carregamento =
                                  perfilService.carregarDadosUsuario();
                              if (!perfilService.temPerfis) await carregamento;
                              if (!context.mounted) return;

                              if (perfilService.temPerfis) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HomePage(),
                                  ),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SelecaoPerfilPage(),
                                  ),
                                );
                              }
                            },
                          ),

                          const SizedBox(height: 25),

                          // BOTÃO GAME
                          _buildModoButton(
                            context: context,

                            titulo: 'Jogos',

                            subtitulo: 'Evolua relacionando imagens.',

                            imagem: 'assets/logo/jogos.png',

                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const JogosPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildModoButton({
    required BuildContext context,
    required String titulo,
    required String subtitulo,
    required String imagem,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),

      onTap: onTap,

      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(22),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(24),

          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),

        child: Row(
          children: [
            SizedBox(
              height: 90,
              width: 90,

              child: Image.asset(imagem, fit: BoxFit.contain),
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    titulo,

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    subtitulo,

                    style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),

            Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[500]),
          ],
        ),
      ),
    );
  }
}
