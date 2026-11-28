import 'package:flutter/material.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/models/classe_palavra.dart';
import 'package:projeto/pages/configuracoes_page.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/pages/selecao_perfil_page.dart';
import 'package:projeto/services/acessibilidade_service.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/widgets/dialogo_novo_botao.dart';
import 'package:projeto/widgets/dialogo_pin.dart';
import 'package:projeto/services/perfil_service.dart';
import 'package:projeto/services/tts_service.dart';
import 'package:projeto/utils/paleta_acessivel.dart';
import 'package:projeto/widgets/avisos.dart';
import 'package:projeto/widgets/grade_preenchida.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:collection';
import 'dart:math' as math;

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
  late final TtsService _tts;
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
    ...PaletaAcessivel.categoriasFixasPadrao,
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

  // Botão fixo (predefinido): cor pela classe da palavra e figura (caminho
  // completo, para a varredura de assets dos testes encontrar o arquivo)
  BotaoAAC _botaoFixo(String label, String imagem, ClassePalavra classe) {
    return BotaoAAC(
      label,
      null,
      PaletaAcessivel.corDaClasse(classe, false),
      isFixo: true,
      imagePath: imagem,
      classe: classe,
    );
  }

  @override
  void initState() {
    super.initState();
    _tts = context.read<TtsService>();

    _aplicarPaletaCategoriasFixas(
      context.read<AcessibilidadeService>().modoDaltonismo,
    );

    // Inicializa as categorias em ordem fixa
    categorias.addAll({
      'Núcleo': [
        _botaoFixo('Eu', 'assets/imagens/eu.png', ClassePalavra.pessoa),
        _botaoFixo('você', 'assets/imagens/voce.png', ClassePalavra.pessoa),
        _botaoFixo('quero', 'assets/imagens/quero.png', ClassePalavra.verbo),
        _botaoFixo('mais', 'assets/imagens/mais.png', ClassePalavra.descritor),
        _botaoFixo('não', 'assets/imagens/nao.png', ClassePalavra.negacao),
        _botaoFixo('sim', 'assets/imagens/sim.png', ClassePalavra.social),
        _botaoFixo('ajuda', 'assets/imagens/ajuda.png', ClassePalavra.verbo),
        _botaoFixo('parar', 'assets/imagens/pare.png', ClassePalavra.verbo),
        _botaoFixo('acabou', 'assets/imagens/acabou.png', ClassePalavra.verbo),
        _botaoFixo('gosto', 'assets/imagens/gosto.png', ClassePalavra.verbo),
        _botaoFixo('isso', 'assets/imagens/isso.png', ClassePalavra.pessoa),
        _botaoFixo('ir', 'assets/imagens/ir.png', ClassePalavra.verbo),
      ],
      'Pessoas': [
        _botaoFixo('mamãe', 'assets/imagens/mamae.png', ClassePalavra.pessoa),
        _botaoFixo('papai', 'assets/imagens/papai.png', ClassePalavra.pessoa),
        _botaoFixo('vovó', 'assets/imagens/vovo.png', ClassePalavra.pessoa),
        _botaoFixo(
          'professor',
          'assets/imagens/professor.png',
          ClassePalavra.pessoa,
        ),
        _botaoFixo('amigo', 'assets/imagens/amigo.png', ClassePalavra.pessoa),
      ],
      'Necessidades': [
        _botaoFixo('comer', 'assets/imagens/comer.png', ClassePalavra.verbo),
        _botaoFixo('beber', 'assets/imagens/beber.png', ClassePalavra.verbo),
        _botaoFixo('dormir', 'assets/imagens/dormir.png', ClassePalavra.verbo),
        _botaoFixo(
          'banheiro',
          'assets/imagens/banheiro.png',
          ClassePalavra.substantivo,
        ),
      ],
      'Sentimentos': [
        _botaoFixo(
          'feliz',
          'assets/imagens/feliz.png',
          ClassePalavra.descritor,
        ),
        _botaoFixo(
          'triste',
          'assets/imagens/triste.png',
          ClassePalavra.descritor,
        ),
        _botaoFixo(
          'com raiva',
          'assets/imagens/nervoso.png',
          ClassePalavra.descritor,
        ),
        _botaoFixo(
          'com medo',
          'assets/imagens/medo.png',
          ClassePalavra.descritor,
        ),
        _botaoFixo(
          'cansado',
          'assets/imagens/cansado.png',
          ClassePalavra.descritor,
        ),
        _botaoFixo(
          'com dor',
          'assets/imagens/dor.png',
          ClassePalavra.descritor,
        ),
      ],
      'Coisas e lugares': [
        _botaoFixo(
          'água',
          'assets/imagens/agua.png',
          ClassePalavra.substantivo,
        ),
        _botaoFixo(
          'leite',
          'assets/imagens/leite.png',
          ClassePalavra.substantivo,
        ),
        _botaoFixo(
          'brinquedo',
          'assets/imagens/brinquedo.png',
          ClassePalavra.substantivo,
        ),
        _botaoFixo(
          'bola',
          'assets/imagens/bola.png',
          ClassePalavra.substantivo,
        ),
        _botaoFixo(
          'casa',
          'assets/imagens/casa.png',
          ClassePalavra.substantivo,
        ),
        _botaoFixo(
          'escola',
          'assets/imagens/escola.png',
          ClassePalavra.substantivo,
        ),
      ],
      'Social': [
        _botaoFixo('oi', 'assets/imagens/oi.png', ClassePalavra.social),
        _botaoFixo('tchau', 'assets/imagens/tchau.png', ClassePalavra.social),
        _botaoFixo(
          'obrigado',
          'assets/imagens/obrigado.png',
          ClassePalavra.social,
        ),
        _botaoFixo(
          'por favor',
          'assets/imagens/porfavor.png',
          ClassePalavra.social,
        ),
        _botaoFixo(
          'desculpa',
          'assets/imagens/desculpa.png',
          ClassePalavra.social,
        ),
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
    _tts.parar();
    tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Aplica a paleta (normal ou daltonismo) nas categorias fixas
  void _aplicarPaletaCategoriasFixas(bool modoDaltonismo) {
    corDasCategorias.addAll(
      modoDaltonismo
          ? PaletaAcessivel.categoriasFixasDaltonismo
          : PaletaAcessivel.categoriasFixasPadrao,
    );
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
      // 550, e não 600: deitado, a barra de tarefas do sistema reduz a altura
      // de tablets pequenos (Lenovo Tab M9: 576). Celulares ficam abaixo de 500.
      MediaQuery.sizeOf(context).shortestSide >= 550;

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
    // A palavra espera a vez de ser falada; se for ignorada, não acumula
    if (!_tts.enfileirar(palavra)) return;

    setState(() => _frase.add(palavra));
    // Cada palavra nova reinicia a contagem para a caixa limpar sozinha
    _timerLimparFrase?.cancel();
    _timerLimparFrase = Timer(_tempoParaLimpar, _limparTexto);
  }

  void _limparTexto() {
    _timerLimparFrase?.cancel();
    if (!mounted) return;
    _tts.parar();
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

  Future<void> mostrarDialogoAdicionarBotao() async {
    final novo = await showDialog<NovoBotao>(
      context: context,
      builder:
          (_) => DialogoNovoBotao(
            categorias: () => categorias.keys.toList(),
            criarCategoria: _mostrarDialogoCriarCategoria,
            modoDaltonismo:
                context.read<AcessibilidadeService>().modoDaltonismo,
          ),
    );
    if (novo == null || !mounted) return;

    // Garantir Tabs antes de alterar UI
    _updateTabControllerIfNeeded(
      preferIndex: categorias.keys.toList().indexOf(novo.categoria),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      _scrollController.jumpTo(0);
      setState(() => categorias[novo.categoria]!.add(novo.botao));

      await _salvarBotoesPersonalizados();

      if (!mounted) return;
      mostrarAviso(
        context,
        'Botão "${novo.botao.label}" criado!',
        tipo: TipoAviso.sucesso,
      );
    });
    // O retorno do diálogo não agenda um quadro por si só
    WidgetsBinding.instance.scheduleFrame();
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

                    final double espaco =
                        orientation == Orientation.portrait ? 10 : 6;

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
                                  child: GradePreenchida(
                                    colunas: crossAxisCount,
                                    alturaLinha:
                                        (constraints.maxWidth -
                                            16 -
                                            espaco * (crossAxisCount - 1)) /
                                        crossAxisCount /
                                        _proporcao(orientation, tablet),
                                    espaco: espaco,
                                    children: [
                                      for (final botao in botoes)
                                        _buildBotaoComunicacao(
                                          botao,
                                          orientation,
                                          _corDoBotao(
                                            categoria,
                                            botao,
                                            modoDaltonismo,
                                          ),
                                        ),
                                    ],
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

  // A cor segue a classe da palavra (chave de Fitzgerald). Botões criados
  // antes disso usam a cor da categoria fixa ou a própria cor.
  Color _corDoBotao(String categoria, BotaoAAC btn, bool modoDaltonismo) {
    final classe =
        btn.classe ?? PaletaAcessivel.classeDasCategoriasFixas[categoria];
    if (classe != null) {
      return PaletaAcessivel.corDaClasse(classe, modoDaltonismo);
    }
    return modoDaltonismo
        ? PaletaAcessivel.paraDaltonismo(btn.color)
        : btn.color;
  }

  // Botão branco precisa de contorno para aparecer no fundo claro
  BorderSide? _contorno(Color cor) =>
      cor.toARGB32() == 0xFFFFFFFF
          ? const BorderSide(color: Color(0xFF9E9E9E), width: 1.5)
          : null;

  static const double _larguraBotaoTablet = 150;
  static const double _espacoTablet = 8;

  static const double _paddingBloco = 10;
  static const double _bordaBloco = 1.5;
  static const double _espacoBlocos = 12;
  static const double _larguraMinTablet = 120;

  // Tablet: cada categoria é um bloco colorido, e os blocos são distribuídos
  // em linhas que fecham a largura da tela. Blocos da mesma linha têm a mesma
  // altura, e os botões se esticam para não sobrar espaço vazio. O programa
  // escolhe quais blocos ficam juntos e quantas colunas cada um usa para os
  // botões ficarem o mais perto possível do tamanho ideal.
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
                                      linha.alturaCelula,
                                      linha.colunas[j],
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

  // Decide quantas colunas cada bloco usa e quais blocos dividem a mesma linha
  List<_LinhaBlocos> _distribuirBlocos(double largura, List<int> contagens) {
    final total = contagens.length;
    final custo = List<double>.filled(total + 1, double.infinity);
    final escolha = List<_LinhaBlocos?>.filled(total, null);
    custo[total] = 0;

    for (var i = total - 1; i >= 0; i--) {
      for (var j = i; j < total; j++) {
        // Tenta várias alturas de linha, em número de fileiras de botões
        for (var fileiras = 1; fileiras <= 12; fileiras++) {
          final (linha, c) = _avaliarLinha(largura, contagens, i, j, fileiras);
          if (linha != null && custo[j + 1] + c < custo[i]) {
            custo[i] = custo[j + 1] + c;
            escolha[i] = linha;
          }
        }
      }
    }

    final linhas = <_LinhaBlocos>[];
    var i = 0;
    while (i < total) {
      // Tela muito estreita: um bloco por linha
      final linha =
          escolha[i] ??
          _LinhaBlocos(
            [i],
            [2],
            (largura - 2 * _paddingBloco - _espacoTablet) / 2,
            _paddingBloco,
          );
      linhas.add(linha);
      i += linha.indices.length;
    }
    return linhas;
  }

  // Monta a linha com os blocos de [i] a [j] e mede o quanto os botões, já
  // esticados, se afastam do tamanho ideal
  (_LinhaBlocos?, double) _avaliarLinha(
    double largura,
    List<int> contagens,
    int i,
    int j,
    int fileiras,
  ) {
    final indices = [for (var k = i; k <= j; k++) k];
    // No mínimo 2 colunas, para o título caber no bloco
    final colunas = [
      for (final k in indices) math.max(2, (contagens[k] / fileiras).ceil()),
    ];
    final somaColunas = colunas.fold<int>(0, (a, b) => a + b);
    final fixo =
        indices.length * 2 * _paddingBloco +
        (indices.length - 1) * _espacoBlocos +
        (somaColunas - indices.length) * _espacoTablet;
    final w = (largura - fixo) / somaColunas;
    if (w < _larguraMinTablet) return (null, 0);

    final linha = _LinhaBlocos(indices, colunas, w, _paddingBloco);
    final porBloco = [
      for (var p = 0; p < indices.length; p++)
        GradePreenchida.fileiras(contagens[indices[p]], colunas[p]),
    ];
    final maiorAltura = porBloco.fold<int>(
      1,
      (maior, f) => math.max(maior, f.length),
    );
    final alturaLinha =
        maiorAltura * linha.alturaCelula + (maiorAltura - 1) * _espacoTablet;
    const alturaIdeal = _larguraBotaoTablet / 0.95;

    var custo = 0.0;
    for (var p = 0; p < indices.length; p++) {
      final f = porBloco[p];
      if (f.isEmpty) continue;
      final altura = (alturaLinha - (f.length - 1) * _espacoTablet) / f.length;
      final interna = colunas[p] * w + (colunas[p] - 1) * _espacoTablet;
      for (final quantos in f) {
        final l = (interna - (quantos - 1) * _espacoTablet) / quantos;
        custo +=
            quantos *
            (math.pow(l - _larguraBotaoTablet, 2) +
                math.pow(altura - alturaIdeal, 2));
      }
    }
    return (linha, custo);
  }

  Widget _buildBlocoCategoria(
    String categoria,
    List<BotaoAAC> botoes,
    bool modoDaltonismo,
    double alturaCelula,
    int colunas,
  ) {
    final corCategoria =
        categoriasFixas.contains(categoria)
            ? corDasCategorias[categoria]!
            : botoes.isEmpty
            ? Colors.indigo
            : _corDoBotao(categoria, botoes.first, modoDaltonismo);
    // Categoria neutra (branca) usa cinza para o bloco continuar visível
    final corBloco =
        _contorno(corCategoria) == null ? corCategoria : Colors.blueGrey;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              categoria,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (botoes.isEmpty)
            const Text(
              'Ainda não há botões.\nToque no + para adicionar.',
              style: TextStyle(fontSize: 15),
            )
          else
            // Ocupa toda a altura do bloco, igual à do vizinho mais alto
            Expanded(
              child: GradePreenchida(
                colunas: colunas,
                alturaLinha: alturaCelula,
                espaco: _espacoTablet,
                preencherAltura: true,
                children: [
                  for (final botao in botoes)
                    _buildBotaoTablet(
                      botao,
                      _corDoBotao(categoria, botao, modoDaltonismo),
                      PaletaAcessivel.textoSobre(
                        _corDoBotao(categoria, botao, modoDaltonismo),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  bool _semFigura(BotaoAAC btn) => btn.imagePath == null && btn.icon == null;

  Widget _palavraGrande(String texto, Color cor) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          texto,
          maxLines: 1,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: cor,
          ),
        ),
      ),
    );
  }

  // Botão de tablet: a célula da grade define o tamanho. A figura ocupa quase
  // todo o botão e o texto fica pequeno embaixo, como no modelo.
  Widget _buildBotaoTablet(BotaoAAC btn, Color cor, Color corConteudo) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: cor,
        side: _contorno(cor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
      ),
      onPressed: () => falarPalavra(btn.label),
      onLongPress: () => _mostrarDialogoExcluirBotao(btn),
      child:
          _semFigura(btn)
              ? _palavraGrande(btn.label, corConteudo)
              : Column(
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
          side: _contorno(cor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(6),
        ),
        onPressed: () => falarPalavra(btn.label),
        onLongPress: () => _mostrarDialogoExcluirBotao(btn),
        child:
            _semFigura(btn)
                ? _palavraGrande(btn.label, corConteudo)
                : Column(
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
                                    size:
                                        orientation == Orientation.portrait
                                            ? 34
                                            : 28,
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
                              fontSize:
                                  orientation == Orientation.portrait ? 18 : 14,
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

  // Botões muito largos não ficam mais altos por isso
  double get alturaCelula => math.min(larguraCelula, 200) / 0.95;

  double larguraBloco(int posicao) {
    final c = colunas[posicao];
    return c * larguraCelula + (c - 1) * 8 + 2 * padding;
  }
}
