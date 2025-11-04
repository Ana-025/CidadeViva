import 'package:flutter/material.dart';
import 'login_page.dart';
import 'package:firebase_core/firebase_core.dart';
// Importa o arquivo gerado pelo flutterfire configure
import 'firebase_options.dart';

void main() async {
  // Garante que os widgets estão inicializados antes de chamar o Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cidade Viva',
      theme: ThemeData(
        primarySwatch: Colors.green,
        // Outras configurações de tema...
      ),
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}
