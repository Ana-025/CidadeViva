import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Importe as dependências corretamente:
import 'login_form_page.dart'; // Verifique se o nome do arquivo é EXATAMENTE esse
import 'register_page.dart'; // Verifique se o nome do arquivo é EXATAMENTE esse
import 'home_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  // Função auxiliar para exibir SnackBar
  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Lógica de Login Anônimo e Navegação para Home
  Future<void> _signInAnonymously(BuildContext context) async {
    try {
      // Faz o login anônimo no Firebase
      await FirebaseAuth.instance.signInAnonymously();

      // Navega para a Home Page (Corrigido: Removendo o 'const' na chamada para evitar conflito de tipos)
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        _showSnackBar(
          context,
          'Erro ao entrar sem conta: ${e.message}',
          Colors.red,
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Ocorreu um erro inesperado.', Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                // Use a sua imagem ou um ícone placeholder
                Image.asset(
                  'assets/images/logo_cidadeviva.png',
                  height: 200, // Defina a altura que você deseja para o logo
                  color: Color(0xFF0F6038),
                ),
                const SizedBox(height: 40),

                // Botão Entrar (Login com email/senha)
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
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginFormPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Entrar',
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Botão Criar uma conta
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      side: const BorderSide(color: Colors.black),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Criar uma conta',
                      style: TextStyle(fontSize: 18, color: Colors.black),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Botão Entrar sem conta (Login Anônimo)
                TextButton(
                  onPressed: () => _signInAnonymously(context),
                  child: const Text(
                    'Entrar sem conta',
                    style: TextStyle(
                      color: Colors.blueAccent,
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
