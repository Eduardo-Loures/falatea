import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/pages/configuracoes_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/pages/selecao_perfil_page.dart';
import 'package:projeto/services/acessibilidade_service.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:projeto/services/cloudinary_service.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/widgets/dialogo_pin.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/services/tts_service.dart';
import 'package:projeto/utils/icones_app.dart';
import 'package:projeto/utils/paleta_acessivel.dart';
import 'package:projeto/widgets/avisos.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:collection';

// Tela principal que gerencia as categorias e botões de comunicação
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class HomePageStateStatic {
  static const categoriasFixas = {
    'Núcleo',
    'Pessoas',
    'Necessidades',
    'Sentimentos',
    'Coisas e lugares',
    'Social',
  };
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // VARIÁVEIS DE ESTADO E CONTROLADORES
  late TabController tabController;
  Orientation? _currentOrientation;
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _categoryKeys = {};

  // Palavras acumuladas na caixa de fala, na ordem dos toques
  final List<String> _frase = [];
  Timer? _timerLimparFrase;
  static const _tempoParaLimpar = Duration(seconds: 15);

  //Categorias Fixas
  final Set<String> categoriasFixas = {
    'Núcleo',
    'Pessoas',
    'Necessidades',
    'Sentimentos',
    'Coisas e lugares',
    'Social',
  };

  //Cores Categorias
  final Map<String, Color> corDasCategorias = {
    'Núcleo': Colors.amber,
    'Pessoas': Colors.orange,
    'Necessidades': Colors.green,
    'Sentimentos': Colors.pink,
    'Coisas e lugares': Colors.blue,
    'Social': Colors.purple,
  };

  // DADOS DAS CATEGORIAS E BOTÕES PREDEFINIDOS
  final LinkedHashMap<String, List<BotaoAAC>> categorias =
      LinkedHashMap<String, List<BotaoAAC>>();

  // Categorias fixas da versão anterior e a categoria que as substituiu.
  // Perfis antigos guardam botões personalizados com esses nomes.
  static const Map<String, String> _categoriasAntigas = {
    'Ações': 'Necessidades',
    'Objetos': 'Coisas e lugares',
    'Emoções': 'Sentimentos',
    'Negação': 'Núcleo',
  };

  // Botão fixo (predefinido): cor da categoria e figura (caminho completo,
  // para a varredura de assets dos testes encontrar o arquivo)
  BotaoAAC _botaoFixo(String label, String imagem, String categoria) {
    return BotaoAAC(
      label,
      null,
      corDasCategorias[categoria]!,
      isFixo: true,
      imagePath: imagem,
    );
  }

  @override
  void initState() {
    super.initState();

    // Aplica a paleta antes de montar os botões predefinidos
    _aplicarPaletaCategoriasFixas(
      context.read<AcessibilidadeService>().modoDaltonismo,
    );

    // Inicializa as categorias em ordem fixa
    categorias.addAll({
      'Núcleo': [
        _botaoFixo('Eu', 'assets/imagens/eu.png', 'Núcleo'),
        _botaoFixo('você', 'assets/imagens/voce.png', 'Núcleo'),
        _botaoFixo('quero', 'assets/imagens/quero.png', 'Núcleo'),
        _botaoFixo('mais', 'assets/imagens/mais.png', 'Núcleo'),
        _botaoFixo('não', 'assets/imagens/nao.png', 'Núcleo'),
        _botaoFixo('sim', 'assets/imagens/sim.png', 'Núcleo'),
        _botaoFixo('ajuda', 'assets/imagens/ajuda.png', 'Núcleo'),
        _botaoFixo('parar', 'assets/imagens/pare.png', 'Núcleo'),
        _botaoFixo('acabou', 'assets/imagens/acabou.png', 'Núcleo'),
        _botaoFixo('gosto', 'assets/imagens/gosto.png', 'Núcleo'),
        _botaoFixo('isso', 'assets/imagens/isso.png', 'Núcleo'),
        _botaoFixo('ir', 'assets/imagens/ir.png', 'Núcleo'),
      ],
      'Pessoas': [
        _botaoFixo('mamãe', 'assets/imagens/mamae.png', 'Pessoas'),
        _botaoFixo('papai', 'assets/imagens/papai.png', 'Pessoas'),
        _botaoFixo('vovó', 'assets/imagens/vovo.png', 'Pessoas'),
        _botaoFixo('professor', 'assets/imagens/professor.png', 'Pessoas'),
        _botaoFixo('amigo', 'assets/imagens/amigo.png', 'Pessoas'),
      ],
      'Necessidades': [
        _botaoFixo('comer', 'assets/imagens/comer.png', 'Necessidades'),
        _botaoFixo('beber', 'assets/imagens/beber.png', 'Necessidades'),
        _botaoFixo('dormir', 'assets/imagens/dormir.png', 'Necessidades'),
        _botaoFixo('banheiro', 'assets/imagens/banheiro.png', 'Necessidades'),
        _botaoFixo('dor', 'assets/imagens/dor.png', 'Necessidades'),
        _botaoFixo('cansado', 'assets/imagens/cansado.png', 'Necessidades'),
      ],
      'Sentimentos': [
        _botaoFixo('feliz', 'assets/imagens/feliz.png', 'Sentimentos'),
        _botaoFixo('triste', 'assets/imagens/triste.png', 'Sentimentos'),
        _botaoFixo('com raiva', 'assets/imagens/nervoso.png', 'Sentimentos'),
        _botaoFixo('com medo', 'assets/imagens/medo.png', 'Sentimentos'),
      ],
      'Coisas e lugares': [
        _botaoFixo('água', 'assets/imagens/agua.png', 'Coisas e lugares'),
        _botaoFixo('leite', 'assets/imagens/leite.png', 'Coisas e lugares'),
        _botaoFixo(
          'brinquedo',
          'assets/imagens/brinquedo.png',
          'Coisas e lugares',
        ),
        _botaoFixo('bola', 'assets/imagens/bola.png', 'Coisas e lugares'),
        _botaoFixo('casa', 'assets/imagens/casa.png', 'Coisas e lugares'),
        _botaoFixo('escola', 'assets/imagens/escola.png', 'Coisas e lugares'),
      ],
      'Social': [
        _botaoFixo('oi', 'assets/imagens/oi.png', 'Social'),
        _botaoFixo('tchau', 'assets/imagens/tchau.png', 'Social'),
        _botaoFixo('obrigado', 'assets/imagens/obrigado.png', 'Social'),
        _botaoFixo('por favor', 'assets/imagens/porfavor.png', 'Social'),
        _botaoFixo('desculpa', 'assets/imagens/desculpa.png', 'Social'),
      ],
    });

    // Cria TabController com ordem garantida
    tabController = TabController(length: categorias.length, vsync: this);

    // Limpa botões não fixos antes de carregar personalizados
    categorias.forEach((categoria, botoes) {
      botoes.removeWhere((botao) => !botao.isFixo);
    });

    _carregarConfigsSalvas();

    // Recria keys SEMPRE seguindo a ordem correta
    for (final key in categorias.keys) {
      _categoryKeys[key] = GlobalKey();
    }

    //Listener do TabController sem overflow
    tabController.addListener(() {
      if (!tabController.indexIsChanging) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scrollToCategory(tabController.index);
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _configureOrientationListener();
      context.read<PerfilService>().addListener(_onPerfilServiceChanged);
      context.read<AcessibilidadeService>().addListener(
        _onAcessibilidadeServiceChanged,
      );
    });
  }

  @override
  void dispose() {
    // remove listener antes de descartar
    try {
      context.read<PerfilService>().removeListener(_onPerfilServiceChanged);
    } catch (_) {}
    try {
      context.read<AcessibilidadeService>().removeListener(
        _onAcessibilidadeServiceChanged,
      );
    } catch (_) {}
    _timerLimparFrase?.cancel();
    tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Aplica a paleta (normal ou daltonismo) nas categorias fixas
  void _aplicarPaletaCategoriasFixas(bool modoDaltonismo) {
    final paleta =
        modoDaltonismo
            ? PaletaAcessivel.categoriasFixasDaltonismo
            : PaletaAcessivel.categoriasFixasPadrao;

    paleta.forEach((nomeCategoria, cor) {
      corDasCategorias[nomeCategoria] = cor;

      final botoes = categorias[nomeCategoria];
      if (botoes == null) return;
      for (var i = 0; i < botoes.length; i++) {
        if (botoes[i].isFixo) {
          botoes[i] = botoes[i].copyWith(color: cor);
        }
      }
    });
  }

  void _onAcessibilidadeServiceChanged() {
    if (!mounted) return;
    final modoDaltonismo = context.read<AcessibilidadeService>().modoDaltonismo;
    setState(() {
      _aplicarPaletaCategoriasFixas(modoDaltonismo);
    });
  }

  // PERSISTÊNCIA DE DADOS
  Future<void> _salvarBotoesPersonalizados() async {
    try {
      final perfilService = context.read<PerfilService>();

      // Cria um novo mapa contendo APENAS os botões não-fixos
      final Map<String, List<BotaoAAC>> botoesParaSalvar = {};

      categorias.forEach((categoria, botoes) {
        final botoesNaoFixos = botoes.where((botao) => !botao.isFixo).toList();
        if (botoesNaoFixos.isNotEmpty) {
          botoesParaSalvar[categoria] = botoesNaoFixos;
        }
      });

      await perfilService.salvarBotoesPerfilAtivo(botoesParaSalvar);
      debugPrint('Botões personalizados salvos com sucesso!');
    } catch (e) {
      debugPrint('Erro ao salvar botões personalizados: $e');
    }
  }

  Future<void> _carregarConfigsSalvas() async {
    try {
      final perfilService = context.read<PerfilService>();

      //Carrega categorias salvas
      final coresSalvas = await perfilService.carregarCategoriasPerfilAtivo();

      // Categoria personalizada que não está mais no banco foi excluída
      final excluidas = categorias.keys.where(
        (nome) =>
            !categoriasFixas.contains(nome) && !coresSalvas.containsKey(nome),
      );
      for (final nome in excluidas.toList()) {
        categorias.remove(nome);
        corDasCategorias.remove(nome);
      }

      coresSalvas.forEach((nome, cor) {
        // Categorias fixas antigas foram substituídas: não recriar vazias
        if (_categoriasAntigas.containsKey(nome)) return;
        if (!categorias.containsKey(nome)) {
          categorias[nome] = [];
        }
        // As fixas seguem sempre a paleta ativa, não a cor salva
        if (!categoriasFixas.contains(nome)) {
          corDasCategorias[nome] = cor;
        }
      });

      // Continua carregando os botões personalizados
      final botoesPersonalizados =
          await perfilService.getBotoesPerfilAtivoAsync();

      categorias.forEach((categoria, botoes) {
        botoes.removeWhere((botao) => !botao.isFixo);
      });

      botoesPersonalizados.forEach((categoria, botoes) {
        // Botões criados nas categorias antigas passam para a nova equivalente
        final destino = _categoriasAntigas[categoria] ?? categoria;
        if (categorias.containsKey(destino)) {
          final botoesNaoFixos =
              botoes.where((botao) => !botao.isFixo).toList();
          categorias[destino]!.addAll(botoesNaoFixos);
        }
      });

      if (mounted) setState(() {});

      debugPrint('Categorias e botões carregados com sucesso!');
    } catch (e) {
      debugPrint('Erro ao carregar configs: $e');
    }
  }

  Future<void> _limparDadosSalvos() async {
    final perfilService = context.read<PerfilService>();
    await perfilService.salvarBotoesPerfilAtivo({});
    debugPrint('Dados do perfil atual limpos!');
  }

  void _onPerfilServiceChanged() {
    // chama o metodo que já carrega categorias e botões salvos
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _carregarConfigsSalvas();
    });
  }

  // PROPORÇÕES DA GRADE
  // Em tablet a grade segue o modelo de comunicação: muitas colunas e botões
  // quase quadrados, com a figura ocupando a maior parte do botão.
  bool _ehTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).shortestSide >= 600;

  int _colunas(double largura, Orientation orientation, bool tablet) {
    if (tablet) return (largura / 150).floor().clamp(5, 10);
    if (orientation == Orientation.portrait) return 3;
    // Celular deitado: o máximo de botões que cabem, com ~105 de largura
    return (largura / 105).floor().clamp(6, 9);
  }

  double _proporcao(Orientation orientation, bool tablet) {
    if (tablet) return 0.95;
    return orientation == Orientation.portrait ? 1.0 : 1.3;
  }

  // NAVEGAÇÃO E SCROLL
  void _scrollToCategory(int index) {
    // SE A ÁRVORE AINDA NÃO EXISTE = NÃO ROLE NADA
    if (!mounted || !_scrollController.hasClients) return;

    // Se a lista ainda não foi construída, evita cálculo de altura inválido
    if (_categoryKeys.isEmpty || categorias.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        // Tablet: blocos lado a lado, rola até o bloco da categoria
        if (_ehTablet(context)) {
          final alvo =
              _categoryKeys[categorias.keys.elementAt(index)]?.currentContext;
          if (alvo != null) {
            Scrollable.ensureVisible(
              alvo,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              alignment: 0.0,
            );
          }
          return;
        }

        final orientation = MediaQuery.of(context).orientation;
        final tablet = _ehTablet(context);
        final crossAxisCount = _colunas(
          MediaQuery.of(context).size.width - 16,
          orientation,
          tablet,
        );

        double offset = 0;

        // Para cada categoria antes da selecionada
        for (int i = 0; i < index; i++) {
          final categoria = categorias.keys.elementAt(i);
          final numBotoes = categorias[categoria]!.length;

          // Calcula quantas linhas essa categoria ocupa
          final linhas = (numBotoes / crossAxisCount).ceil();

          final childAspectRatio = _proporcao(orientation, tablet);
          final itemHeight =
              (MediaQuery.of(context).size.width - 16) /
              crossAxisCount /
              childAspectRatio;
          final spacing = orientation == Orientation.portrait ? 10 : 6;

          // Título da categoria
          offset += orientation == Orientation.portrait ? 40 : 26;
          offset += (linhas * itemHeight) + ((linhas - 1) * spacing);
          offset += 16; // Padding entre categorias
        }

        // Faz o scroll
        _scrollController.animateTo(
          offset.clamp(0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      } catch (e) {
        debugPrint('Erro ao calcular scroll: $e');
      }
    });
  }

  void _configureOrientationListener() {
    // Implementação futura
  }

  void _updateTabControllerIfNeeded({int? preferIndex}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _sincronizarTabController(preferIndex: preferIndex));
    });
  }

  // Recria o TabController quando o número de categorias muda.
  // Também é chamado no build, para as abas nunca ficarem dessincronizadas.
  void _sincronizarTabController({int? preferIndex}) {
    final newLength = categorias.length;

    if (newLength == 0 || tabController.length == newLength) return;

    final antigo = tabController;

    final safeIndex = (preferIndex ?? antigo.index).clamp(0, newLength - 1);

    tabController = TabController(
      length: newLength,
      vsync: this,
      initialIndex: safeIndex,
    );

    tabController.addListener(() {
      if (tabController.indexIsChanging) {
        _scrollToCategory(tabController.index);
      }
    });

    // O TabBar ainda usa o antigo neste frame
    WidgetsBinding.instance.addPostFrameCallback((_) => antigo.dispose());
  }

  // MANIPULAÇÃO DE FALA
  void falarPalavra(String palavra) {
    final tts = context.read<TtsService>();
    // Toque repetido antes de a palavra terminar: não fala nem acumula
    if (tts.estaFalando(palavra)) return;

    setState(() => _frase.add(palavra));
    // Cada palavra nova reinicia a contagem para a caixa limpar sozinha
    _timerLimparFrase?.cancel();
    _timerLimparFrase = Timer(_tempoParaLimpar, _limparTexto);
    tts.falar(palavra);
  }

  void _limparTexto() {
    _timerLimparFrase?.cancel();
    if (!mounted) return;
    setState(_frase.clear);
  }

  // GERENCIAMENTO DE BOTÕES PERSONALIZADOS
  Future<void> _mostrarDialogoExcluirBotao(BotaoAAC botao) async {
    if (context.read<ModoSegurancaService>().bloqueado) return;
    if (botao.isFixo) {
      mostrarAviso(context, 'Este botão não pode ser excluído.');
      return;
    }

    String? categoriaEncontrada;
    categorias.forEach((categoria, lista) {
      if (lista.contains(botao)) {
        categoriaEncontrada = categoria;
      }
    });

    if (categoriaEncontrada == null) return;

    final confirmou = await confirmarAcao(
      context,
      titulo: 'Excluir botão',
      mensagem: 'Deseja excluir o botão "${botao.label}"?',
      textoConfirmar: 'Excluir',
    );
    if (!confirmou || !mounted) return;

    _scrollController.jumpTo(0);
    setState(() {
      categorias[categoriaEncontrada!]!.remove(botao);
    });
    // Garantir tabs atualizadas
    _updateTabControllerIfNeeded(
      preferIndex: categorias.keys.toList().indexOf(categoriaEncontrada!),
    );

    await _salvarBotoesPersonalizados();
    if (!mounted) return;
    mostrarAviso(context, 'Botão excluído.', tipo: TipoAviso.sucesso);
  }

  void _mostrarDialogoCriarCategoria(VoidCallback? onCategoriacriada) {
    final nomeController = TextEditingController();

    final modoDaltonismo = context.read<AcessibilidadeService>().modoDaltonismo;

    final coresDisponiveis =
        modoDaltonismo
            ? PaletaAcessivel.seletorDaltonismo
            : const [
              Colors.purple,
              Colors.indigo,
              Colors.brown,
              Colors.deepPurple,
              Colors.deepOrange,
              Colors.amber,
              Colors.cyan,
              Colors.pink,
              Colors.lime,
            ];

    Color corSelecionada = coresDisponiveis.first;
    String? erroNome;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nova categoria'),

              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nomeController,
                        decoration: InputDecoration(
                          labelText: 'Nome da categoria',
                          errorText: erroNome,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.label),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        textCapitalization: TextCapitalization.words,
                        autofocus: true,
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Cor da categoria:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children:
                            coresDisponiveis.map((cor) {
                              final isSelected = cor == corSelecionada;
                              return Semantics(
                                label: 'Cor ${PaletaAcessivel.nomeDaCor(cor)}',
                                button: true,
                                selected: isSelected,
                                child: InkWell(
                                  onTap:
                                      () => setDialogState(
                                        () => corSelecionada = cor,
                                      ),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: cor,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? Colors.black
                                                : Colors.white,
                                        width: isSelected ? 3 : 2,
                                      ),
                                    ),
                                    child:
                                        isSelected
                                            ? const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                            )
                                            : null,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
                  icon: const Icon(Icons.add),
                  label: const Text('Criar'),
                  onPressed: () {
                    final nome = nomeController.text.trim();

                    if (nome.isEmpty) {
                      setDialogState(
                        () => erroNome = 'Digite o nome da categoria',
                      );
                      return;
                    }

                    final nomeInvalido = PerfilService.erroNoNomeCategoria(
                      nome,
                    );
                    if (nomeInvalido != null) {
                      setDialogState(() => erroNome = nomeInvalido);
                      return;
                    }

                    if (categorias.containsKey(nome)) {
                      setDialogState(
                        () => erroNome = 'Essa categoria já existe',
                      );
                      return;
                    }

                    // Atualiza apenas o mapa
                    _scrollController.jumpTo(0);
                    setState(() {
                      categorias[nome] = [];
                      corDasCategorias[nome] = corSelecionada;
                    });
                    context.read<PerfilService>().salvarCategoriasPerfilAtivo(
                      corDasCategorias,
                    );
                    _updateTabControllerIfNeeded(
                      preferIndex: categorias.length - 1,
                    );

                    Navigator.pop(dialogContext);

                    // Atualiza drop-down do diálogo de adicionar botão
                    if (onCategoriacriada != null) onCategoriacriada();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void mostrarDialogoAdicionarBotao() {
    final labelController = TextEditingController();

    IconData iconSelecionado = Icons.star;
    String categoriaSelecionada = categorias.keys.first;
    bool enviandoImagem = false;
    String? imagemSelecionada;
    String? erroTexto;
    String? erroImagem;

    // Lista de ícones disponíveis
    const iconesDisponiveis = IconesApp.botoes;

    String iconeSelecionadoNome = 'Estrela';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (stateContext, setDialogState) {
            return AlertDialog(
              title: const Text('Novo botão'),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: labelController,
                        decoration: InputDecoration(
                          labelText: 'Texto do botão',
                          errorText: erroTexto,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.text_fields),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // CATEGORIA
                      Row(
                        children: [
                          Icon(
                            Icons.category,
                            size: 20,
                            color: Colors.indigo[700],
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Categoria:',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),

                          TextButton.icon(
                            onPressed: () {
                              _mostrarDialogoCriarCategoria(() {
                                setState(() {});
                                setDialogState(() {});
                              });
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text(
                              'Nova',
                              style: TextStyle(fontSize: 13),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.green[700],
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: categoriaSelecionada,
                        items:
                            categorias.keys
                                .map(
                                  (cat) => DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat),
                                  ),
                                )
                                .toList(),
                        onChanged: (String? valor) {
                          setDialogState(() {
                            categoriaSelecionada =
                                valor ?? categorias.keys.first;
                          });
                        },
                      ),

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Imagem (Opcional)
                      Row(
                        children: [
                          Icon(
                            Icons.image,
                            size: 20,
                            color: Colors.indigo[700],
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Imagem (Opcional):',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed:
                            enviandoImagem
                                ? null
                                : () async {
                                  final picker = ImagePicker();
                                  final picked = await picker.pickImage(
                                    source: ImageSource.gallery,
                                  );
                                  if (picked == null) return;

                                  setDialogState(() {
                                    enviandoImagem = true;
                                    erroImagem = null;
                                  });

                                  try {
                                    final url =
                                        await CloudinaryService.enviarImagem(
                                          File(picked.path),
                                          pasta: 'botoes',
                                        );
                                    setDialogState(() {
                                      imagemSelecionada = url;
                                      enviandoImagem = false;
                                    });
                                  } catch (e) {
                                    setDialogState(() {
                                      enviandoImagem = false;
                                      erroImagem =
                                          'Não foi possível enviar a imagem. Tente novamente.';
                                    });
                                    debugPrint('Erro ao enviar imagem: $e');
                                  }
                                },
                        icon:
                            enviandoImagem
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Icon(Icons.add_photo_alternate),
                        label: Text(
                          enviandoImagem
                              ? 'Enviando imagem...'
                              : (imagemSelecionada == null
                                  ? 'Procure na galeria'
                                  : 'Trocar Imagem'),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.indigo[700],
                          side: BorderSide(color: Colors.indigo[300]!),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                      ),
                      if (erroImagem != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            erroImagem!,
                            style: TextStyle(
                              color: Colors.red[700],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      if (imagemSelecionada != null && !enviandoImagem)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    imagemSelecionada!,
                                    height: 60,
                                    width: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Imagem selecionada',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20),
                                  onPressed: () {
                                    setDialogState(() {
                                      imagemSelecionada = null;
                                    });
                                  },
                                  tooltip: 'Remover',
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Ícone
                      Row(
                        children: [
                          Icon(Icons.star, size: 20, color: Colors.indigo[700]),
                          const SizedBox(width: 8),
                          const Text(
                            'Ícone:',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: iconeSelecionadoNome,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        isExpanded: true,
                        items:
                            iconesDisponiveis.keys
                                .map(
                                  (nome) => DropdownMenuItem(
                                    value: nome,
                                    child: Row(
                                      children: [
                                        Icon(
                                          iconesDisponiveis[nome]!,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          nome,
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (String? valor) {
                          setDialogState(() {
                            iconeSelecionadoNome = valor ?? 'Estrela';
                            iconSelecionado =
                                iconesDisponiveis[iconeSelecionadoNome]!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton.icon(
                  onPressed:
                      enviandoImagem
                          ? null
                          : () async {
                            if (labelController.text.trim().isEmpty) {
                              setDialogState(
                                () => erroTexto = 'Digite o texto do botão',
                              );
                              return;
                            }

                            final corDaCategoria =
                                corDasCategorias[categoriaSelecionada] ??
                                Colors.grey;

                            final novoBotao = BotaoAAC(
                              labelController.text.trim(),
                              imagemSelecionada == null
                                  ? iconSelecionado
                                  : null,
                              corDaCategoria,
                              imagePath: imagemSelecionada,
                            );

                            Navigator.pop(dialogContext);

                            // Garantir Tabs antes de alterar UI
                            _updateTabControllerIfNeeded(
                              preferIndex: categorias.keys.toList().indexOf(
                                categoriaSelecionada,
                              ),
                            );

                            WidgetsBinding.instance.addPostFrameCallback((
                              _,
                            ) async {
                              if (!mounted) return;

                              _scrollController.jumpTo(0);
                              setState(() {
                                categorias[categoriaSelecionada]!.add(
                                  novoBotao,
                                );
                              });

                              await _salvarBotoesPersonalizados();

                              if (!mounted) return;
                              mostrarAviso(
                                context,
                                'Botão "${labelController.text.trim()}" criado!',
                                tipo: TipoAviso.sucesso,
                              );
                            });
                          },

                  icon: const Icon(Icons.check),
                  label: const Text('Criar'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // CONSTRUÇÃO DA INTERFACE
  @override
  Widget build(BuildContext context) {
    _sincronizarTabController();

    final modoDaltonismo =
        context.watch<AcessibilidadeService>().modoDaltonismo;

    _currentOrientation = MediaQuery.of(context).orientation;

    // Verifica se está em modo paisagem
    final isLandscape = _currentOrientation == Orientation.landscape;

    return Consumer<PerfilService>(
      builder: (context, perfilService, child) {
        final perfilAtivo = perfilService.perfilAtivo;
        final modoSeguro = context.watch<ModoSegurancaService>();
        final bloqueado = modoSeguro.bloqueado;
        final cadeadoVisivel = modoSeguro.mostrarCadeado || bloqueado;
        final larguraLeading =
            (bloqueado ? 0.0 : 48.0) + (cadeadoVisivel ? 48.0 : 0.0);

        // Celular deitado: sem cabeçalho, só categorias e botões
        final imersivo = isLandscape && !_ehTablet(context);

        final barraCategorias = TabBar(
          controller: tabController,
          isScrollable: true,
          tabs:
              categorias.keys
                  .map((cat) => Tab(text: cat, height: isLandscape ? 36 : 48))
                  .toList(),
          indicatorColor: Colors.indigo[600],
          indicatorWeight: 3,
          labelStyle: TextStyle(
            fontSize: isLandscape ? 14 : 15,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: isLandscape ? 13 : 14,
            fontWeight: FontWeight.w400,
          ),
          labelPadding: EdgeInsets.symmetric(horizontal: isLandscape ? 16 : 20),
          tabAlignment: TabAlignment.start,
        );

        Widget envolverCorpo(Widget corpo) =>
            imersivo
                ? Column(
                  children: [
                    Material(
                      color: Colors.white,
                      child: SafeArea(bottom: false, child: barraCategorias),
                    ),
                    // A faixa de categorias já consumiu a barra de status; sem
                    // isso a lista e as grades somam esse recuo de novo
                    Expanded(
                      child: MediaQuery.removePadding(
                        context: context,
                        removeTop: true,
                        child: corpo,
                      ),
                    ),
                  ],
                )
                : corpo;

        return PopScope(
          // Com o cadeado ligado, o botão voltar do Android não sai da tela
          canPop: !bloqueado,
          child: Scaffold(
            appBar:
                imersivo
                    ? null
                    : AppBar(
                      // Reduz a altura do AppBar em landscape
                      toolbarHeight: isLandscape ? 48 : 56,
                      centerTitle: true,
                      flexibleSpace: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.indigo[800]!, Colors.indigo[600]!],
                          ),
                        ),
                      ),
                      foregroundColor: Colors.white,
                      automaticallyImplyLeading: false,
                      // Seta de voltar (só destravado) e cadeado ficam à esquerda; o
                      // título fica centrado na tela
                      leadingWidth: larguraLeading,
                      leading:
                          larguraLeading == 0
                              ? null
                              : FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!bloqueado)
                                      IconButton(
                                        icon: const Icon(Icons.arrow_back),
                                        onPressed: () {
                                          Navigator.pushAndRemoveUntil(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => const ModoPage(),
                                            ),
                                            (_) => false,
                                          );
                                        },
                                        tooltip: 'Voltar para os modos',
                                      ),
                                    if (cadeadoVisivel) const BotaoCadeado(),
                                  ],
                                ),
                              ),
                      // Mostrar título apenas em portrait
                      title:
                          isLandscape
                              ? null
                              : Column(
                                children: [
                                  const Text(
                                    'FalaTEA',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  if (perfilAtivo != null)
                                    Container(
                                      margin: const EdgeInsets.only(top: 4),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            perfilAtivo.nome,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                      elevation: 0,
                      actions: [
                        // Travado: espaço igual ao da esquerda, para centrar o título
                        if (bloqueado) SizedBox(width: larguraLeading),
                        if (!bloqueado)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: IconButton(
                              onPressed: mostrarDialogoAdicionarBotao,
                              icon: const Icon(Icons.add_circle),
                              tooltip: 'Adicionar novo botão',
                              iconSize: 28,
                            ),
                          ),
                        if (!bloqueado)
                          PopupMenuButton<String>(
                            // Ícone menor em landscape
                            iconSize: isLandscape ? 20 : 24,
                            onSelected: (value) async {
                              if (value == 'configuracoes') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ConfiguracoesPage(),
                                  ),
                                );
                              } else if (value == 'limpar_dados') {
                                final confirmar = await confirmarAcao(
                                  context,
                                  titulo: 'Limpar dados',
                                  mensagem:
                                      'Isso removerá todos os botões personalizados de ${perfilAtivo?.nome}. Deseja continuar?',
                                  textoConfirmar: 'Limpar',
                                  icone: Icons.cleaning_services_rounded,
                                );

                                if (confirmar && context.mounted) {
                                  await _limparDadosSalvos();
                                  setState(() {
                                    categorias.forEach((categoria, botoes) {
                                      botoes.removeWhere(
                                        (botao) => !botao.isFixo,
                                      );
                                    });
                                  });
                                  if (!context.mounted) return;
                                  mostrarAviso(
                                    context,
                                    'Dados limpos.',
                                    tipo: TipoAviso.sucesso,
                                  );
                                }
                              } else if (value == 'trocar_perfil') {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SelecaoPerfilPage(),
                                  ),
                                );
                              } else if (value == 'logout') {
                                final confirmar = await confirmarAcao(
                                  context,
                                  titulo: 'Sair',
                                  mensagem:
                                      'Deseja realmente sair da sua conta?',
                                  textoConfirmar: 'Sair',
                                  icone: Icons.logout_rounded,
                                );

                                if (confirmar && context.mounted) {
                                  try {
                                    await context.read<AuthService>().logout();
                                    if (!context.mounted) return;
                                    mostrarAviso(
                                      context,
                                      'Você saiu da sua conta.',
                                      tipo: TipoAviso.sucesso,
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    mostrarAviso(
                                      context,
                                      'Erro ao sair da conta: $e',
                                      tipo: TipoAviso.erro,
                                    );
                                  }
                                }
                              }
                            },
                            itemBuilder:
                                (context) => [
                                  const PopupMenuItem(
                                    value: 'configuracoes',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.settings,
                                          color: Colors.indigo,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Configurações'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'trocar_perfil',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.swap_horiz,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Trocar Perfil'),
                                      ],
                                    ),
                                  ),
                                ],
                          ),
                      ],
                      bottom: PreferredSize(
                        preferredSize: Size.fromHeight(isLandscape ? 40 : 48),
                        child: Container(
                          color: Colors.white,
                          child: barraCategorias,
                        ),
                      ),
                    ),
            body: envolverCorpo(
              _comBarraFala(
                isLandscape ? Orientation.landscape : Orientation.portrait,
                LayoutBuilder(
                  builder: (context, constraints) {
                    final orientation = MediaQuery.of(context).orientation;
                    final tablet = _ehTablet(context);

                    // Tablet: categorias lado a lado, em vez de uma por linha
                    if (tablet) {
                      return _buildCategoriasTablet(modoDaltonismo);
                    }

                    final crossAxisCount = _colunas(
                      constraints.maxWidth - 16,
                      orientation,
                      tablet,
                    );

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: categorias.length,
                      itemBuilder: (context, index) {
                        final categoria = categorias.keys.elementAt(index);
                        final botoes = categorias[categoria]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTituloCategoria(categoria, orientation),
                            botoes.isEmpty
                                ? _buildCategoriaVazia()
                                : Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 0,
                                      maxHeight: double.infinity,
                                    ),
                                    child: LayoutBuilder(
                                      builder: (context, box) {
                                        return GridView.builder(
                                          padding: EdgeInsets.zero,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: crossAxisCount,
                                                childAspectRatio: _proporcao(
                                                  orientation,
                                                  tablet,
                                                ),
                                                crossAxisSpacing:
                                                    tablet
                                                        ? 8
                                                        : (orientation ==
                                                                Orientation
                                                                    .portrait
                                                            ? 10
                                                            : 6),
                                                mainAxisSpacing:
                                                    tablet
                                                        ? 8
                                                        : (orientation ==
                                                                Orientation
                                                                    .portrait
                                                            ? 10
                                                            : 6),
                                              ),
                                          itemCount: botoes.length,
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemBuilder:
                                              (_, i) => _buildBotaoComunicacao(
                                                botoes[i],
                                                orientation,
                                                _corDoBotao(
                                                  categoria,
                                                  botoes[i],
                                                  modoDaltonismo,
                                                ),
                                                tablet: tablet,
                                              ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // A caixa de fala fica fixa no topo, para a frase continuar visível
  // enquanto a criança rola até os próximos botões
  Widget _comBarraFala(Orientation orientation, Widget botoes) {
    return Column(
      children: [_buildBarraFala(orientation), Expanded(child: botoes)],
    );
  }

  Widget _buildBarraFala(Orientation orientation) {
    return Container(
      width: double.infinity,
      margin:
          orientation == Orientation.portrait
              ? const EdgeInsets.all(8.0)
              : const EdgeInsets.fromLTRB(8, 4, 8, 2),
      padding: EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: orientation == Orientation.portrait ? 4.0 : 0.0,
      ),
      decoration: BoxDecoration(
        color: Colors.white60,
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(8.0),
      ),
      // Altura mínima fixa: a tela não "pula" quando o botão de limpar surge
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: orientation == Orientation.portrait ? 48 : 40,
        ),
        child: Row(
          children: [
            Expanded(
              // Frase longa rola de lado, mostrando sempre a última palavra
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Text(
                    _frase.isEmpty
                        ? 'Clique em um botão para falar...'
                        : _frase.join(' '),
                    style: TextStyle(
                      fontSize: orientation == Orientation.portrait ? 18 : 16,
                      fontWeight: FontWeight.w500,
                      color: _frase.isEmpty ? Colors.grey[600] : Colors.black87,
                    ),
                  ),
                ),
              ),
            ),
            if (_frase.isNotEmpty)
              IconButton(
                onPressed: _limparTexto,
                tooltip: 'Limpar',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: Icon(Icons.clear, color: Colors.grey[600]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTituloCategoria(String categoria, Orientation orientation) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12.0,
        orientation == Orientation.portrait
            ? (categoria == categorias.keys.first ? 8 : 0)
            : 2,
        12.0,
        orientation == Orientation.portrait ? 8 : 2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              categoria,
              style: TextStyle(
                fontSize: orientation == Orientation.portrait ? 20 : 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Imagem do botão: asset, URL ou arquivo local
  Widget _buildImagemBotao(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      // Se a figura ainda não foi adicionada, o botão segue funcionando
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder:
            (context, error, stack) =>
                const Icon(Icons.image_not_supported_outlined, size: 40),
      );
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder:
            (context, error, stack) =>
                const Icon(Icons.broken_image, color: Colors.black38),
      );
    }
    return Image.file(
      File(imagePath),
      fit: BoxFit.contain,
      errorBuilder:
          (context, error, stack) =>
              const Icon(Icons.broken_image, color: Colors.black38),
    );
  }

  Widget _buildCategoriaVazia() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        'Ainda não há botões nesta categoria.\nToque no + para adicionar botões aqui.',
        style: TextStyle(fontSize: 18, color: Colors.black),
      ),
    );
  }

  // Nas categorias fixas, todo botão usa a cor da paleta ativa. Nas
  // personalizadas, usa a própria cor, adaptada no modo daltonismo.
  Color _corDoBotao(String categoria, BotaoAAC btn, bool modoDaltonismo) {
    if (categoriasFixas.contains(categoria)) {
      return corDasCategorias[categoria] ?? btn.color;
    }
    return modoDaltonismo
        ? PaletaAcessivel.paraDaltonismo(btn.color)
        : btn.color;
  }

  static const double _larguraBotaoTablet = 150;
  static const double _espacoTablet = 8;

  static const double _paddingBloco = 10;
  static const double _bordaBloco = 1.5;
  static const double _espacoBlocos = 12;
  static const double _larguraMinTablet = 120;
  static const double _larguraMaxTablet = 200;
  static const double _pesoAltura = 400;

  // Tablet: cada categoria é um bloco colorido, e os blocos são distribuídos
  // em linhas que fecham a largura da tela. Todos os blocos tentam ter a mesma
  // altura (2 linhas de botões) e o programa escolhe quais ficam juntos em
  // cada linha, para os botões crescerem pouco e não sobrar espaço.
  Widget _buildCategoriasTablet(bool modoDaltonismo) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, box) {
                final entradas = categorias.entries.toList();
                final linhas = _distribuirBlocos(
                  box.maxWidth,
                  entradas.map((e) => e.value.length).toList(),
                );

                return Column(
                  children: [
                    for (final linha in linhas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: _espacoBlocos),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (
                                var j = 0;
                                j < linha.indices.length;
                                j++
                              ) ...[
                                if (j > 0) const SizedBox(width: _espacoBlocos),
                                SizedBox(
                                  width: linha.larguraBloco(j),
                                  child: KeyedSubtree(
                                    key: _categoryKeys.putIfAbsent(
                                      entradas[linha.indices[j]].key,
                                      () => GlobalKey(),
                                    ),
                                    child: _buildBlocoCategoria(
                                      entradas[linha.indices[j]].key,
                                      entradas[linha.indices[j]].value,
                                      modoDaltonismo,
                                      linha.larguraCelula,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Decide quantas colunas cada bloco usa e quais blocos dividem a mesma linha.
  // Tenta blocos de 2 linhas de botões e, se a tela for estreita, de mais
  // linhas (blocos mais estreitos e altos).
  List<_LinhaBlocos> _distribuirBlocos(double largura, List<int> contagens) {
    // Compara várias alturas de bloco e fica com a que menos desperdiça espaço
    _PlanoBlocos? melhor;
    for (final linhasDeBotoes in const [2, 3, 4, 6, 8, 12]) {
      final plano = _planejarLinhas(largura, contagens, linhasDeBotoes);
      if (plano != null && (melhor == null || plano.custo < melhor.custo)) {
        melhor = plano;
      }
    }
    if (melhor != null) return melhor.linhas;

    // Tela muito estreita: um bloco por linha
    return [
      for (var i = 0; i < contagens.length; i++)
        _LinhaBlocos([i], [3], _larguraMinTablet, _paddingBloco),
    ];
  }

  _PlanoBlocos? _planejarLinhas(
    double largura,
    List<int> contagens,
    int linhasDeBotoes,
  ) {
    const alvo = _larguraBotaoTablet;
    final maxColunas =
        ((largura - 2 * _paddingBloco + _espacoTablet) /
                (_larguraMinTablet + _espacoTablet))
            .floor();
    if (maxColunas < 2) return null;

    final colunas = [
      for (final n in contagens)
        (n / linhasDeBotoes).ceil().clamp(2, maxColunas),
    ];

    // Linhas de botões que cada bloco ocupa com essas colunas
    final alturas = [
      for (var k = 0; k < contagens.length; k++)
        contagens[k] == 0 ? 1 : (contagens[k] / colunas[k]).ceil(),
    ];

    final total = contagens.length;
    final custo = List<double>.filled(total + 1, double.infinity);
    final proximo = List<int>.filled(total + 1, -1);
    custo[total] = 0;

    for (var i = total - 1; i >= 0; i--) {
      var somaColunas = 0;
      for (var j = i; j < total; j++) {
        somaColunas += colunas[j];
        final blocos = j - i + 1;
        final fixo =
            blocos * 2 * _paddingBloco +
            (blocos - 1) * _espacoBlocos +
            (somaColunas - blocos) * _espacoTablet;
        final w = (largura - fixo) / somaColunas;
        if (w < _larguraMinTablet) break;

        // Penaliza o desvio do tamanho ideal; passar do máximo custa mais,
        // porque a linha ficaria com espaço sobrando.
        final desvio = w - alvo;
        var c =
            w > _larguraMaxTablet
                ? desvio * desvio + (w - _larguraMaxTablet) * 100
                : desvio * desvio;

        // Blocos vizinhos de alturas diferentes deixam vazio dentro da caixa
        var maiorAltura = 0;
        for (var k = i; k <= j; k++) {
          if (alturas[k] > maiorAltura) maiorAltura = alturas[k];
        }
        for (var k = i; k <= j; k++) {
          c += _pesoAltura * (maiorAltura - alturas[k]) * colunas[k];
        }

        if (custo[j + 1] + c < custo[i]) {
          custo[i] = custo[j + 1] + c;
          proximo[i] = j + 1;
        }
      }
    }

    if (custo[0].isInfinite) return null;

    final linhas = <_LinhaBlocos>[];
    var i = 0;
    while (i < total) {
      final j = proximo[i];
      final indices = [for (var k = i; k < j; k++) k];
      final cols = [for (var k = i; k < j; k++) colunas[k]];
      final somaColunas = cols.fold<int>(0, (a, b) => a + b);
      final blocos = indices.length;
      final fixo =
          blocos * 2 * _paddingBloco +
          (blocos - 1) * _espacoBlocos +
          (somaColunas - blocos) * _espacoTablet;
      final w = ((largura - fixo) / somaColunas).clamp(
        _larguraMinTablet,
        _larguraMaxTablet,
      );
      linhas.add(_LinhaBlocos(indices, cols, w.toDouble(), _paddingBloco));
      i = j;
    }
    return _PlanoBlocos(custo[0], linhas);
  }

  Widget _buildBlocoCategoria(
    String categoria,
    List<BotaoAAC> botoes,
    bool modoDaltonismo,
    double larguraCelula,
  ) {
    final corBloco =
        botoes.isEmpty
            ? Colors.indigo
            : _corDoBotao(categoria, botoes.first, modoDaltonismo);
    final altura = larguraCelula / _proporcao(Orientation.landscape, true);

    return Container(
      // O contorno também ocupa espaço: o total (folga + contorno) é
      // _paddingBloco, que é o valor usado no cálculo das larguras
      padding: const EdgeInsets.all(_paddingBloco - _bordaBloco),
      decoration: BoxDecoration(
        color: corBloco.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: corBloco.withValues(alpha: 0.45),
          width: _bordaBloco,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              categoria,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (botoes.isEmpty)
            const Text(
              'Ainda não há botões.\nToque no + para adicionar.',
              style: TextStyle(fontSize: 15),
            )
          else
            Wrap(
              spacing: _espacoTablet,
              runSpacing: _espacoTablet,
              children: [
                for (final botao in botoes)
                  SizedBox(
                    // Folga mínima para o arredondamento não quebrar a linha
                    width: larguraCelula - 0.05,
                    height: altura,
                    child: _buildBotaoTablet(
                      botao,
                      _corDoBotao(categoria, botao, modoDaltonismo),
                      PaletaAcessivel.textoSobre(
                        _corDoBotao(categoria, botao, modoDaltonismo),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Botão de tablet: a célula da grade define o tamanho. A figura ocupa quase
  // todo o botão e o texto fica pequeno embaixo, como no modelo.
  Widget _buildBotaoTablet(BotaoAAC btn, Color cor, Color corConteudo) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: cor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
      ),
      onPressed: () => falarPalavra(btn.label),
      onLongPress: () => _mostrarDialogoExcluirBotao(btn),
      child: Column(
        children: [
          Expanded(
            child:
                btn.imagePath != null
                    ? _buildImagemBotao(btn.imagePath!)
                    : FittedBox(
                      fit: BoxFit.contain,
                      child: Icon(
                        btn.icon ?? Icons.help_outline,
                        size: 80,
                        color: corConteudo,
                      ),
                    ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              btn.label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: corConteudo,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotaoComunicacao(
    BotaoAAC btn,
    Orientation orientation,
    Color cor, {
    bool tablet = false,
  }) {
    final corConteudo = PaletaAcessivel.textoSobre(cor);

    if (tablet) return _buildBotaoTablet(btn, cor, corConteudo);

    final double cardMaxHeight =
        orientation == Orientation.portrait ? 150 : 120;

    return SizedBox(
      height: cardMaxHeight,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: cor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(6),
        ),
        onPressed: () => falarPalavra(btn.label),
        onLongPress: () => _mostrarDialogoExcluirBotao(btn),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // IMAGEM OU ÍCONE: encolhe em botões pequenos, em vez de cortar
            Flexible(
              flex: 3,
              child: SizedBox(
                height: orientation == Orientation.portrait ? 60 : 45,
                child:
                    btn.imagePath != null
                        ? _buildImagemBotao(btn.imagePath!)
                        : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Icon(
                            btn.icon ?? Icons.help_outline,
                            size: orientation == Orientation.portrait ? 34 : 28,
                            color: corConteudo,
                          ),
                        ),
              ),
            ),

            const SizedBox(height: 4),

            // TEXTO: também encolhe junto com o botão
            Flexible(
              flex: 2,
              child: SizedBox(
                height: orientation == Orientation.portrait ? 40 : 28,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    btn.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: orientation == Orientation.portrait ? 18 : 14,
                      fontWeight: FontWeight.w600,
                      color: corConteudo,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Resultado do planejamento: as linhas e o custo (quanto menor, menos espaço
// desperdiçado e mais perto do tamanho ideal de botão).
class _PlanoBlocos {
  final double custo;
  final List<_LinhaBlocos> linhas;

  const _PlanoBlocos(this.custo, this.linhas);
}

// Uma linha de blocos de categoria no tablet: quais blocos, quantas colunas de
// botões cada um usa e a largura de cada botão.
class _LinhaBlocos {
  final List<int> indices;
  final List<int> colunas;
  final double larguraCelula;
  final double padding;

  const _LinhaBlocos(
    this.indices,
    this.colunas,
    this.larguraCelula,
    this.padding,
  );

  double larguraBloco(int posicao) {
    final c = colunas[posicao];
    return c * larguraCelula + (c - 1) * 8 + 2 * padding;
  }
}
