import 'package:aliuai/models/produto_model.dart';
import 'package:flutter/material.dart';

// Representa um item adicionado com sua quantidade
class ItemCarrinho {
  final ProdutoModel produto;
  int quantidade;

  ItemCarrinho({required this.produto, this.quantidade = 1});

  double get total => produto.promocao ? produto.precoPromocional * quantidade : produto.preco * quantidade;
}

class CarrinhoManager extends ValueNotifier<List<ItemCarrinho>> {
  // Singleton para acessar o carrinho em qualquer lugar do app
  static final CarrinhoManager instance = CarrinhoManager._internal();
  CarrinhoManager._internal() : super([]);

  // Adiciona item ou aumenta a quantidade se já existir
  // void adicionarProduto(ProdutoModel produto) {
  //   final index = value.indexWhere((item) => item.produto.id == produto.id);

  //   if (index >= 0) {
  //     value[index].quantidade++;
  //   } else {
  //     value.add(ItemCarrinho(produto: produto));
  //   }
  //   notifyListeners(); // Avisa a UI para atualizar
  // }

  void adicionarProduto(ProdutoModel produto) {
    // 1. Criamos uma nova cópia da lista na memória (Isso força o Flutter a notar a mudança)
    final listaAtual = List<ItemCarrinho>.from(value);

    final index = listaAtual.indexWhere((item) => item.produto.id == produto.id);

    if (index != -1) {
      // Se o produto já existe, aumenta a quantidade
      listaAtual[index].quantidade++;
    } else {
      // Se é novo, adiciona à lista
      listaAtual.add(ItemCarrinho(produto: produto, quantidade: 1));
    }

    // 2. Aqui está o segredo: ao reatribuir a nova lista ao '.value',
    // todos os ValueListenableBuilders da tela acordam e recalculam tudo!
    value = listaAtual;
  }

  // Remove o item ou diminui a quantidade
  // void removerProduto(ProdutoModel produto) {
  //   final index = value.indexWhere((item) => item.produto.id == produto.id);

  //   if (index >= 0) {
  //     if (value[index].quantidade > 1) {
  //       value[index].quantidade--;
  //     } else {
  //       value.removeAt(index);
  //     }
  //     notifyListeners();
  //   }
  // }

  void removerProduto(ProdutoModel produto) {
    // 1. Criamos a cópia da lista
    final listaAtual = List<ItemCarrinho>.from(value);

    final index = listaAtual.indexWhere((item) => item.produto.id == produto.id);

    if (index != -1) {
      if (listaAtual[index].quantidade > 1) {
        listaAtual[index].quantidade--;
      } else {
        // Se era a última unidade, remove do carrinho de vez
        listaAtual.removeAt(index);
      }

      // 2. Atualiza o valor para disparar a reconstrução da UI
      value = listaAtual;
    }
  }

  void limparCarrinho() {
    value = [];
    notifyListeners();
  }

  // Cálculos do Carrinho
  double get valorTotalProdutos => value.fold(0, (soma, item) => soma + item.total);
  int get quantidadeTotalItens => value.fold(0, (soma, item) => soma + item.quantidade);

  // GERA A MENSAGEM FORMATADA PARA O WHATSAPP
  String gerarTextoWhatsApp({required String nomeCliente, required String endereco, required String formaPagamento, double taxaEntrega = 5.00}) {
    StringBuffer buffer = StringBuffer();

    buffer.writeln('🚀 *NOVO PEDIDO - ALIUAI* 🚀\n');
    buffer.writeln('----------------------------------');

    for (var item in value) {
      buffer.writeln('${item.quantidade}x *${item.produto.nome}* (R\$ ${item.produto.preco.toStringAsFixed(2)})');
      if (item.produto.descricao.isNotEmpty) {
        buffer.writeln(' _Obs: Sem cebola, por exemplo_'); // Opcional se colocar campo de obs
      }
      buffer.writeln();
    }

    buffer.writeln('----------------------------------');
    buffer.writeln('Subtotal: R\$ ${valorTotalProdutos.toStringAsFixed(2)}');
    buffer.writeln('Taxa de Entrega: R\$ ${taxaEntrega.toStringAsFixed(2)}');
    buffer.writeln('*Total Geral: R\$ ${(valorTotalProdutos + taxaEntrega).toStringAsFixed(2)}*\n');

    buffer.writeln('📌 *DADOS DE ENTREGA*');
    buffer.writeln('Cliente: $nomeCliente');
    buffer.writeln('Endereço: $endereco');
    buffer.writeln('Pagamento: $formaPagamento');

    return Uri.encodeComponent(buffer.toString()); // Codifica os espaços e quebras de linha para a URL
  }
}
