import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projeto/widgets/avisos.dart';
import 'package:projeto/widgets/largura_maxima.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ensina a baixar pictogramas do ARASAAC e usá-los em um botão
class AjudaPictogramasPage extends StatelessWidget {
  /// Abre o endereço no navegador; substituído nos testes
  final Future<bool> Function(Uri) abrirNoNavegador;

  const AjudaPictogramasPage({super.key, this.abrirNoNavegador = _abrirFora});

  static Future<bool> _abrirFora(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// Página de pesquisa; o site escolhe o idioma pelo do aparelho
  static const endereco = 'https://arasaac.org/pictograms/search';

  static const _passos = [
    (
      'Abra a pesquisa',
      'Toque em "Abrir o site do ARASAAC", no fim desta tela. É um banco '
          'gratuito de pictogramas e precisa de internet.',
    ),
    (
      'Pesquise a palavra',
      'Se o site não estiver em português do Brasil, mude em "Escolha o seu '
          'idioma". Depois digite o que procura, por exemplo "banana".',
    ),
    (
      'Baixe o pictograma',
      'Toque na figura desejada e depois no botão verde com a seta para '
          'baixo ("Transferência" ou "Download"). A figura é salva no '
          'aparelho, normalmente na pasta Downloads.',
    ),
    (
      'Volte ao FalaTEA',
      'Na tela de comunicação, toque no + para criar um botão.',
    ),
    (
      'Escolha a figura',
      'Toque em "Escolher da galeria" e selecione o arquivo baixado.',
    ),
    (
      'Complete o botão',
      'Digite o texto, escolha a categoria e o tipo de palavra e toque em '
          '"Criar".',
    ),
  ];

  Future<void> _abrirSite(BuildContext context) async {
    var abriu = false;
    try {
      abriu = await abrirNoNavegador(Uri.parse(endereco));
    } catch (e) {
      debugPrint('Erro ao abrir o site: $e');
    }
    if (abriu || !context.mounted) return;
    mostrarAviso(
      context,
      'Não foi possível abrir o navegador. Copie o endereço do site.',
      tipo: TipoAviso.erro,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mais pictogramas'), centerTitle: true),
      body: LarguraMaxima(
        largura: 720,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < _passos.length; i++)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: Colors.indigo[700],
                  foregroundColor: Colors.white,
                  child: Text('${i + 1}'),
                ),
                title: Text(
                  _passos[i].$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(_passos[i].$2),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _abrirSite(context),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Abrir o site do ARASAAC'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.indigo,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(const ClipboardData(text: endereco));
                if (!context.mounted) return;
                mostrarAviso(
                  context,
                  'Endereço copiado. Cole no navegador.',
                  tipo: TipoAviso.sucesso,
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar endereço do site'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pictogramas: Sergio Palao / ARASAAC (arasaac.org), licença '
              'CC BY-NC-SA, propriedade do Governo de Aragão. O uso é permitido '
              'sem fins comerciais, citando a fonte.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}
