import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app_config.dart';
import 'main.dart' as common_main;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🚀 Configura o ambiente de Produção Real sô!
  AppConfig.shared = AppConfig(
    environment: AppEnvironment.prod,
    appTitle: 'Aliuai',
    firebaseOptions: {
      // Injete aqui as chaves do seu Firebase de PROD real!
      "apiKey": "AIzaSyCL0gXy8iuQUqiU87MOWez17sHAtIoMOys",
      "authDomain": "aliuai.firebaseapp.com",
      "projectId": "aliuai",
      "storageBucket": "aliuai.firebasestorage.app",
      "messagingSenderId": "548234965981",
      "appId": "1:548234965981:web:6c0d947e75377bfdda7c34",
    },
  );

  // 🎯 O CADEADO DEFINITIVO CONTRA DUPLICIDADE NATIVA:
  try {
    // Primeiro, tentamos recuperar a conexão existente na memória nativa
    Firebase.app();
    print('🔥 [PROD] Firebase já estava conectado no Android. Reaproveitando!');
  } catch (e) {
    // Se deu erro ao recuperar, significa que REALMENTE não está inicializado.
    // Aí sim nós inicializamos do zero com segurança!
    try {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: AppConfig.shared.firebaseOptions['apiKey']!,
          authDomain: AppConfig.shared.firebaseOptions['authDomain']!,
          projectId: AppConfig.shared.firebaseOptions['projectId']!,
          storageBucket: AppConfig.shared.firebaseOptions['storageBucket']!,
          messagingSenderId: AppConfig.shared.firebaseOptions['messagingSenderId']!,
          appId: AppConfig.shared.firebaseOptions['appId']!,
        ),
      );
      print('🔥 [PROD] Firebase inicializado com sucesso do zero!');
    } catch (doubleInitError) {
      // Caso ocorra uma tentativa simultânea bizarra do Hot Restart, a gente silencia o erro de duplicado
      if (doubleInitError.toString().contains('duplicate-app')) {
        print('🔥 [PROD] Abafando erro nativo de duplicidade do Firebase.');
      } else {
        rethrow; // Se for outro erro qualquer (ex: falta de internet), repassa o erro
      }
    }
  }

  common_main.runInEnvironment('Aliuai');
}
