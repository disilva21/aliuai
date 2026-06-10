import 'dart:io';

import 'package:aliuai/estabelecimentos.dart';
import 'package:aliuai/firebase_options.dart';

import 'package:aliuai/home_page.dart';
import 'package:aliuai/selecionar_cidade_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:intl/intl_standalone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() async {
  // Garante que os bindings do Flutter estejam prontos antes de rodar o app
  WidgetsFlutterBinding.ensureInitialized();

  usePathUrlStrategy();

  try {
    await findSystemLocale();
  } catch (e) {
    debugPrint('Erro ao carregar locale, usando padrão: $e');
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // await _garantirRegistroDispositivoCliente();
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

Future<void> _garantirRegistroDispositivoCliente() async {
  try {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final FirebaseMessaging messaging = FirebaseMessaging.instance;

    // 1. Verifica se já está logado (seja anônimo ou real no futuro)
    User? usuarioAtual = auth.currentUser;

    if (usuarioAtual == null) {
      // Se for a primeira vez abrindo o app, faz o login invisível sô!
      UserCredential userCredential = await auth.signInAnonymously();
      usuarioAtual = userCredential.user;
    }

    if (usuarioAtual != null) {
      String uid = usuarioAtual.uid;

      // 2. Solicita permissão para Push Notification (fundamental no iOS e Android moderno)
      NotificationSettings settings = await messaging.requestPermission(alert: true, badge: true, sound: true);

      String? fcmToken;
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Pega o token do aparelho dele
        fcmToken = await messaging.getToken();
      }

      // 3. Grava ou Atualiza na coleção única de 'usuarios' usando o .set com merge: true
      // O merge garante que se ele já existir, só atualiza o token de push e o acesso, sem apagar dados antigos!
      await firestore.collection('usuarios').doc(uid).set({
        'uid': uid,
        'role': 'cliente', // 🔴 Trava o perfil dele como cliente do App
        'status': 'anonimo', // Diferencia dos administradores e lojistas
        'fcmToken': fcmToken ?? '',
        'ultimo_acesso': FieldValue.serverTimestamp(),
        'plataforma': Platform.isAndroid ? 'Android' : 'iOS',
        'ativo': false,
      }, SetOptions(merge: true));
    }
  } catch (e) {
    // Grava o erro silenciosamente para não travar a abertura do app do cliente
    debugPrint('Erro ao registrar perfil anônimo de push: $e');
  }
}

class AliUaiApp extends StatelessWidget {
  const AliUaiApp({super.key, this.cidadeSalva});

  final String? cidadeSalva;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AliUai',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      locale: const Locale('pt', 'BR'),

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

      initialRoute: '/',

      // 🗺️ O SEGREDO DAS ROTAS DINÂMICAS:
      onGenerateRoute: (settings) {
        final String rotaAtual = settings.name ?? '/';

        // 1️⃣ CASO 1: URL com caminho direto (Ex: /loja/j842oPkJ3lUa3lJ51wLO)
        if (rotaAtual.startsWith('/loja/')) {
          final String idDaLoja = rotaAtual.replaceFirst('/loja/', '');
          if (idDaLoja.isNotEmpty) {
            return MaterialPageRoute(
              builder: (context) => EstabelecimentoScreen(lojaId: idDaLoja, loja: null),
              settings: settings,
            );
          }
        }

        // 2️⃣ CASO 2: URL com interrogação (Ex: /?loja=j842oPkJ3lUa3lJ51wLO)
        final Uri uri = Uri.parse(rotaAtual);
        if (uri.queryParameters.containsKey('loja')) {
          final String? idDaLoja = uri.queryParameters['loja'];
          if (idDaLoja != null && idDaLoja.isNotEmpty) {
            return MaterialPageRoute(
              builder: (context) => EstabelecimentoScreen(lojaId: idDaLoja, loja: null),
              settings: settings,
            );
          }
        }
        // Rota padrão caso o link seja inválido ou apenas a página inicial
        if (cidadeSalva == null) {
          return MaterialPageRoute(builder: (context) => const SelecionarCidadeScreen());
        } else {
          return MaterialPageRoute(builder: (context) => const HomeScreen());
        }
      },
      // Tela inicial do aplicativo
      //home: cidadeSalva == null ? const SelecionarCidadeScreen() : const HomeScreen(),
    );
  }
}
