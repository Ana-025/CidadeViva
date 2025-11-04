import 'package:flutter/material.dart';
// Certifique-se de que estas bibliotecas estão no seu pubspec.yaml
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa a sua página de login
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Lista de locais (mantida do arquivo original)
  final List<Map<String, String>> locais = [
    {
      'nome': 'Restaurante Dona Maria',
      'nota': '4.5',
      'distancia': '4.5 km',
      'descricao': 'Ótima comida\nEspaço para crianças\nÓtimo atendimento',
      'imagem': 'assets/images/restaurante.png',
    },
    {
      'nome': 'Praça Central',
      'nota': '4.5',
      'distancia': '8.5 km',
      'descricao': 'Ótimo para família\nAmbiente limpo\nEspaço grande',
      'imagem': 'assets/images/praca.png',
    },
    {
      'nome': 'Hotel Viscondi',
      'nota': '4.8',
      'distancia': '5.5 km',
      'descricao': 'Ambiente limpo\nBom preço\nBom atendimento',
      'imagem': 'assets/images/hotel.png',
    },
    {
      'nome': 'Museu Garcia',
      'nota': '4.9',
      'distancia': '7.5 km',
      'descricao': 'Ambiente calmo\nAmbiente familiar',
      'imagem': 'assets/images/museu.png',
    },
  ];

  // Função auxiliar para exibir SnackBar
  void _showSnackBar(BuildContext context, String message, Color color) {
    // Usando `mounted` para evitar erro se o widget for descartado rapidamente
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
    }
  }

  // 1. CHECA O USUÁRIO E REDIRECIONA SE NECESSÁRIO
  void _checkUserAndSubmit(
    BuildContext context,
    String localName,
    String localId,
  ) {
    final user = FirebaseAuth.instance.currentUser;

    // Se o usuário não estiver logado (null) OU for anônimo (Entrar sem conta)
    if (user == null || user.isAnonymous) {
      // Notifica e Redireciona
      _showSnackBar(
        context,
        'Faça login com uma conta registrada para avaliar.',
        Colors.red,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginPage(),
          ), // Usando const LoginPage() se for StatelessWidget
        );
      }
      return;
    }

    // Se o usuário estiver logado com uma conta real, abre o diálogo
    _showAvaliacaoDialog(context, localName, localId);
  }

  // 2. LÓGICA DE SUBMISSÃO DA AVALIAÇÃO PARA O FIRESTORE
  Future<void> _submitReview(
    BuildContext dialogContext,
    String localName,
    String localId,
    double rating,
    String description,
  ) async {
    // CORREÇÃO: Usamos o '!' para afirmar que user NÃO É NULO aqui,
    // pois a checagem foi feita antes em _checkUserAndSubmit.
    final User user = FirebaseAuth.instance.currentUser!;

    try {
      await FirebaseFirestore.instance.collection('avaliacoes').add({
        'local_avaliado': localName,
        'descricao_local': localName,
        'descricao_avaliacao': description,
        'horario': Timestamp.now(),
        'id_local_avaliado': localId,
        'id_usuario': user.uid, // ✅ AGORA SEGURO: user.uid é String não nula
        'nome_local_avaliado': localName,
        'nota_local_avaliada': rating,
      });

      if (mounted) {
        Navigator.pop(dialogContext); // Fecha o diálogo
        _showSnackBar(context, 'Avaliação enviada com sucesso!', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(dialogContext); // Fecha o diálogo
        _showSnackBar(context, 'Erro ao enviar avaliação: $e', Colors.red);
      }
    }
  }

  // 3. DIÁLOGO PARA COLETAR A AVALIAÇÃO
  void _showAvaliacaoDialog(
    BuildContext context,
    String localName,
    String localId,
  ) {
    double rating = 3.0; // Valor inicial
    final descricaoController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Avaliar $localName'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Sua Nota:'),
                const SizedBox(height: 10),
                RatingBar.builder(
                  initialRating: rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star, color: Colors.amber),
                  onRatingUpdate: (newRating) {
                    rating = newRating; // Atualiza a nota
                  },
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: descricaoController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Descrição da Avaliação',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Enviar'),
              onPressed: () {
                if (descricaoController.text.trim().isEmpty) {
                  // Usa _showSnackBar com o dialogContext para mostrar a mensagem imediatamente
                  _showSnackBar(
                    dialogContext,
                    'A descrição é obrigatória.',
                    Colors.orange,
                  );
                  return;
                }
                // Chama a função de submissão
                _submitReview(
                  dialogContext,
                  localName,
                  localId,
                  rating,
                  descricaoController.text.trim(),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,

        // 2. Aplica a cor branca ao texto
        title: const Text(
          'Cidade Viva',
          style: TextStyle(
            color: Colors.white, // Define a cor do texto como branco
            // Outros estilos (se desejar, como fontSize ou fontWeight)
          ),
        ),

        // Mantém a cor de fundo
        backgroundColor: const Color(0xFF0F6038),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: locais.length,
          itemBuilder: (context, index) {
            final local = locais[index];
            // Simula um ID do local com base no nome
            final localId = local['nome']!.hashCode.toString();

            return Card(
              color: Colors.grey[200],
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () {
                  // Chama o verificador antes de abrir o diálogo
                  _checkUserAndSubmit(context, local['nome']!, localId);
                },
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      local['imagem']!,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    local['nome']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(local['descricao']!),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('⭐ ${local['nota']}'),
                      Text('📍 ${local['distancia']}'),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
