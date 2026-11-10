import 'package:flutter/material.dart';
import 'package:projeto/services/auth_services.dart';
import 'package:provider/provider.dart';
import 'package:projeto/pages/modo_page.dart';
import 'package:projeto/widgets/avisos.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final nome = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  final confirmarSenha = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  late String titulo;
  late String actionButton;
  late String toggleButton;

  @override
  void initState() {
    super.initState();
    setFormAction(true);
  }

  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    senha.dispose();
    confirmarSenha.dispose();
    super.dispose();
  }

  void setFormAction(bool acao) {
    setState(() {
      isLogin = acao;
      if (isLogin) {
        titulo = 'Bem vindo';
        actionButton = 'Entrar';
        toggleButton = 'Ainda não tem conta? Cadastre-se agora.';
      } else {
        titulo = 'Crie sua conta';
        actionButton = 'Cadastrar';
        toggleButton = 'Já tem conta? Faça login';
      }
    });
  }

  Future<void> login() async {
    setState(() => isLoading = true);

    try {
      final authService = context.read<AuthService>();

      final erro = await authService.login(
        email: email.text.trim(),
        senha: senha.text,
      );

      if (erro != null && mounted) {
        mostrarAviso(context, erro, tipo: TipoAviso.erro);
      } else {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ModoPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        mostrarAviso(context, 'Erro: $e', tipo: TipoAviso.erro);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> registrar() async {
    setState(() => isLoading = true);

    try {
      final authService = context.read<AuthService>();

      final erro = await authService.registrar(
        email: email.text.trim(),
        senha: senha.text,
        nome: nome.text.trim(),
      );

      if (mounted) {
        if (erro != null) {
          mostrarAviso(context, erro, tipo: TipoAviso.erro);
        } else {
          // MOSTRA A MENSAGEM DE SUCESSO
          mostrarAviso(
            context,
            'Bem-vindo(a), ${nome.text.trim()}!\nConta criada com sucesso.',
            tipo: TipoAviso.sucesso,
          );

          // Aguarda o snackbar
          await Future.delayed(const Duration(milliseconds: 800));

          // DIRECIONA AUTOMATICAMENTE PARA A modo page
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ModoPage()),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        mostrarAviso(context, 'Erro inesperado: $e', tipo: TipoAviso.erro);
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // Validação de nome
  String? validateNome(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe seu nome';
    }
    if (value.trim().length < 3) {
      return 'Nome deve ter pelo menos 3 caracteres';
    }
    return null;
  }

  String? validateEmail(String? value) {
    // O login já remove espaços nas pontas, que o teclado do celular costuma
    // acrescentar. A checagem é ampla: quem confirma o email é o Firebase.
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Informe o email';
    }
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Informe um email válido';
    }
    return null;
  }

  Future<void> esqueciSenha() async {
    final enviado = await showDialog<bool>(
      context: context,
      builder:
          (_) => _DialogoRecuperarSenha(
            emailInicial: email.text.trim(),
            validarEmail: validateEmail,
            enviar: context.read<AuthService>().resetarSenha,
          ),
    );

    if (enviado == true && mounted) {
      mostrarAviso(
        context,
        'Se houver uma conta com esse email, enviamos um link para criar '
        'uma nova senha. Confira também a caixa de spam.',
        tipo: TipoAviso.sucesso,
      );
    }
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe sua senha';
    }
    if (value.length < 6) {
      return 'Sua senha deve ter no mínimo 6 caracteres';
    }
    return null;
  }

  // Validação de confirmação de senha
  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirme sua senha';
    }
    if (value != senha.text) {
      return 'As senhas não são iguais';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.indigo[700]!,
              Colors.indigo[500]!,
              Colors.indigo[300]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo/Ícone do App
                      // Altura proporcional à tela: a logo não empurra o formulário
                      // e o link de cadastro para fora da área visível.
                      SizedBox(
                        height: (MediaQuery.sizeOf(context).height * 0.27)
                            .clamp(140.0, 240.0),
                        child: Image.asset(
                          'assets/logo/falatea.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                          semanticLabel: 'Logo do FalaTEA',
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Card do formulário
                      Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Form(
                            key: formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Título
                                Text(
                                  titulo,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo[700],
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isLogin
                                      ? 'Entre para continuar'
                                      : 'Preencha seus dados',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Campo Nome (apenas no registro)
                                if (!isLogin) ...[
                                  TextFormField(
                                    controller: nome,
                                    decoration: InputDecoration(
                                      labelText: 'Nome',
                                      prefixIcon: Icon(Icons.person_outline),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[50],
                                    ),
                                    textCapitalization:
                                        TextCapitalization.words,
                                    keyboardType: TextInputType.name,
                                    textInputAction: TextInputAction.next,
                                    validator: validateNome,
                                    enabled: !isLoading,
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // Campo Email
                                TextFormField(
                                  controller: email,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.email_outlined),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: validateEmail,
                                  enabled: !isLoading,
                                ),
                                const SizedBox(height: 16),

                                // Campo Senha
                                TextFormField(
                                  controller: senha,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    labelText: 'Senha',
                                    prefixIcon: Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip:
                                          _obscurePassword
                                              ? 'Mostrar senha'
                                              : 'Ocultar senha',
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                    helperText: 'Mínimo 6 caracteres',
                                  ),
                                  textInputAction:
                                      isLogin
                                          ? TextInputAction.done
                                          : TextInputAction.next,
                                  validator: validatePassword,
                                  enabled: !isLoading,
                                  onFieldSubmitted: (_) {
                                    if (isLogin &&
                                        formKey.currentState!.validate()) {
                                      login();
                                    }
                                  },
                                ),

                                // Campo Confirmar Senha (apenas no registro)
                                if (!isLogin) ...[
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: confirmarSenha,
                                    obscureText: _obscureConfirmPassword,
                                    decoration: InputDecoration(
                                      labelText: 'Confirme sua senha',
                                      prefixIcon: Icon(Icons.lock_outline),
                                      suffixIcon: IconButton(
                                        tooltip:
                                            _obscureConfirmPassword
                                                ? 'Mostrar senha'
                                                : 'Ocultar senha',
                                        icon: Icon(
                                          _obscureConfirmPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscureConfirmPassword =
                                                !_obscureConfirmPassword;
                                          });
                                        },
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[50],
                                    ),
                                    textInputAction: TextInputAction.done,
                                    validator: validateConfirmPassword,
                                    enabled: !isLoading,
                                    onFieldSubmitted: (_) {
                                      if (formKey.currentState!.validate()) {
                                        registrar();
                                      }
                                    },
                                  ),
                                ],

                                const SizedBox(height: 24),

                                // Botão Principal
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed:
                                        isLoading
                                            ? null
                                            : () {
                                              if (formKey.currentState!
                                                  .validate()) {
                                                if (isLogin) {
                                                  login();
                                                } else {
                                                  registrar();
                                                }
                                              }
                                            },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo[700],
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 2,
                                    ),
                                    child:
                                        isLoading
                                            ? SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            )
                                            : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  isLogin
                                                      ? Icons.login
                                                      : Icons.person_add,
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  actionButton,
                                                  style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                  ),
                                ),

                                // Recuperar senha (apenas no login)
                                if (isLogin) ...[
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: isLoading ? null : esqueciSenha,
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.indigo[700],
                                    ),
                                    child: const Text('Esqueci minha senha'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botão de alternância
                      TextButton(
                        onPressed:
                            isLoading
                                ? null
                                : () {
                                  // Limpa os campos ao trocar
                                  nome.clear();
                                  email.clear();
                                  senha.clear();
                                  confirmarSenha.clear();
                                  setFormAction(!isLogin);
                                },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: Text(
                          toggleButton,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Pede o email e envia o link. Devolve true se o envio foi aceito.
class _DialogoRecuperarSenha extends StatefulWidget {
  final String emailInicial;
  final String? Function(String?) validarEmail;
  final Future<String?> Function(String email) enviar;

  const _DialogoRecuperarSenha({
    required this.emailInicial,
    required this.validarEmail,
    required this.enviar,
  });

  @override
  State<_DialogoRecuperarSenha> createState() => _DialogoRecuperarSenhaState();
}

class _DialogoRecuperarSenhaState extends State<_DialogoRecuperarSenha> {
  late final TextEditingController _email = TextEditingController(
    text: widget.emailInicial,
  );
  String? _erro;
  bool _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final invalido = widget.validarEmail(_email.text);
    if (invalido != null) {
      setState(() => _erro = invalido);
      return;
    }

    setState(() {
      _erro = null;
      _enviando = true;
    });

    final erro = await widget.enviar(_email.text.trim());
    if (!mounted) return;

    if (erro == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _erro = erro;
        _enviando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recuperar senha'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enviaremos um link para você criar uma nova senha.'),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              enabled: !_enviando,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: _erro,
                errorMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _enviando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.indigo),
          onPressed: _enviando ? null : _enviar,
          child: const Text('Enviar'),
        ),
      ],
    );
  }
}
