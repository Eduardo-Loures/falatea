import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:projeto/services/modo_seguranca_service.dart';
import 'package:projeto/widgets/avisos.dart';
import 'package:provider/provider.dart';

/// Fluxos do cadeado: ativar (criando o PIN na primeira vez) e desativar.
class DialogoPin {
  /// Liga o modo seguro. Na primeira vez pede para criar um PIN de 4 dígitos.
  static Future<void> ativar(BuildContext context) async {
    final modo = context.read<ModoSegurancaService>();
    if (!modo.temPin) {
      final pin = await _criarPin(context);
      if (pin == null) return;
      await modo.definirPin(pin);
    }
    await modo.bloquear();
    if (!context.mounted) return;
    mostrarAviso(
      context,
      'Modo seguro ativado. Toque no cadeado para sair.',
      tipo: TipoAviso.sucesso,
    );
  }

  /// Pede o PIN para sair do modo seguro. Oferece recuperação pela senha.
  static Future<void> desativar(BuildContext context) async {
    final modo = context.read<ModoSegurancaService>();
    final controller = TextEditingController();
    String? erro;

    final resultado = await showDialog<String>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (_, setState) => AlertDialog(
                  title: const Text('Digite o PIN'),
                  content: TextField(
                    controller: controller,
                    autofocus: true,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'PIN de 4 dígitos',
                      errorText: erro,
                    ),
                    onChanged: (v) {
                      if (v.length == 4) {
                        if (modo.pinCorreto(v)) {
                          Navigator.pop(dialogContext, 'ok');
                        } else {
                          controller.clear();
                          setState(() => erro = 'PIN incorreto');
                        }
                      }
                    },
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, 'esqueci'),
                      child: const Text('Esqueci o PIN'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
          ),
    );

    if (resultado == 'ok') {
      await modo.desbloquear();
    } else if (resultado == 'esqueci' && context.mounted) {
      await _recuperar(context);
    }
  }

  /// Recuperação: confirma a senha da conta do responsável.
  static Future<void> _recuperar(BuildContext context) async {
    final auth = context.read<AuthService>();
    final modo = context.read<ModoSegurancaService>();
    final controller = TextEditingController();
    String? erro;
    bool carregando = false;

    final ok = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (_, setState) => AlertDialog(
                  title: const Text('Confirmar responsável'),
                  content: TextField(
                    controller: controller,
                    obscureText: true,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Senha da conta',
                      errorText: erro,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed:
                          carregando
                              ? null
                              : () async {
                                setState(() => carregando = true);
                                final e = await auth.reautenticar(
                                  controller.text,
                                );
                                if (!dialogContext.mounted) return;
                                if (e == null) {
                                  Navigator.pop(dialogContext, true);
                                } else {
                                  setState(() {
                                    carregando = false;
                                    erro = e;
                                  });
                                }
                              },
                      child: const Text('Confirmar'),
                    ),
                  ],
                ),
          ),
    );

    if (ok == true) {
      await modo.desbloquear();
      if (!context.mounted) return;
      mostrarAviso(context, 'Modo seguro desativado.', tipo: TipoAviso.sucesso);
    }
  }

  static Future<String?> _criarPin(BuildContext context) {
    final pin = TextEditingController();
    final confirma = TextEditingController();
    String? erro;

    return showDialog<String>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (_, setState) => AlertDialog(
                  title: const Text('Criar PIN do cadeado'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Com o cadeado ligado, a criança só usa os botões e '
                        'o app fica fixo na tela (confirme se o Android '
                        'perguntar). Você vai precisar deste PIN para sair.',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: pin,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'PIN (4 dígitos)',
                        ),
                      ),
                      TextField(
                        controller: confirma,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Repita o PIN',
                          errorText: erro,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (!ModoSegurancaService.pinValido(pin.text)) {
                          setState(() => erro = 'Use exatamente 4 números');
                        } else if (pin.text != confirma.text) {
                          setState(() => erro = 'Os PINs não são iguais');
                        } else {
                          Navigator.pop(dialogContext, pin.text);
                        }
                      },
                      child: const Text('Ativar'),
                    ),
                  ],
                ),
          ),
    );
  }
}

/// Cadeado compacto da barra superior: liga/desliga o modo seguro.
class BotaoCadeado extends StatelessWidget {
  const BotaoCadeado({super.key});

  @override
  Widget build(BuildContext context) {
    final modo = context.watch<ModoSegurancaService>();
    final bloqueado = modo.bloqueado;
    // Escondido nas configurações, mas nunca some enquanto estiver bloqueado,
    // para o responsável conseguir sair
    if (!modo.mostrarCadeado && !bloqueado) return const SizedBox.shrink();
    return IconButton(
      onPressed:
          () =>
              bloqueado
                  ? DialogoPin.desativar(context)
                  : DialogoPin.ativar(context),
      icon: Icon(bloqueado ? Icons.lock : Icons.lock_open),
      tooltip:
          bloqueado ? 'Desativar modo seguro' : 'Ativar modo seguro (cadeado)',
      iconSize: 24,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    );
  }
}
