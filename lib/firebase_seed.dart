import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseSeed {
  static Future<void> popularBancoInicial() async {
    final firestore = FirebaseFirestore.instance;

    print('🚀 Iniciando o Seed do Banco de Dados para o aliuai...');

    try {
      // // 2. CRIAR A CIDADE DE PORTO FIRME
      final cidadeId = 'cd_porto_firme';
      // await firestore.collection('cidades').doc(cidadeId).set({'nome': 'Porto Firme', 'estado': 'MG'});
      // print('✅ Cidade Porto Firme criada com sucesso!');

      // 3. CRIAR UM ESTABELECIMENTO DE EXEMPLO (Pizzaria)
      // LOJA 1: RESTAURANTE (Pizzaria do Porto - Já existente, atualizando)
      await firestore.collection('estabelecimentos').doc('loja_pizzaria_porto').set({
        'nome': 'Pizzaria do Porto',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_restaurantes',
        'nota': 4.9,
        'tempo_entrega': '30-45 min',
        'telefone_whatsapp': '5531999999999',
        'ativo': true,
      });

      await firestore.collection('estabelecimentos').doc('loja_disk_agua_gas').set({
        'nome': 'Disk Água e Gás Central',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_bebidas', // Vinculado a Distribuidoras & Bebidas
        'nota': 4.9,
        'tempo_entrega': '15-30 min',
        'telefone_whatsapp': '5531944444444',
        'ativo': true,
        'is_delivery': true, // Faz entrega rápida de moto/carro
        'descricao': 'Entrega rápida de gás de cozinha (P13), água mineral de 20L e bebidas trincando para o seu churrasco!',
        'endereco': 'Av. Governador Valadares, nº 200, Centro',
        'telefone_fixo': '3138994444',
      });

      // LOJA 7: BOUTIQUE / MODA
      await firestore.collection('estabelecimentos').doc('loja_uai_chic_boutique').set({
        'nome': 'Uai Chic Boutique',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_moda', // Vinculado a Moda & Beleza
        'nota': 4.7,
        'tempo_entrega': 'Combinar Retirada',
        'telefone_whatsapp': '5531933333333',
        'ativo': true,
        'is_delivery': false, // Focado em vitrine e retirada local
        'descricao': 'Moda masculina, feminina e acessórios com as melhores tendências. Venha conhecer nossa vitrine virtual, uai!',
        'endereco': 'Rua Direita, nº 88, Loja A, Centro',
        'telefone_fixo': '',
      });

      // LOJA 2: LANCHONETE (Burguer Uai)
      final lojaIdBurguer = 'loja_burguer_uai';
      await firestore.collection('estabelecimentos').doc(lojaIdBurguer).set({
        'nome': 'Burguer Uai & Cia',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_restaurantes',
        'nota': 4.8,
        'tempo_entrega': '20-35 min',
        'telefone_whatsapp': '5531988888888',
        'ativo': true,
      });
      await _popularProdutos(lojaIdBurguer, [
        {'nome': 'X-Mineiro', 'descricao': 'Pão, blend artesanal, queijo canastra derretido, pernil desfiado e maionese.', 'preco': 24.00, 'categoria_cardapio': 'Lanches', 'disponivel': true},
        {'nome': 'Batata Suprema', 'descricao': 'Porção de batata frita com cheddar e bacon picado.', 'preco': 18.50, 'categoria_cardapio': 'Porções', 'disponivel': true},
      ]);

      // LOJA 3: FARMÁCIA (Drogaria Porto Firme)
      final lojaIdFarmacia = 'loja_drogaria_porto';
      await firestore.collection('estabelecimentos').doc(lojaIdFarmacia).set({
        'nome': 'Drogaria Porto Firme',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_farmacias',
        'nota': 4.7,
        'tempo_entrega': '15-25 min',
        'telefone_whatsapp': '5531977777777',
        'ativo': true,
      });
      await _popularProdutos(lojaIdFarmacia, [
        {
          'nome': 'Dipirona Monoidratada 500mg',
          'descricao': 'Caixa com 10 comprimidos analgésicos.',
          'preco': 6.20,
          'preco_original': 9.90,
          'categoria_cardapio': 'Medicamentos',
          'disponivel': true,
          'promocao': true,
        },
        {
          'nome': 'Protetor Solar FPS 60',
          'descricao': 'Toque seco, ideal para o dia a dia na roça ou cidade.',
          'preco': 49.90,
          'preco_original': 59.90,
          'categoria_cardapio': 'Perfumaria',
          'disponivel': true,
          'promocao': false,
        },
      ]);

      // LOJA 4: MERCADO (Supermercado Mineirão)
      final lojaIdMercado = 'loja_supermercado_mineirao';
      await firestore.collection('estabelecimentos').doc(lojaIdMercado).set({
        'nome': 'Supermercado Mineirão',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_mercados',
        'nota': 4.6,
        'tempo_entrega': '40-60 min',
        'telefone_whatsapp': '5531966666666',
        'ativo': true,
      });
      await _popularProdutos(lojaIdMercado, [
        {'nome': 'Arroz Tipo 1 (5kg)', 'descricao': 'Pacote de arroz agulhinha de excelente qualidade.', 'preco': 26.90, 'categoria_cardapio': 'Mercearia', 'disponivel': true},
        {'nome': 'Café Tradicional Moído 500g', 'descricao': 'Aquele café forte e encorpado para passar na hora.', 'preco': 18.20, 'categoria_cardapio': 'Matinal', 'disponivel': true},
      ]);

      // LOJA 5: SERVIÇO / OFICINA (Mecânica do Juninho)
      final lojaIdServico = 'loja_mecanica_juninho';
      await firestore.collection('estabelecimentos').doc(lojaIdServico).set({
        'nome': 'Mecânica e Auto Peças Juninho',
        'cidade_id': cidadeId,
        'categoria_id': 'cat_servicos',
        'nota': 5.0,
        'tempo_entrega': 'Consultar prazo', // Para serviços pode ser um aviso
        'telefone_whatsapp': '5531955555555',
        'ativo': true,
      });
      await _popularProdutos(lojaIdServico, [
        {'nome': 'Troca de Óleo + Filtro', 'descricao': 'Mão de obra inclusa para carros populares.', 'preco': 150.00, 'categoria_cardapio': 'Manutenção', 'disponivel': true},
        {'nome': 'Alinhamento e Balanceamento', 'descricao': 'Revisão completa da suspensão dianteira.', 'preco': 80.00, 'categoria_cardapio': 'Serviços', 'disponivel': true},
      ]);

      print('✅ Subcoleção de produtos criada com sucesso!');
      print('🎉 Banco de dados do aliuai populado com sucesso total!');
    } catch (e) {
      print('❌ Erro ao rodar o Seed do banco: $e');
    }
  }

  // Função auxiliar interna para limpar e cadastrar os produtos sem duplicar
  static Future<void> _popularProdutos(String lojaId, List<Map<String, dynamic>> listaProdutos) async {
    final firestore = FirebaseFirestore.instance;
    final subcolecao = firestore.collection('estabelecimentos').doc(lojaId).collection('produtos');

    // 1. Limpa os produtos antigos para evitar duplicar ao rodar várias vezes
    final antigos = await subcolecao.get();
    for (var doc in antigos.docs) {
      await doc.reference.delete();
    }

    // 2. Insere os novos produtos
    for (var produto in listaProdutos) {
      await subcolecao.add(produto);
    }
    print('   ↳ Produtos da loja [$lojaId] populados!');
  }

  static Future<void> popularBancoInicialCategorias() async {
    final firestore = FirebaseFirestore.instance;

    print('🚀 Iniciando o Seed do Banco de Dados para o aliuai...');

    try {
      // 1. CRIAR AS CATEGORIAS DO GUIA COMERCIAL
      // Usamos IDs manuais e fixos para facilitar o relacionamento depois
      final categorias = {
        'cat_restaurantes': {'nome': 'Restaurantes', 'icone': 'restaurant', 'ordem': 1, 'cor': '#E65100'},
        'cat_farmacias': {'nome': 'Farmácias', 'icone': 'local_pharmacy', 'ordem': 2, 'cor': '#F44336'},
        'cat_mercados': {'nome': 'Mercados', 'icone': 'shopping_basket', 'ordem': 3, 'cor': '#4CAF50'},
        'cat_servicos': {'nome': 'Serviços', 'icone': 'build', 'ordem': 4, 'cor': '#2196F3'},
        'cat_utilidades': {'nome': 'Utilidades', 'icone': 'info', 'ordem': 5, 'cor': '#607D8B'},
        'cat_bebidas': {'nome': 'Distribuidoras & Bebidas', 'icone': 'sports_bar', 'ordem': 6, 'cor': '#9C27B0'},
        'cat_moda': {'nome': 'Moda & Beleza', 'icone': 'checkroom', 'ordem': 7, 'cor': '#9C27B0'},
      };

      for (var entry in categorias.entries) {
        await firestore.collection('categorias').doc(entry.key).set(entry.value);
      }
      print('✅ Categorias criadas com sucesso!');

      print('🎉 Banco de dados do aliuai populado com sucesso total!');
    } catch (e) {
      print('❌ Erro ao rodar o Seed do banco: $e');
    }
  }
}
