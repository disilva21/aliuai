import 'package:cloud_firestore/cloud_firestore.dart';

class EstabelecimentoModel {
  final String id;
  final String nome;
  final String cidadeId;
  final String categoriaId;
  final double nota;
  final String tempoEntrega;
  final String telefoneWhatsapp;
  final bool ativo;
  final bool isDelivery;
  final String descricao;
  final String endereco;
  final String telefoneFixo;
  final double taxaEntrega; // Adicionamos a taxa de entrega para mostrar no card da loja
  final String? logo; // URL da logo do estabelecimento (opcional)
  final bool aberta;

  EstabelecimentoModel({
    required this.id,
    required this.nome,
    required this.cidadeId,
    required this.categoriaId,
    required this.nota,
    required this.tempoEntrega,
    required this.telefoneWhatsapp,
    required this.ativo,
    required this.isDelivery, // Por padrão, consideramos que o estabelecimento é delivery
    required this.descricao,
    required this.endereco,
    required this.telefoneFixo,
    this.taxaEntrega = 0.0, // Valor padrão para taxa de entrega
    this.logo,
    required this.aberta,
  });

  // Converte o DocumentSnapshot do Firestore para o Objeto Dart
  factory EstabelecimentoModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return EstabelecimentoModel(
      id: doc.id,
      nome: data['nome'] ?? '',
      cidadeId: data['cidade_id'] ?? '',
      categoriaId: data['categoria_id'] ?? '',
      nota: (data['nota'] ?? 0.0).toDouble(),
      tempoEntrega: data['tempo_entrega'] ?? '',
      telefoneWhatsapp: data['telefone_whatsapp'] ?? '',
      ativo: data['ativo'] ?? false,
      isDelivery: data['is_delivery'] ?? true,
      descricao: data['descricao'] ?? '',
      endereco: data['endereco'] ?? '',
      telefoneFixo: data['telefone_fixo'] ?? '',
      taxaEntrega: (data['taxa_entrega'] ?? 0.0).toDouble(),
      logo: data['logo_url'],
      aberta: data['aberta'] ?? false,
    );
  }

  // Útil caso precise criar um painel administrativo para cadastrar lojas
  Map<String, dynamic> toFirestore() {
    return {
      'nome': nome,
      'cidade_id': cidadeId,
      'categoria_id': categoriaId,
      'nota': nota,
      'tempo_entrega': tempoEntrega,
      'telefone_whatsapp': telefoneWhatsapp,
      'ativo': ativo,
      'taxa_entrega': taxaEntrega,
    };
  }
}
