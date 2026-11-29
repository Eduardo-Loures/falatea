import 'package:flutter/material.dart';
import 'package:projeto/widgets/grade_preenchida.dart';

/// Layout comum dos jogos: nada é cortado em telas pequenas ou na horizontal.
/// Em pé, a tela inteira rola. Deitado, a pergunta fica ao lado das respostas.
///
/// Em telas grandes (tablet) o conteúdo ganha largura máxima e as respostas são
/// redimensionadas para caberem na altura disponível, em pé ou deitado.
class LayoutJogo extends StatelessWidget {
  final Widget cabecalho;
  final int itemCount;
  final SliverGridDelegateWithFixedCrossAxisCount gridDelegate;
  final IndexedWidgetBuilder itemBuilder;

  const LayoutJogo({
    super.key,
    required this.cabecalho,
    required this.itemCount,
    required this.gridDelegate,
    required this.itemBuilder,
  });

  static const double _larguraMaxEmPe = 640;
  static const double _larguraMaxDeitado = 1200;
  static const double _margem = 16;
  static const double _folgaGrade = 6;
  static const double _larguraMinTablet = 600;

  /// Ajusta a proporção das células para que todas as linhas caibam na altura
  /// disponível. Só cresce até [_limiteAjuste] vezes a proporção original, para
  /// o conteúdo da célula (imagem + texto) não ser espremido.
  SliverGridDelegateWithFixedCrossAxisCount _ajustar(
    SliverGridDelegateWithFixedCrossAxisCount original,
    double largura,
    double altura,
  ) {
    if (itemCount == 0) return original;

    final colunas = original.crossAxisCount;
    final linhas = (itemCount / colunas).ceil();

    final larguraCelula =
        (largura - original.crossAxisSpacing * (colunas - 1)) / colunas;
    final alturaCelula =
        (altura - original.mainAxisSpacing * (linhas - 1)) / linhas;

    if (larguraCelula <= 0 || alturaCelula <= 0) return original;

    final proporcao = (larguraCelula / alturaCelula).clamp(
      original.childAspectRatio,
      original.childAspectRatio * _limiteAjuste,
    );

    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: colunas,
      crossAxisSpacing: original.crossAxisSpacing,
      mainAxisSpacing: original.mainAxisSpacing,
      childAspectRatio: proporcao,
    );
  }

  static const double _limiteAjuste = 1.8;

  /// Grade em que as linhas incompletas se alargam, sem deixar buracos
  Widget _grade(SliverGridDelegateWithFixedCrossAxisCount d) {
    return LayoutBuilder(
      builder: (context, box) {
        final larguraCelula =
            (box.maxWidth - d.crossAxisSpacing * (d.crossAxisCount - 1)) /
            d.crossAxisCount;
        return GradePreenchida(
          colunas: d.crossAxisCount,
          alturaLinha: larguraCelula / d.childAspectRatio,
          espaco: d.crossAxisSpacing,
          children: [
            for (var i = 0; i < itemCount; i++) itemBuilder(context, i),
          ],
        );
      },
    );
  }

  /// Em pé no tablet: as respostas encolhem até caber abaixo da pergunta. Se
  /// nem no limite do ajuste couberem, a tela rola.
  Widget _emPeNoTablet() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(_margem, _margem, _margem, 12),
          sliver: SliverToBoxAdapter(child: cabecalho),
        ),
        SliverLayoutBuilder(
          builder: (context, sliver) {
            final largura = sliver.crossAxisExtent - _margem * 2;
            // O que sobra da tela depois da pergunta
            final altura =
                sliver.viewportMainAxisExtent -
                sliver.precedingScrollExtent -
                _margem;

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(_margem, 0, _margem, _margem),
              sliver: SliverToBoxAdapter(
                child: _grade(_ajustar(gridDelegate, largura, altura)),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.of(context).orientation == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (deitado) {
          final larguraTotal = constraints.maxWidth.clamp(
            0.0,
            _larguraMaxDeitado,
          );
          // Coluna das respostas = 3/5 da largura útil, como o flex abaixo
          final larguraUtil = larguraTotal - _margem * 2 - 16;
          final larguraGrade = larguraUtil * 3 / 5 - _folgaGrade * 2;
          final alturaGrade =
              constraints.maxHeight - _margem * 2 - _folgaGrade * 2;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _larguraMaxDeitado),
              child: Padding(
                padding: const EdgeInsets.all(_margem),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(child: cabecalho),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: SingleChildScrollView(
                        // Folga para a sombra e o brilho da dica não serem
                        // cortados
                        padding: const EdgeInsets.all(_folgaGrade),
                        child: _grade(
                          _ajustar(gridDelegate, larguraGrade, alturaGrade),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final tablet = constraints.maxWidth >= _larguraMinTablet;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _larguraMaxEmPe),
            child:
                tablet
                    ? _emPeNoTablet()
                    : SingleChildScrollView(
                      padding: const EdgeInsets.all(_margem),
                      child: Column(
                        children: [
                          cabecalho,
                          const SizedBox(height: 12),
                          _grade(gridDelegate),
                        ],
                      ),
                    ),
          ),
        );
      },
    );
  }
}
