import 'package:flutter/material.dart';

/// Limita a largura do conteúdo e o centraliza. Em celular não muda nada;
/// em tablet evita que cartões e formulários fiquem esticados.
class LarguraMaxima extends StatelessWidget {
  final Widget child;
  final double largura;

  const LarguraMaxima({super.key, required this.child, this.largura = 640});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largura),
        child: child,
      ),
    );
  }
}
