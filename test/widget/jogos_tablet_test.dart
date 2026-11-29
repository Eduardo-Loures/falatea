import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projeto/games/emocoes_game.dart';
import 'package:projeto/games/escolher_game.dart';
import 'package:projeto/games/rotina_game.dart';
import 'package:projeto/widgets/grade_preenchida.dart';

import '../helpers/ambiente.dart';

/// Área útil de um Lenovo Tab M9 em pé, já sem as barras do sistema.
const tabM9 = Size(640, 984);

void main() {
  setUpAll(carregarFontesReais);

  const jogos = <String, Widget>{
    'Qual é?': EscolherPictogramaGame(),
    'Emoções': EmocoesGame(),
    'Minha Rotina': RotinaGame(),
  };

  jogos.forEach((nome, jogo) {
    testWidgets('$nome cabe inteiro no tablet em pé', (tester) async {
      // A rotina sorteia o número de passos; repetir cobre as variações
      for (var i = 0; i < 8; i++) {
        final ambiente = await Ambiente.criar();
        await montar(
          tester,
          ambiente,
          KeyedSubtree(key: UniqueKey(), child: jogo),
          dp: tabM9,
        );

        expect(
          tester.getRect(find.byType(GradePreenchida)).bottom,
          lessThanOrEqualTo(tabM9.height),
        );
        await encerrar(tester, ambiente);
      }
    });
  });
}
