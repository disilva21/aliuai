import 'package:aliuai/firebase_options.dart';

import 'package:aliuai/home_page.dart';
import 'package:aliuai/selecionar_cidade_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  // Garante que os bindings do Flutter estejam prontos antes de rodar o app
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 1. Instancia o SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  // 2. Tenta ler o ID da cidade gravada
  final String? cidadeSalva = prefs.getString('cidade_id');

  // await FirebaseSeed.popularBancoInicial();

  // Deixa a barra de status do celular (bateria, hora) transparente e moderna
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Ícones escuros na barra de status
    ),
  );

  runApp(AliUaiApp(cidadeSalva: cidadeSalva));
}

class AliUaiApp extends StatelessWidget {
  const AliUaiApp({super.key, this.cidadeSalva});

  final String? cidadeSalva;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AliUai',
      debugShowCheckedModeBanner: false,

      // Configuração de Tema do aliuai
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.orange,

        // Define a cor de brilho/ênfase do Material 3
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE65100), // Laranja escuro marcante
          primary: const Color(0xFFE65100),
          secondary: const Color(0xFFFF9100),
          background: const Color(0xFFF5F5F5), // Fundo levemente acinzentado
        ),

        // Configuração padrão para as fontes do app ficarem modernas
        fontFamily: 'Roboto', // Ou a fonte que você preferir adicionar no pubspec
        // Customização global dos botões (TextButton, ElevatedButton)
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFE65100),
            //fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Tela inicial do aplicativo
      home: cidadeSalva == null ? const SelecionarCidadeScreen() : const HomeScreen(),
    );
  }
}
