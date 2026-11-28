import 'package:flutter/material.dart';
import 'package:projeto/models/perfil_model.dart';
import 'package:projeto/pages/ajuda_pictogramas_page.dart';
import 'package:projeto/pages/selecao_perfil_page.dart';
import 'package:projeto/services/acessibilidade_service.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/services/tts_service.dart';
import 'package:projeto/widgets/avisos.dart';
import 'package:projeto/widgets/largura_maxima.dart';
import 'package:provider/provider.dart';
import 'package:projeto/pages/gerenciar_categorias_page.dart';

//Tela de Configurações do App
class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final perfilService = context.watch<PerfilService>();
    final ttsService = context.watch<TtsService>();
    final acessibilidadeService = context.watch<AcessibilidadeService>();
    final usuario = authService.usuario;
    final perfilAtivo = perfilService.perfilAtivo;
    final nomeUsuario = usuario?.displayName ?? usuario?.email ?? 'Usuário';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        centerTitle: true,
        elevation: 2,
      ),
      // Em tablet a lista mantém largura de celular, centralizada
      body: LarguraMaxima(
        largura: 720,
        child: ListView(
          children: [
            // USUÁRIO
            _buildSecaoHeader('Usuário', Icons.person),
            _buildCardUsuario(nomeUsuario, usuario?.email),

            const SizedBox(height: 16),

            // PERFIL ATIVO
            _buildSecaoHeader('Perfil Ativo', Icons.account_circle),
            if (perfilAtivo != null)
              _buildCardPerfilAtivo(perfilAtivo)
            else
              _buildCardSemPerfil(),

            const SizedBox(height: 16),

            //VOZ
            _buildSecaoHeader('Síntese de Voz', Icons.record_voice_over),
            _buildCardVoz(ttsService),

            const SizedBox(height: 16),

            //ACESSIBILIDADE
            _buildSecaoHeader('Acessibilidade', Icons.accessibility_new),
            _buildCardAcessibilidade(acessibilidadeService),
            const SizedBox(height: 12),
            _buildCardCadeado(context.watch<ModoSegurancaService>()),

            const SizedBox(height: 16),

            //AÇÕES
            _buildSecaoHeader('Ações', Icons.settings),

            //Passo a passo do ARASAAC
            _buildBotaoAcao(
              icon: Icons.add_photo_alternate,
              titulo: 'Mais pictogramas',
              subtitulo: 'Como baixar figuras no site do ARASAAC',
              cor: Colors.indigo,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AjudaPictogramasPage(),
                  ),
                );
              },
            ),

            //Gerenciar categorias
            _buildBotaoAcao(
              icon: Icons.folder_open,
              titulo: 'Gerenciar Categorias',
              subtitulo: 'Excluir categorias criadas',
              cor: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GerenciarCategoriasPage(),
                  ),
                );
              },
            ),

            //Botão Trocar Perfil
            _buildBotaoAcao(
              icon: Icons.swap_horiz,
              titulo: 'Trocar Perfil',
              subtitulo: 'Selecionar outro perfil',
              cor: Colors.blue,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SelecaoPerfilPage()),
                );
              },
            ),

            const Divider(height: 1),

            //Botão Sair
            _buildBotaoAcao(
              icon: Icons.logout,
              titulo: 'Sair da Conta',
              subtitulo: 'Fazer logout do aplicativo',
              cor: Colors.red,
              onTap: () => _confirmarSair(context, authService),
            ),

            //Botão Excluir Conta
            _buildBotaoAcao(
              icon: Icons.delete_forever,
              titulo: 'Excluir Conta',
              subtitulo: 'Apagar a conta e os dados salvos',
              cor: Colors.red,
              onTap: () => _excluirConta(context, authService, perfilService),
            ),

            const SizedBox(height: 32),

            //INFORMAÇÕES DO APP
            _buildInfoApp(),
          ],
        ),
      ),
    );
  }

  Widget _buildSecaoHeader(String titulo, IconData icone) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Icon(icone, size: 20, color: Colors.indigo[700]),
          const SizedBox(width: 8),
          Text(
            titulo.toUpperCase(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.indigo[700],
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardUsuario(String nomeUsuario, String? email) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.indigo[100],
                  child: Icon(
                    Icons.person,
                    size: 35,
                    color: Colors.indigo[700],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Usuário',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nomeUsuario,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.email, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    email ?? 'Email não disponível',
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPerfilAtivo(Perfil perfil) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: perfil.cor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: perfil.cor, width: 2),
              ),
              child: Icon(perfil.icone, size: 30, color: perfil.cor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    perfil.nome,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'EM USO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.check_circle, color: Colors.green[600], size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildCardSemPerfil() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange[700], size: 40),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'Nenhum perfil selecionado',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardVoz(TtsService ttsService) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // Tipo de Voz: escolha entre duas opções, não um liga/desliga
          _buildOpcoesVoz<bool>(
            icone: Icons.record_voice_over,
            titulo: 'Tipo de voz',
            opcoes: const {'Feminina': true, 'Masculina': false},
            icones: const {true: Icons.woman, false: Icons.man},
            valor: ttsService.vozFeminina,
            onSelecionar: (feminina) {
              if (feminina != ttsService.vozFeminina) ttsService.alternarVoz();
            },
          ),

          const Divider(height: 1),

          // Velocidade da Fala
          _buildOpcoesVoz(
            icone: Icons.speed,
            titulo: 'Velocidade',
            opcoes: TtsService.velocidades,
            valor: ttsService.velocidadeFala,
            onSelecionar: ttsService.setVelocidade,
          ),

          const Divider(height: 1),

          // Tom de Voz
          _buildOpcoesVoz(
            icone: Icons.graphic_eq,
            titulo: 'Tom',
            opcoes: TtsService.tons,
            valor: ttsService.tomVoz,
            onSelecionar: ttsService.setTom,
          ),

          const Divider(height: 1),

          // Botão Testar Voz
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    ttsService.testarVoz();
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Testar Voz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[700],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcoesVoz<T>({
    required IconData icone,
    required String titulo,
    required Map<String, T> opcoes,
    required T valor,
    required ValueChanged<T> onSelecionar,
    Map<T, IconData> icones = const {},
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: Colors.indigo),
              const SizedBox(width: 16),
              Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              showSelectedIcon: false,
              segments: [
                for (final opcao in opcoes.entries)
                  ButtonSegment(
                    value: opcao.value,
                    label: Text(opcao.key),
                    icon:
                        icones.containsKey(opcao.value)
                            ? Icon(icones[opcao.value])
                            : null,
                  ),
              ],
              selected: {valor},
              onSelectionChanged: (selecao) => onSelecionar(selecao.first),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardAcessibilidade(AcessibilidadeService acessibilidadeService) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        secondary: Icon(
          Icons.palette_outlined,
          color: Colors.indigo[400],
          size: 30,
        ),
        title: const Text(
          'Modo daltonismo',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text(
          'Usa uma paleta de cores pensada para protanopia, '
          'deuteranopia e tritanopia nas categorias e botões.',
        ),
        value: acessibilidadeService.modoDaltonismo,
        onChanged: (ativo) {
          acessibilidadeService.definirModoDaltonismo(ativo);
        },
      ),
    );
  }

  Widget _buildCardCadeado(ModoSegurancaService modo) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        secondary: Icon(
          Icons.lock_outline,
          color: Colors.indigo[400],
          size: 30,
        ),
        title: const Text(
          'Mostrar cadeado (modo seguro)',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text(
          'Exibe o cadeado na comunicação e nos jogos. Desative se a criança '
          'o toca sem querer.',
        ),
        value: modo.mostrarCadeado,
        onChanged: modo.definirMostrarCadeado,
      ),
    );
  }

  Widget _buildBotaoAcao({
    required IconData icon,
    required String titulo,
    required String subtitulo,
    required Color cor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: cor, size: 24),
      ),
      title: Text(
        titulo,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: Text(subtitulo, style: const TextStyle(fontSize: 13)),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  Widget _buildInfoApp() {
    return Center(
      child: Column(
        children: [
          Icon(Icons.record_voice_over, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            'FalaTEA',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Versão 1.0.0',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 4),
          Text(
            'Comunicação Aumentativa e Alternativa',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Pictogramas: Sergio Palao / ARASAAC (arasaac.org), '
              'licença CC BY-NC-SA, propriedade do Governo de Aragão.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _excluirConta(
    BuildContext context,
    AuthService authService,
    PerfilService perfilService,
  ) async {
    final senha = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoExcluirConta(),
    );
    if (senha == null || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
    );

    // A senha é conferida antes de apagar, para uma falha aqui não deixar a
    // pessoa sem os dados e ainda com a conta.
    String? erro = await authService.reautenticar(senha);

    if (erro == null) {
      try {
        await perfilService.deletarTodosDadosUsuario();
        erro = await authService.excluirUsuario();
      } catch (e) {
        debugPrint('Erro ao excluir dados: $e');
        erro = 'Não foi possível apagar todos os dados. Tente novamente.';
      }
    }

    if (!context.mounted) return;
    Navigator.of(context).pop(); // Fecha loading

    if (erro != null) {
      mostrarAviso(context, erro, tipo: TipoAviso.erro);
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  Future<void> _confirmarSair(
    BuildContext context,
    AuthService authService,
  ) async {
    final confirmou = await confirmarAcao(
      context,
      titulo: 'Sair',
      mensagem:
          'Deseja realmente sair da sua conta?\nVocê precisará fazer login novamente.',
      textoConfirmar: 'Sair',
      icone: Icons.logout_rounded,
    );
    if (!confirmou || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (loadingContext) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        );
      },
    );

    try {
      // IMPORTANTE: Limpa dados da MEMÓRIA (não deleta do storage)
      final perfilService = context.read<PerfilService>();
      perfilService.limparDadosMemoria(); // Apenas limpa da RAM

      // Faz logout
      await authService.logout();

      await Future.delayed(const Duration(milliseconds: 300));

      if (context.mounted) {
        Navigator.of(context).pop(); // Fecha loading
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
        mostrarAviso(
          context,
          'Erro ao sair da conta: $e',
          tipo: TipoAviso.erro,
        );
      }
      debugPrint('❌ Erro no logout: $e');
    }
  }
}

// Pede a senha para confirmar a exclusão. Devolve a senha ou null se cancelar.
class _DialogoExcluirConta extends StatefulWidget {
  const _DialogoExcluirConta();

  @override
  State<_DialogoExcluirConta> createState() => _DialogoExcluirContaState();
}

class _DialogoExcluirContaState extends State<_DialogoExcluirConta> {
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  String? _erro;

  // Só libera o botão depois de digitar a palavra e a senha
  bool get _liberado =>
      _confirmacao.text.trim().toUpperCase() == 'EXCLUIR' &&
      _senha.text.isNotEmpty;

  @override
  void dispose() {
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Excluir conta'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sua conta e todos os perfis, categorias e botões serão apagados. '
              'Isso não pode ser desfeito.\n\n'
              'Fotos e imagens já enviadas não são removidas automaticamente.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmacao,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Digite EXCLUIR para confirmar',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _senha,
              obscureText: true,
              onChanged: (_) => setState(() => _erro = null),
              decoration: InputDecoration(
                labelText: 'Digite sua senha',
                errorText: _erro,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red[700]),
          onPressed:
              _liberado ? () => Navigator.pop(context, _senha.text) : null,
          child: const Text('Excluir conta'),
        ),
      ],
    );
  }
}
