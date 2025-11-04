import 'package:app_cidadeviva/register_page.dart';
import 'package:flutter/material.dart';
// Importa o pacote de autenticação do Firebase
import 'package:firebase_auth/firebase_auth.dart';
// Assumindo que sua homepage está neste caminho
import 'home_page.dart';

class LoginFormPage extends StatefulWidget {
  const LoginFormPage({super.key});

  @override
  State<LoginFormPage> createState() => _LoginFormPageState();
}

class _LoginFormPageState extends State<LoginFormPage> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  bool _isLoading = false; // Estado para o botão de carregamento

  // Função que lida com o login no Firebase
  Future<void> _signIn() async {
    // 1. Inicia o estado de carregamento
    setState(() {
      _isLoading = true;
    });

    try {
      // Tenta fazer o login com email e senha
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: senhaController.text.trim(),
      );

      // Se o login for bem-sucedido, navega para a HomePage
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;

      // 2. Lógica de tratamento de erro do Firebase (agora mais completa)
      if (e.code == 'user-not-found') {
        errorMessage = 'Usuário não encontrado. Por favor, cadastre-se.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Senha incorreta. Tente novamente.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'O formato do e-mail é inválido.';
      } else if (e.code == 'network-request-failed') {
        // Tratamento para falhas de rede (ex: emulador sem internet)
        errorMessage = 'Falha na rede. Verifique sua conexão.';
      } else {
        // CATCH-ALL: Exibe o código de erro exato do Firebase para diagnóstico
        errorMessage = 'ERRO DE FIREBASE: ${e.code} - ${e.message}';
      }

      // Mostra a mensagem de erro/aviso ao usuário
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } catch (e) {
      // Catch para erros não relacionados ao FirebaseAuth (ex: problema de inicialização)
      String errorMessage = 'Ocorreu um erro inesperado: $e';
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } finally {
      // 3. Finaliza o estado de carregamento
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // O restante do seu build original
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Campo Email
                TextField(
                  controller: emailController,
                  keyboardType:
                      TextInputType.emailAddress, // Adicionado para facilitar
                  decoration: InputDecoration(
                    hintText: 'Email',
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo Senha
                TextField(
                  controller: senhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Senha',
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Botão Entrar
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F6038),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : _signIn, // Chama a função _signIn
                    child: _isLoading
                        ? const SizedBox(
                            // Mostra um spinner durante o carregamento
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text(
                            'Entrar',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Botão para o Cadastro (Agora funcional)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterPage()),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Navegar para a tela de Cadastro...'),
                      ),
                    );
                  },
                  child: const Text(
                    'Criar uma nova conta', // Alterei a mensagem para 'Criar conta'
                    style: TextStyle(
                      color: Color(0xFF0F6038),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
