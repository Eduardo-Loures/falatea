import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:projeto/models/botao_aac_model.dart';
import 'package:projeto/models/classe_palavra.dart';
import 'package:projeto/pages/ajuda_pictogramas_page.dart';
import 'package:projeto/services/cloudinary_service.dart';
import 'package:projeto/utils/paleta_acessivel.dart';

/// O que o diálogo devolve: o botão pronto e a categoria escolhida
typedef NovoBotao = ({BotaoAAC botao, String categoria});

/// Criação de um botão de comunicação, com prévia de como ele vai ficar
class DialogoNovoBotao extends StatefulWidget {
  /// Nomes das categorias no momento (muda quando uma nova é criada)
  final List<String> Function() categorias;

  /// Abre a criação de categoria e chama o retorno se uma for criada
  final void Function(VoidCallback aoCriar) criarCategoria;

  final bool modoDaltonismo;

  const DialogoNovoBotao({
    super.key,
    required this.categorias,
    required this.criarCategoria,
    required this.modoDaltonismo,
  });

  @override
  State<DialogoNovoBotao> createState() => _DialogoNovoBotaoState();
}

class _DialogoNovoBotaoState extends State<DialogoNovoBotao> {
  final _texto = TextEditingController();
  late String _categoria = widget.categorias().first;

  // Nula enquanto não for escolhida: acompanha a categoria
  ClassePalavra? _classeEscolhida;
  bool _enviando = false;
  String? _imagem;
  String? _erroTexto;
  String? _erroImagem;

  ClassePalavra get _classe =>
      _classeEscolhida ??
      PaletaAcessivel.classeDasCategoriasFixas[_categoria] ??
      ClassePalavra.substantivo;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _escolherImagem() async {
    final escolhida = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (escolhida == null || !mounted) return;

    setState(() {
      _enviando = true;
      _erroImagem = null;
    });

    try {
      final url = await CloudinaryService.enviarImagem(
        File(escolhida.path),
        pasta: 'botoes',
      );
      if (mounted) setState(() => _imagem = url);
    } catch (e) {
      debugPrint('Erro ao enviar imagem: $e');
      if (mounted) {
        setState(
          () =>
              _erroImagem =
                  'Não foi possível enviar a imagem. Tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _criar() {
    final texto = _texto.text.trim();
    if (texto.isEmpty) {
      setState(() => _erroTexto = 'Digite o texto do botão');
      return;
    }

    final botao = BotaoAAC(
      texto,
      null,
      PaletaAcessivel.corDaClasse(_classe, false),
      imagePath: _imagem,
      classe: _classe,
    );
    Navigator.pop<NovoBotao>(context, (botao: botao, categoria: _categoria));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Novo botão'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _previa()),
              const SizedBox(height: 16),

              TextField(
                controller: _texto,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() => _erroTexto = null),
                decoration: InputDecoration(
                  labelText: 'Texto do botão',
                  helperText: 'É o que o app vai falar',
                  errorText: _erroTexto,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              _titulo('Figura'),
              ..._secaoFigura(),

              _titulo(
                'Categoria',
                acao: TextButton.icon(
                  onPressed:
                      () => widget.criarCategoria(() {
                        if (!mounted) return;
                        // A categoria recém-criada já fica escolhida
                        setState(() => _categoria = widget.categorias().last);
                      }),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nova'),
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final nome in widget.categorias())
                    ChoiceChip(
                      label: Text(nome),
                      selected: nome == _categoria,
                      onSelected: (_) => setState(() => _categoria = nome),
                    ),
                ],
              ),

              _titulo('Tipo de palavra'),
              const Text(
                'Define a cor do botão (padrão Fitzgerald).',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final classe in ClassePalavra.values) _opcaoCor(classe),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: _enviando ? null : _criar,
          icon: const Icon(Icons.check),
          label: const Text('Criar'),
          style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
        ),
      ],
    );
  }

  Widget _titulo(String texto, {Widget? acao}) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          if (acao != null) acao,
        ],
      ),
    );
  }

  // Mostra o botão como ele vai aparecer na prancha
  Widget _previa() {
    final cor = PaletaAcessivel.corDaClasse(_classe, widget.modoDaltonismo);
    final corTexto = PaletaAcessivel.textoSobre(cor);
    final texto = _texto.text.trim();
    final rotulo = texto.isEmpty ? 'Seu botão' : texto;

    return Semantics(
      label: 'Prévia do botão',
      child: ExcludeSemantics(
        child: Container(
          width: 130,
          height: 136,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black26),
          ),
          child: Column(
            children: [
              if (_imagem != null)
                Expanded(
                  child: Image.network(
                    _imagem!,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (context, error, stack) =>
                            Icon(Icons.broken_image, color: corTexto),
                  ),
                ),
              // Sem figura, a própria palavra ocupa o botão
              if (_imagem == null)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        rotulo,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: corTexto,
                        ),
                      ),
                    ),
                  ),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rotulo,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: corTexto,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _secaoFigura() {
    return [
      OutlinedButton.icon(
        onPressed: _enviando ? null : _escolherImagem,
        icon:
            _enviando
                ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                : const Icon(Icons.add_photo_alternate),
        label: Text(
          _enviando
              ? 'Enviando imagem...'
              : (_imagem == null ? 'Escolher da galeria' : 'Trocar imagem'),
        ),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      ),
      if (_imagem != null)
        TextButton.icon(
          onPressed: () => setState(() => _imagem = null),
          icon: const Icon(Icons.close, size: 18),
          label: const Text('Remover imagem'),
        ),
      if (_erroImagem != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _erroImagem!,
            style: TextStyle(color: Colors.red[700], fontSize: 13),
          ),
        ),
      const SizedBox(height: 8),
      // Atalho para o passo a passo, que também fica em Configurações
      Material(
        color: Colors.indigo[50],
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(Icons.help_outline, color: Colors.indigo[700]),
          title: const Text(
            'Como baixar mais pictogramas',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          subtitle: const Text(
            'Passo a passo no site do ARASAAC. Também em Configurações.',
            style: TextStyle(fontSize: 13),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap:
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AjudaPictogramasPage()),
              ),
        ),
      ),
    ];
  }

  Widget _opcaoCor(ClassePalavra classe) {
    return ChoiceChip(
      showCheckmark: false,
      avatar: Container(
        decoration: BoxDecoration(
          color: PaletaAcessivel.corDaClasse(classe, widget.modoDaltonismo),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black54),
        ),
      ),
      label: Text(classe.rotulo),
      selected: classe == _classe,
      onSelected: (_) => setState(() => _classeEscolhida = classe),
    );
  }
}
