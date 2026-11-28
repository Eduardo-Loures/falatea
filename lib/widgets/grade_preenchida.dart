import 'package:flutter/material.dart';

/// Grade sem espaços vazios: os itens são repartidos por igual entre as linhas
/// e cada linha ocupa toda a largura. Ex.: 5 itens em 3 colunas viram 3 + 2,
/// com os 2 de baixo mais largos.
class GradePreenchida extends StatelessWidget {
  final int colunas;
  final double alturaLinha;
  final double espaco;

  /// Estica as linhas para ocupar toda a altura disponível
  final bool preencherAltura;
  final List<Widget> children;

  const GradePreenchida({
    super.key,
    required this.colunas,
    required this.alturaLinha,
    required this.espaco,
    required this.children,
    this.preencherAltura = false,
  });

  /// Quantos itens vão em cada linha
  static List<int> fileiras(int itens, int colunas) {
    if (itens <= 0) return const [];
    final linhas = (itens / colunas).ceil();
    return [
      for (var i = 0; i < linhas; i++)
        itens ~/ linhas + (i < itens % linhas ? 1 : 0),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final linhas = <Widget>[];
    var proximo = 0;

    for (final quantidade in fileiras(children.length, colunas)) {
      if (linhas.isNotEmpty) linhas.add(SizedBox(height: espaco));

      final linha = SizedBox(
        height: alturaLinha,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < quantidade; i++) ...[
              if (i > 0) SizedBox(width: espaco),
              Expanded(child: children[proximo + i]),
            ],
          ],
        ),
      );
      proximo += quantidade;
      linhas.add(preencherAltura ? Expanded(child: linha) : linha);
    }

    return Column(
      mainAxisSize: preencherAltura ? MainAxisSize.max : MainAxisSize.min,
      children: linhas,
    );
  }
}
