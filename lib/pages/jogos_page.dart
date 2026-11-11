import 'package:flutter/material.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/cores_game.dart';
import 'package:projeto/games/rotina_game.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/widgets/dialogo_pin.dart';
import 'package:projeto/widgets/largura_maxima.dart';
import 'package:provider/provider.dart';

class JogosPage extends StatelessWidget {
  const JogosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloqueado = context.watch<ModoSegurancaService>().bloqueado;

    // Com o cadeado ligado, a criança troca de jogo mas não volta ao menu
    return PopScope(
      canPop: !bloqueado,
      child: Scaffold(
        backgroundColor: Colors.grey[100],

        appBar: AppBar(
          centerTitle: true,
          automaticallyImplyLeading: !bloqueado,
          actions: const [BotaoCadeado()],

          foregroundColor: Colors.white,

          title: const Text(
            'Jogos',

            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo[800]!, Colors.indigo[600]!],
              ),
            ),
          ),
        ),

        // Rola em telas pequenas e na horizontal, para todo jogo ficar alcançável
        body: LarguraMaxima(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // JOGO 1
                _buildJogoCard(
                  context: context,

                  titulo: 'Qual é?',

                  descricao: 'Associe imagens reais aos pictogramas.',

                  imagem: 'assets/jogos/escolher.png',

                  onTap: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => const EscolherPictogramaGame(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // JOGO 2
                _buildJogoCard(
                  context: context,

                  titulo: 'Emoções',

                  descricao: 'Aprenda a reconhecer emoções.',

                  imagem: 'assets/jogos/emocoes.png',

                  onTap: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(builder: (_) => const EmocoesGame()),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // JOGO 3
                _buildJogoCard(
                  context: context,

                  titulo: 'Cores',

                  descricao: 'Associe cada cor ao seu nome.',

                  imagem: 'assets/jogos/cores.png',

                  onTap: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(builder: (_) => const CoresGame()),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // JOGO 4
                _buildJogoCard(
                  context: context,

                  titulo: 'Minha Rotina',

                  descricao: 'Coloque os passos do dia a dia na ordem.',

                  imagem: 'assets/jogos/rotina.png',

                  onTap: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(builder: (_) => const RotinaGame()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJogoCard({
    required BuildContext context,
    required String titulo,
    required String descricao,
    required VoidCallback onTap,
    required String imagem,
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
                    descricao,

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
