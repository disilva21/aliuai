import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/models/mascara.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'carrinho_manager.dart';

class ResumoPedidoScreen extends StatefulWidget {
  final EstabelecimentoModel loja;

  const ResumoPedidoScreen({super.key, required this.loja});

  @override
  State<ResumoPedidoScreen> createState() => _ResumoPedidoScreenState();
}

class _ResumoPedidoScreenState extends State<ResumoPedidoScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers para capturar os dados do cliente
  final _nomeController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _bairroController = TextEditingController();
  final _observacaoController = TextEditingController();
  final _celularController = TextEditingController();

  // Opção padrão de pagamento
  String _formaPagamento = 'Dinheiro';

  @override
  void dispose() {
    _nomeController.dispose();
    _enderecoController.dispose();
    _bairroController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  // Função central para montar o texto e disparar para o WhatsApp nativo
  Future<void> _enviarPedidoWhatsApp() async {
    if (!_formKey.currentState!.validate()) return;

    final carrinho = CarrinhoManager.instance;
    final itens = carrinho.value;

    if (itens.isEmpty) return;

    final nomeCliente = _nomeController.text.trim();
    final enderecoCliente = _enderecoController.text.trim();
    final bairroCliente = _bairroController.text.trim();
    final observacao = _observacaoController.text.trim();
    final celularCliente = _celularController.text.trim();

    double totalGeral = carrinho.value.fold<double>(0.0, (total, item) => total + (item.produto.promocao ? item.produto.precoPromocional : item.produto.preco) * item.quantidade);

    if (widget.loja.isDelivery && widget.loja.taxaEntrega > 0) {
      // Adiciona a taxa de entrega ao total geral se a loja tiver uma taxa definida
      totalGeral += widget.loja.taxaEntrega;
    }

    final int milissegundos = DateTime.now().millisecondsSinceEpoch;

    final int numeroDoPedidoData = milissegundos % 1000000;

    await FirebaseFirestore.instance.collection('pedidos').add({
      'pedido': '$numeroDoPedidoData', // Geramos um ID legível para o cliente
      'estabelecimento_id': widget.loja.id,
      'cidade_id': widget.loja.cidadeId, // Pegando do dropdown
      'nome_cliente': nomeCliente,
      'status': 'pendente', // Status inicial do pedido
      'criado_em': FieldValue.serverTimestamp(),
      'forma_pagamento': _formaPagamento,
      'observacao': observacao,
      'origem': 'app',
      'entrega': widget.loja.isDelivery,
      'celular': celularCliente,
      'total': totalGeral,
      'endereco': widget.loja.isDelivery ? '$enderecoCliente, $bairroCliente' : 'Retirada no Local - ${widget.loja.endereco}',
      'taxa_entrega': widget.loja.isDelivery ? widget.loja.taxaEntrega : 0.0,
      'itens': itens
          .map(
            (item) => {
              'produto_id': item.produto.id,
              'nome_produto': item.produto.nome,
              'quantidade': item.quantidade,
              'preco_unitario': item.produto.promocao ? item.produto.precoPromocional : item.produto.preco,
            },
          )
          .toList(),
    });

    // 1. Cabeçalho do Pedido
    StringBuffer mensagem = StringBuffer();
    mensagem.writeln('*📌 NOVO PEDIDO ($numeroDoPedidoData) - ALIUAI*');
    mensagem.writeln('--------------------------------');
    mensagem.writeln('*Cliente:* $nomeCliente');
    mensagem.writeln('*Celular:* $celularCliente');
    // 2. Condicional de Entrega / Retirada baseado na flag do estabelecimento
    if (widget.loja.isDelivery) {
      mensagem.writeln('*Tipo:* Entrega 🏍️');
      mensagem.writeln('*Endereço:* $enderecoCliente');
      mensagem.writeln('*Bairro:* $bairroCliente');
    } else {
      mensagem.writeln('*Tipo:* Retirada no Local 🏪');
      mensagem.writeln('*Endereço da Loja:* ${widget.loja.endereco}');
    }

    mensagem.writeln('*Forma de Pagamento:* $_formaPagamento');

    if (_observacaoController.text.trim().isNotEmpty) {
      mensagem.writeln('*Obs:* $observacao');
    }

    mensagem.writeln('--------------------------------');
    mensagem.writeln('*ITENS DO PEDIDO:*');

    // 3. Listagem dos Itens e quantidades
    for (var item in itens) {
      final totalItem = (item.produto.promocao ? item.produto.precoPromocional : item.produto.preco) * item.quantidade;
      mensagem.writeln('• ${item.quantidade}x _${item.produto.nome}_');
      if (item.produto.descricao.isNotEmpty) {
        mensagem.writeln('  └ Valor: R\$ ${totalItem.toStringAsFixed(2).replaceAll('.', ',')}');
      }
    }

    mensagem.writeln('--------------------------------');
    mensagem.writeln('*Taxa de Entrega: R\$ ${widget.loja.taxaEntrega.toStringAsFixed(2).replaceAll('.', ',')}*');
    mensagem.writeln('--------------------------------');

    mensagem.writeln('--------------------------------');
    mensagem.writeln('*Total Geral: R\$ ${totalGeral.toStringAsFixed(2).replaceAll('.', ',')}*');
    mensagem.writeln('--------------------------------');
    mensagem.writeln('Obrigado! Pedido enviado via app _aliuai_.');

    // 4. Montagem da URL padrão internacional do WhatsApp
    final textoCodificado = Uri.encodeComponent(mensagem.toString());

    String numeroLimpo = widget.loja.telefoneWhatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (!numeroLimpo.startsWith('55')) {
      numeroLimpo = '55$numeroLimpo';
    }

    final Uri urlWhatsapp = Uri.parse('https://wa.me/$numeroLimpo?text=$textoCodificado');

    // 5. Abre o aplicativo do WhatsApp diretamente
    if (await canLaunchUrl(urlWhatsapp)) {
      await launchUrl(urlWhatsapp, mode: LaunchMode.externalApplication);
      // Limpa o carrinho após despachar com sucesso
      carrinho.limparCarrinho();
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uai, não consegui abrir o WhatsApp!')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // final carrinho = CarrinhoManager.instance;

    // final totalGeral = carrinho.value.fold<double>(0.0, (total, item) => total + (item.produto.promocao ? item.produto.precoPromocional : item.produto.preco) * item.quantidade);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Fechamento do Pedido',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // SEÇÃO 1: INFORMAÇÕES DO CLIENTE
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dados de Entrega/Contato',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nomeController,
                        decoration: const InputDecoration(labelText: 'Seu Nome', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu nome, uai' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        keyboardType: TextInputType.phone,
                        controller: _celularController,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly, // Garante que só entram números antes de aplicar a máscara
                          MascaraTelefoneFormatter(), // Aplica a formatação do (XX) XXXXX-XXXX
                        ],
                        decoration: const InputDecoration(labelText: 'Celular / WhatsApp', hintText: '(31) 99999-9999', prefixIcon: Icon(Icons.phone_outlined), border: OutlineInputBorder()),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu celular, uai' : null,
                      ),

                      // Exibe campos de endereço APENAS se a loja aceitar Delivery
                      if (widget.loja.isDelivery) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _enderecoController,
                          decoration: const InputDecoration(labelText: 'Rua e Número', prefixIcon: Icon(Icons.home_outlined), border: OutlineInputBorder()),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Cadê a rua e o número?' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _bairroController,
                          decoration: const InputDecoration(labelText: 'Bairro', prefixIcon: Icon(Icons.map_outlined), border: OutlineInputBorder()),
                          validator: (v) => v == null || v.trim().isEmpty ? 'Digite o seu bairro' : null,
                        ),
                      ] else ...[
                        // Se não fizer entrega, exibe o lembrete de retirada
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.storefront, color: Colors.blue[800]),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Este estabelecimento trabalha apenas com *Retirada no Balcão*. Seu pedido será enviado e você retira no local.',
                                  style: TextStyle(fontSize: 12, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _observacaoController,
                        decoration: const InputDecoration(labelText: 'Observações (Ex: ponto de referência, tirar cebola)', prefixIcon: Icon(Icons.edit_note), border: OutlineInputBorder()),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ==========================================
              // SEÇÃO: ITENS ESCOLHIDOS (AGORA INTERATIVA!)
              // ==========================================
              ValueListenableBuilder<List<ItemCarrinho>>(
                valueListenable: CarrinhoManager.instance,
                builder: (context, itensNoCarrinho, child) {
                  if (itensNoCarrinho.isEmpty) {
                    return const Card(
                      color: Colors.white,
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: Text('Uai, seu carrinho ficou vazio!')),
                      ),
                    );
                  }

                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Itens Escolhidos 🛒',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                          ),
                          const SizedBox(height: 12),

                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: itensNoCarrinho.length,
                            itemBuilder: (context, index) {
                              final item = itensNoCarrinho[index];
                              final subtotalItem = item.produto.promocao ? item.produto.precoPromocional : item.produto.preco;
                              final totalItem = subtotalItem * item.quantidade;

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Row(
                                  children: [
                                    // SELETOR DE QUANTIDADE INTEGRADO ( - NUMERO + )
                                    Container(
                                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                                      child: Row(
                                        children: [
                                          // Botão de Menos (Diminui ou deleta)
                                          IconButton(
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            icon: const Icon(Icons.remove, size: 16, color: Colors.red),
                                            onPressed: () {
                                              CarrinhoManager.instance.removerProduto(item.produto);
                                            },
                                          ),
                                          Text('${item.quantidade}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                          // Botão de Mais (Soma mais um item)
                                          IconButton(
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            icon: const Icon(Icons.add, size: 16, color: Colors.green),
                                            onPressed: () {
                                              CarrinhoManager.instance.adicionarProduto(item.produto);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Nome do produto
                                    Expanded(
                                      child: Text(
                                        item.produto.nome,
                                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),

                                    // Preço Total do Item
                                    Text(
                                      'R\$ ${totalItem.toStringAsFixed(2).replaceAll('.', ',')}',
                                      style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // SEÇÃO 2: FORMA DE PAGAMENTO
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Forma de Pagamento',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _formaPagamento,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        items: ['Dinheiro', 'Cartão de Crédito/Débito', 'Pix'].map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
                        onChanged: (novoValor) {
                          setState(() {
                            _formaPagamento = novoValor!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.loja.isDelivery) const SizedBox(height: 12),
              if (widget.loja.isDelivery)
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Taxa de Entrega',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                            ),
                            Text(
                              widget.loja.isDelivery
                                  ? widget.loja.taxaEntrega > 0
                                        ? 'R\$ ${widget.loja.taxaEntrega.toStringAsFixed(2).replaceAll('.', ',')}'
                                        : 'Grátis'
                                  : 'Retirada no Local - Sem Taxa',
                              style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              if (!widget.loja.isDelivery)
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Retire no local',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // SEÇÃO 3: REVISÃO DE VALORES
              ValueListenableBuilder<List<ItemCarrinho>>(
                valueListenable: CarrinhoManager.instance,
                builder: (context, itens, child) {
                  // O fold roda de ponta a ponta na lista atualizada recalculando o subtotal
                  double totalGeral = itens.fold<double>(0.0, (total, item) => total + (item.produto.promocao ? item.produto.precoPromocional : item.produto.preco) * item.quantidade);
                  if (widget.loja.isDelivery && widget.loja.taxaEntrega > 0) {
                    totalGeral += widget.loja.taxaEntrega;
                  }
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total do Pedido:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(
                            'R\$ ${totalGeral.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // BOTÃO CENTRAL DE ENVIO PARA O WHATSAPP
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366), // Cor oficial do WhatsApp
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.send),
                  label: const Text('Enviar Pedido pelo WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  onPressed: _enviarPedidoWhatsApp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
