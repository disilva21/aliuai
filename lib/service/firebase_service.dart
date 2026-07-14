import 'package:aliuai/models/configuracao_model.dart';
import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/models/produto_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 1. BUSCAR CATEGORIAS DO GUIA COMERCIAL
  // Retorna um Future pois as categorias não mudam a todo segundo.
  Future<List<Map<String, dynamic>>> getCategorias() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('categorias').orderBy('ordem').get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'id': doc.id,
          'nome': data['nome'] ?? '',
          'icone': data['icone'] ?? 'store',
          // Armazenamos a cor como String Hexadecimal no Firebase (Ex: "#E65100")
          'corHex': data['cor'] ?? '#E65100',
        };
      }).toList();
    } catch (e) {
      print('Erro ao buscar getCategorias: $e');
      return [];
    }
  }

  // 2. ESCUTAR ESTABELECIMENTOS EM TEMPO REAL (STREAM)
  // Retorna um Stream para que, se uma loja fechar ou mudar o tempo de entrega,
  // a Home do aliuai atualize na hora para o usuário.
  Stream<List<EstabelecimentoModel>> streamEstabelecimentos(String cidadeId) {
    try {
      return _firestore
          .collection('estabelecimentos')
          // .where('cidade_id', isEqualTo: cidadeId)
          .where('cidades_expansao', arrayContains: cidadeId)
          .where('status_pagamento', isEqualTo: 'em_dia')
          .where('plano_atual', isNotEqualTo: 'indefinido')
          // .where('plano_atual', whereIn: ['inicial', 'intermediario', 'master'])
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) => EstabelecimentoModel.fromFirestore(doc)).toList();
          });
    } catch (e) {
      print('Erro ao buscar streamEstabelecimentos: $e');
      return Stream.value([]);
    }
  }

  // 3. BUSCAR CARDÁPIO / PRODUTOS DE UM ESTABELECIMENTO SPECÍFICO
  // Busca na subcoleção 'produtos' interna do documento da loja
  Future<List<ProdutoModel>> getProdutosDoEstabelecimento(String estabelecimentoId) async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('estabelecimentos').doc(estabelecimentoId).collection('produtos').where('disponivel', isEqualTo: true).get();

      return snapshot.docs.map((doc) => ProdutoModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('Erro ao buscar getProdutosDoEstabelecimento: $e');
      return [];
    }
  }

  // 4. ESCUTAR ESTABELECIMENTOS FILTRADOS POR CATEGORIA (STREAM)
  Stream<List<EstabelecimentoModel>> streamEstabelecimentosPorCategoria({required String cidadeId, required String categoriaId}) {
    try {
      return _firestore
          .collection('estabelecimentos')
          // .where('cidade_id', isEqualTo: cidadeId)
          .where('cidades_expansao', arrayContains: cidadeId)
          .where('categoria_id', isEqualTo: categoriaId)
          .where('plano_atual', isNotEqualTo: 'indefinido')
          .where('status_pagamento', isEqualTo: 'em_dia')
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) => EstabelecimentoModel.fromFirestore(doc)).toList();
          });
    } catch (e) {
      print('Erro ao buscar streamEstabelecimentosPorCategoria: $e');
      return Stream.value([]);
    }
  }

  // // 5. BUSCAR PRODUTOS EM PROMOÇÃO (STREAM OU FUTURE)
  // Stream<List<ProdutoModel>> streamProdutosEmPromocao(String cidadeId) {
  //   try {
  //     return _firestore
  //         .collectionGroup('produtos') // Busca em TODAS as subcoleções "produtos" do banco
  //         .where('promocao', isEqualTo: true)
  //         .where('disponivel', isEqualTo: true)
  //         // .where('cidade_id', isEqualTo: cidadeId)
  //         // .where('cidades_atendidas', arrayContains: cidadeId)
  //         .snapshots()
  //         .map((snapshot) {
  //           return snapshot.docs.map((doc) => ProdutoModel.fromFirestore(doc)).toList();
  //         });
  //   } catch (e) {
  //     print(e);
  //     return Stream.value([]);
  //   }
  // }

  // 5. BUSCAR PRODUTOS EM PROMOÇÃO (SUPER ECONÔMICO sô!)
  Stream<List<ProdutoModel>> streamProdutosEmPromocao(String cidadeId) {
    try {
      // 📡 1. Abre uma escuta para saber quais lojas atendem a cidade do cliente agora
      return _firestore.collection('estabelecimentos').where('cidades_expansao', arrayContains: cidadeId).snapshots().asyncMap((lojasSnap) async {
        if (lojasSnap.docs.isEmpty) return <ProdutoModel>[];

        // 🆔 Pega os IDs apenas das lojas que importam (ex: ["lojaA", "lojaB"])
        List<String> idsLojasValidas = lojasSnap.docs.map((doc) => doc.id).toList();

        List<ProdutoModel> todasAsPromocoesdaCidade = [];

        // 🌾 2. Vai direto na subcoleção de cada loja parceira buscar as promoções dela.
        // O Firestore lê direto na fonte, sem trazer lixo de outras cidades!
        for (String lojaId in idsLojasValidas) {
          QuerySnapshot produtosSnap = await _firestore.collection('estabelecimentos').doc(lojaId).collection('produtos').where('promocao', isEqualTo: true).where('disponivel', isEqualTo: true).get();

          for (var doc in produtosSnap.docs) {
            todasAsPromocoesdaCidade.add(ProdutoModel.fromFirestore(doc));
          }
        }

        return todasAsPromocoesdaCidade;
      });
    } catch (e) {
      print('Erro ao buscar promoções de forma econômica: $e');
      return Stream.value([]);
    }
  }

  // Adicione no seu firebase_service.dart
  Future<EstabelecimentoModel?> getEstabelecimentoPorId(String lojaId) async {
    try {
      final doc = await _firestore.collection('estabelecimentos').doc(lojaId).get();
      if (doc.exists) {
        return EstabelecimentoModel.fromFirestore(doc);
      }
    } catch (e) {
      print('Erro ao buscar estabelecimento por ID getEstabelecimentoPorId: $e');
    }
    return null;
  }

  // 6. BUSCAR CIDADES ATIVAS PARA SELEÇÃO INICIAL
  Future<List<Map<String, dynamic>>> getCidadesAtivas() async {
    try {
      final snapshot = await _firestore
          .collection('cidades')
          .where('ativo', isEqualTo: true) // Opcional: traz apenas cidades que já têm comércios parceiros
          .get();

      // Transforma os documentos do Firestore em uma lista de Mapas legível para a UI
      return snapshot.docs.map((doc) {
        return {'id': doc.id, 'nome': doc.data()['nome'] ?? 'Cidade sem nome', 'uf': doc.data()['uf'] ?? 'UF não especificada'};
      }).toList();
    } catch (e) {
      print('Erro ao buscar cidades ativas getCidadesAtivas: $e');
      // Retorna uma lista vazia caso dê algum problema (o FutureBuilder vai saber tratar)
      return [];
    }
  }

  // 3. BUSCAR CARDÁPIO / PRODUTOS DE UM ESTABELECIMENTO SPECÍFICO
  // Busca na subcoleção 'produtos' interna do documento da loja
  Future<List<ConfiguracaoModel>> getConfiguracoes() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('configuracoes').get();

      return snapshot.docs.map((doc) => ConfiguracaoModel.fromFirestore(doc)).toList();
    } catch (e) {
      print('Erro ao buscar configuracoes: $e');
      return [];
    }
  }
}
