import 'package:flutter/material.dart';

/// Chave da barra superior dos jogos que liga o destaque da resposta certa.
class ChaveDica extends StatelessWidget {
  final bool ativa;
  final ValueChanged<bool> aoMudar;

  const ChaveDica({super.key, required this.ativa, required this.aoMudar});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.lightbulb, color: Colors.amber[700], size: 28),
        Tooltip(
          message: 'Dica',
          child: Semantics(
            label: 'Dica: destacar a resposta certa',
            child: Switch(
              value: ativa,
              activeThumbColor: Colors.amber,
              onChanged: aoMudar,
            ),
          ),
        ),
      ],
    );
  }
}
