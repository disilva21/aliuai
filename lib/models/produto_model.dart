import 'package:cloud_firestore/cloud_firestore.dart';

class ProdutoModel {
  final String id;
  final String nome;
  final String descricao;
  final double preco;
  final double precoPromocional; // Para mostrar o preço antigo riscado em promoções
  final String categoriaCardapio; // Ex: "Lanches", "Bebidas"
  final bool disponivel;
  final bool promocao;
  final String estabelecimentoId;
  final String cidadeId;
  final String? fotoUrl; // URL da foto do produto (pode ser opcional)

  ProdutoModel({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.precoPromocional,
    required this.categoriaCardapio,
    required this.disponivel,
    required this.promocao,
    required this.estabelecimentoId,
    required this.cidadeId,
    this.fotoUrl,
  });

  factory ProdutoModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    final String lojaId = doc.reference.parent.parent?.id ?? '';
    return ProdutoModel(
      id: doc.id,
      nome: data['nome'] ?? '',
      estabelecimentoId: lojaId, // Salva o ID do dono aqui
      descricao: data['descricao'] ?? '',
      preco: (data['preco'] ?? 0.0).toDouble(),
      precoPromocional: (data['preco_promocional'] ?? 0.0).toDouble(),
      categoriaCardapio: data['categoria_cardapio'] ?? '',
      disponivel: data['disponivel'] ?? true,
      promocao: data['promocao'] ?? false,
      cidadeId: data['cidade_id'] ?? '',
      fotoUrl: data['foto_url'],
    );
  }
}
