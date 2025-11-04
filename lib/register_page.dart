import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa a sua tela de login para a navegação

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controladores de texto
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final telefoneController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();

  bool _isLoading = false; // Estado para o botão de carregamento

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    telefoneController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  // Função auxiliar para exibir SnackBar
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  // --- FUNÇÃO PRINCIPAL DE CADASTRO NO FIREBASE ---
  Future<void> _signUp() async {
    // 1. INICIA O ESTADO DE CARREGAMENTO IMEDIATAMENTE
    setState(() {
      _isLoading = true;
    });

    // 2. Validação de Senhas
    if (senhaController.text.trim() != confirmarSenhaController.text.trim()) {
      if (mounted) _showSnackBar('As senhas não coincidem!');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // 3. Cria o usuário no Firebase Auth
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: senhaController.text.trim(),
          );

      // 4. Salva dados adicionais no Firestore (APÓS a criação do usuário)
      // O ID do documento é o UID do usuário, o que corresponde à regra de segurança.
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'nome': nomeController.text.trim(),
            'email': emailController.text.trim(),
            'telefone': telefoneController.text.trim(),
            'createdAt': FieldValue.serverTimestamp(),
          });

      // 5. Sucesso: Mensagem e Navegação
      if (mounted) {
        // Exibe mensagem de sucesso
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conta cadastrada com sucesso! Faça login.'),
            backgroundColor: Colors.green,
          ),
        );
        // Retorna para a tela de login
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Erro ao cadastrar. Verifique email/senha.';
      if (e.code == 'weak-password') {
        errorMessage = 'A senha fornecida é muito fraca.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'Uma conta com este email já existe.';
      }
      if (mounted) _showSnackBar(errorMessage);
    } catch (e) {
      // Este catch para erro de permissão do Firestore, e outros
      String errorMessage = 'Erro inesperado: O cadastro de dados falhou.';
      if (e.toString().contains('permission-denied')) {
        errorMessage = 'Erro de permissão! Verifique as regras do Firestore.';
      }
      if (mounted) _showSnackBar(errorMessage);
      print('Erro de cadastro/firestore: $e');
    } finally {
      // 6. Finaliza o estado de carregamento, mesmo em caso de erro
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Criar Nova Conta',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F6038),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ), // Cor da seta de voltar
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTextField(nomeController, 'Nome'),
                const SizedBox(height: 16),
                _buildTextField(
                  emailController,
                  'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  telefoneController,
                  'Telefone',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _buildTextField(senhaController, 'Senha', obscureText: true),
                const SizedBox(height: 16),
                _buildTextField(
                  confirmarSenhaController,
                  'Confirmar Senha',
                  obscureText: true,
                ),
                const SizedBox(height: 24),

                // Botão Cadastrar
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
                    onPressed: _isLoading ? null : _signUp,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text(
                            'Cadastrar',
                            style: TextStyle(fontSize: 18, color: Colors.white),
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

  // Widget auxiliar para simplificar a criação dos campos de texto
  Widget _buildTextField(
    TextEditingController controller,
    String hintText, {
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}
