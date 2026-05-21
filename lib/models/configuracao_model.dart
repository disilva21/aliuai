import 'package:cloud_firestore/cloud_firestore.dart';

class ConfiguracaoModel {
  final String chavePix;
  final String whatsappAdmin;

  ConfiguracaoModel({required this.chavePix, required this.whatsappAdmin});

  factory ConfiguracaoModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ConfiguracaoModel(chavePix: data['chave_pix'] ?? '', whatsappAdmin: data['whatsapp_admin'] ?? '011947579781');
  }
}
