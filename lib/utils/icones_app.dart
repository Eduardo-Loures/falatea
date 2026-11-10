import 'package:flutter/material.dart';

/// Ícones que o usuário pode escolher. Ficam em listas constantes porque criar
/// IconData em tempo de execução impede o build de release.
class IconesApp {
  IconesApp._();

  static const Map<String, IconData> botoes = {
    'Estrela': Icons.star,
    'Coração': Icons.favorite,
    'Rosto': Icons.face,
    'Bolo': Icons.cake,
    'Casa': Icons.home,
    'Pet': Icons.pets,
    'Escola': Icons.school,
    'Pessoa': Icons.accessibility,
    'Banheiro': Icons.bathroom,
    'Carro': Icons.directions_car,
    'Música': Icons.music_note,
    'Celular': Icons.smartphone,
  };

  /// O nome é lido pelo leitor de tela no seletor de ícones.
  static const Map<String, IconData> perfisComNome = {
    'pessoa': Icons.person,
    'bebê': Icons.child_care,
    'rosto 1': Icons.face,
    'rosto 2': Icons.face_2,
    'sorriso': Icons.mood,
    'rosto 3': Icons.face_3,
    'rosto 4': Icons.face_4,
    'rosto 5': Icons.face_5,
    'rosto 6': Icons.face_6,
    'rosto 7': Icons.face_sharp,
  };

  static Iterable<IconData> get perfis => perfisComNome.values;

  /// Encontra o ícone salvo no banco. Código desconhecido usa [padrao].
  static IconData porCodigo(int codePoint, {required IconData padrao}) {
    for (final icone in [...botoes.values, ...perfis]) {
      if (icone.codePoint == codePoint) return icone;
    }
    return padrao;
  }
}
