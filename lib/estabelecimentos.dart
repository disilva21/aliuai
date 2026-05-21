import 'package:aliuai/carrinho_manager.dart';
import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/models/produto_model.dart';
import 'package:aliuai/resumo_pedido_page.dart';
import 'package:aliuai/service/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class EstabelecimentoScreen extends StatefulWidget {
  final EstabelecimentoModel loja;

  const EstabelecimentoScreen({super.key, required this.loja});

  @override
  State<EstabelecimentoScreen> createState() => _EstabelecimentoScreenState();
}

class _EstabelecimentoScreenState extends State<EstabelecimentoScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  // Simulando o cardápio/produtos desta loja específica
  List<ProdutoModel> produtos = [];

  @override
  Widget build(BuildContext context) {
    // Agrupando os produtos por categoria para a UX ficar organizada igual aos apps grandes
    // final categorias = produtos.map((p) => p.categoriaCardapio).toSet().toList();

    // final produtosEmPromocao = produtos.where((p) => p.promocao == true).toList();
    // final produtosNormais = produtos.where((p) => p.promocao == false).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: FutureBuilder<List<ProdutoModel>>(
        future: _firebaseService.getProdutosDoEstabelecimento(widget.loja.id),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError) {
            return Center(child: Text('Erro ao carregar produtos: ${asyncSnapshot.error}'));
          }

          produtos = asyncSnapshot.data ?? [];

          if (produtos.isEmpty) {
            return const Center(child: Text('Este local ainda não cadastrou produtos.'));
          }

          return CustomScrollView(
            slivers: [
              // 1. TOPO DA TELA COM EFEITO PARALLAX (SliverAppBar)
              SliverAppBar(
                expandedHeight: 120, // Aumentamos um tiquinho para dar espaço para a foto respirar
                pinned: true, // Mantém a barra fixa no topo ao rolar
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF1E1E26), // Cor escura de fundo para quando a barra encolher

                flexibleSpace: FlexibleSpaceBar(
                  // Deixa o título centralizado ou alinhado de forma elegante
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 56, bottom: 16), // Evita que o título bata no botão de voltar
                  title: Text(
                    widget.loja.nome,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Colors.white,
                      shadows: [Shadow(offset: Offset(0, 1), blurRadius: 4, color: Colors.black54)],
                    ),
                  ),

                  // É AQUI QUE O VISUAL MUDA COMPLETAMENTE:
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 1. Imagem de capa do estabelecimento
                      Image.network(widget.loja.logo ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600', fit: BoxFit.cover),

                      // 2. Máscara de Degradê (Clássica do iFood)
                      // Garante que a parte de baixo da foto fique escura para dar leitura excelente ao título branco
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3), // Escurece de leve o topo (ajuda a ver o ícone de voltar)
                              Colors.black.withOpacity(0.0), // Fica transparente no meio
                              Colors.black.withOpacity(0.7), // Escurece bem a base onde fica o título da loja
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // SLIVER 2: INFO DA LOJA (Nota e Tempo)
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => _abrirModalDetalhes(context, widget.loja.descricao, widget.loja.nome),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                          decoration: BoxDecoration(
                            color: Colors.grey[100], // Fundo cinza bem clarinho e moderno
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Row(
                            children: [
                              // Ícone circular destacado em Laranja Aliuai
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: const Color(0xFFE65100).withOpacity(0.1), shape: BoxShape.circle),
                                child: const Icon(Icons.access_time_filled, color: Color(0xFFE65100), size: 20),
                              ),
                              const SizedBox(width: 12),
                              // Textos explicativos
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Horários e Dias de Atendimento',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                                    ),
                                    const SizedBox(height: 2),
                                    Text('Toque para ver a agenda completa da loja', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                  ],
                                ),
                              ),
                              // Ícone discreto de seta indicando que abre algo
                              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 14),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (widget.loja.nota > 0)
                            Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber[700], size: 20),
                                const SizedBox(width: 4),
                                Text('${widget.loja.nota}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(width: 4),
                              ],
                            ),

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: widget.loja.isDelivery ? Colors.green[50] : Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              widget.loja.isDelivery ? 'Faz Entrega 🏍️' : 'Retirada no Local 🏪',
                              style: TextStyle(color: widget.loja.isDelivery ? Colors.green[800] : Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                          if (widget.loja.isDelivery)
                            Row(
                              children: [
                                const SizedBox(width: 4),
                                const Icon(Icons.access_time, color: Colors.grey, size: 18),
                                const SizedBox(width: 4),
                                Text(widget.loja.tempoEntrega),
                                const SizedBox(width: 4),
                              ],
                            ),

                          if (widget.loja.telefoneWhatsapp.isNotEmpty)
                            IconButton(
                              icon: const FaIcon(
                                FontAwesomeIcons.whatsapp,
                                color: Color(0xFF25D366), // 👈 A cor verde exata do WhatsApp!
                                size: 28,
                              ),
                              // label: Text(widget.loja.telefoneWhatsapp, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              onPressed: () async {
                                final Uri urlWhatsapp = Uri.parse('https://wa.me/$widget.loja.telefoneWhatsapp?text=Olá, gostaria de mais informações!');

                                if (await canLaunchUrl(urlWhatsapp)) {
                                  await launchUrl(urlWhatsapp, mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                          if (widget.loja.telefoneFixo.isNotEmpty)
                            IconButton(
                              icon: Icon(
                                Icons.phone_outlined,
                                color: Colors.orange[800], // 👈 A cor verde exata do WhatsApp!
                                size: 28,
                              ),
                              // label: Text(widget.loja.telefoneFixo, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              onPressed: () {
                                final Uri launchUri = Uri(scheme: 'tel', path: widget.loja.telefoneFixo);
                                launchUrl(launchUri, mode: LaunchMode.externalApplication);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      // 3. CAMPO DE ENDEREÇO COM ÍCONE
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.location_on_outlined, color: Colors.orange[800], size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(widget.loja.endereco, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              //  SLIVER 3: CARDÁPIO DINÂMICO (PROMOÇÕES NO TOPO + RESTANTE DAS CATEGORIAS)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    // 1. SEPARA OS PRODUTOS DA LOJA EM DOIS GRUPOS
                    final produtosEmPromocao = produtos.where((p) => p.promocao == true).toList();
                    final produtosNormais = produtos.where((p) => p.promocao == false).toList();

                    // Mapeia as categorias apenas dos produtos que NÃO estão em promoção
                    final categoriasRestantes = produtosNormais.map((p) => p.categoriaCardapio).toSet().toList();

                    // =========================================================================
                    // SEÇÃO EXTRA NO TOPO (INDEX 0): EXCLUSIVA PARA PROMOÇÕES
                    // =========================================================================
                    if (index == 0) {
                      if (produtosEmPromocao.isEmpty) return const SizedBox.shrink(); // Se não tiver promoção, não desenha nada

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Título Chamativo da Seção de Ofertas
                          const Padding(
                            padding: EdgeInsets.only(left: 10.0, right: 16.0, top: 16.0),
                            child: Row(
                              children: [
                                Icon(Icons.local_fire_department, color: Colors.red, size: 22),
                                SizedBox(width: 6),
                                Text(
                                  'Ofertas Imperdíveis de Hoje! 🔥',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                                ),
                              ],
                            ),
                          ),

                          // Lista vertical (ou horizontal) dos produtos em promoção com borda vermelha/laranja
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: produtosEmPromocao.length,
                            itemBuilder: (context, pIndex) {
                              final produto = produtosEmPromocao[pIndex];

                              return Card(
                                margin: const EdgeInsets.only(left: 16, right: 16, bottom: 6),
                                color: Colors.red[50]?.withOpacity(0.3), // Fundo levemente rosado/avermelhado
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.red[200]!, width: 1), // Borda de destaque
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.only(right: 8, left: 4),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      produto.fotoUrl ??
                                          'https://via.placeholder.com/80', // Usa o logo da loja como imagem do produto (pode ser substituído por uma imagem específica do produto se disponível)
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      // Caso a imagem dê erro de carregamento, mostra um ícone que quebra o galho
                                      errorBuilder: (context, error, stackTrace) => Container(
                                        width: 80,
                                        height: 80,
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(produto.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.red[700], borderRadius: BorderRadius.circular(4)),
                                        child: const Text(
                                          'PROMO',
                                          style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(produto.descricao, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'R\$ ${produto.precoPromocional.toStringAsFixed(2).replaceAll('.', ',')}',
                                        style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      Text(
                                        'R\$ ${(produto.preco).toStringAsFixed(2).replaceAll('.', ',')}',
                                        style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    CarrinhoManager.instance.adicionarProduto(produto);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${produto.nome} adicionado ao carrinho!')));
                                  },
                                ),
                              );
                            },
                          ),
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 16.0)),
                        ],
                      );
                    }

                    // =========================================================================
                    // SEÇÕES SEGUINTES (INDEX > 0): RENDERIZA O RESTANTE DO CARDÁPIO NORMAL
                    // =========================================================================
                    final categoriaIndex = index - 1;
                    if (categoriaIndex >= categoriasRestantes.length) return null;

                    final categoria = categoriasRestantes[categoriaIndex];
                    final produtosDaCategoria = produtosNormais.where((p) => p.categoriaCardapio == categoria).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // // Nome da Categoria Comum (Ex: "Bebidas", "Porções")
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        //   child: Text(
                        //     categoria,
                        //     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        //   ),
                        // ),
                        const Padding(
                          padding: EdgeInsets.only(left: 10.0, right: 16.0, top: 16.0),
                          child: Row(
                            children: [
                              // Icon(Icons.local_fire_department, color: Colors.red, size: 22),
                              // SizedBox(width: 6),
                              Text(
                                '🍽️ Nossos Produtos!',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                        // Lista de produtos comuns
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: produtosDaCategoria.length,
                          itemBuilder: (context, indexProduto) {
                            final produto = produtosDaCategoria[indexProduto];

                            return Card(
                              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 6),
                              color: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                contentPadding: const EdgeInsets.only(right: 8, left: 4),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    produto.fotoUrl ??
                                        'https://via.placeholder.com/80', // Usa o logo da loja como imagem do produto (pode ser substituído por uma imagem específica do produto se disponível)
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    // Caso a imagem dê erro de carregamento, mostra um ícone que quebra o galho
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 80,
                                      height: 80,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                title: Text(produto.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(produto.descricao, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ),
                                trailing: Text(
                                  'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
                                  style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                onTap: () {
                                  CarrinhoManager.instance.adicionarProduto(produto);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${produto.nome} adicionado ao carrinho! uai')));
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  // Somamos +1 no childCount para acomodar a nossa seção extra de promoções do topo
                  childCount: (produtos.any((p) => p.promocao == true) ? 1 : 0) + (produtos.where((p) => p.promocao == false).map((p) => p.categoriaCardapio).toSet().length),
                ),
              ),
            ],
            //  ],
          );
        },
      ),

      bottomNavigationBar: widget.loja.isDelivery == false
          ? null
          : ValueListenableBuilder<List<ItemCarrinho>>(
              valueListenable: CarrinhoManager.instance,
              builder: (context, itens, child) {
                if (itens.isEmpty) return const SizedBox.shrink(); // Carrinho vazio = some o botão

                final carrinho = CarrinhoManager.instance;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
                  ),
                  child: SafeArea(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE65100),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ResumoPedidoScreen(loja: widget.loja)));
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Color.fromARGB(153, 10, 1, 1), shape: BoxShape.circle),
                            child: Padding(
                              padding: const EdgeInsets.all(2.0),
                              child: Text(
                                '${carrinho.quantidadeTotalItens}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const Text(
                            'Ver Meu Carrinho',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'R\$ ${carrinho.valorTotalProdutos.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _construirCardProduto(ProdutoModel produto) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: produto.promocao == true ? Colors.red[50]?.withOpacity(0.3) : Colors.white, // Fundo levemente rosado/avermelhado para promoções
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: produto.promocao == true ? BorderSide(color: Colors.red[200]!, width: 1) : BorderSide.none, // Borda de destaque para promoções
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        title: Row(
          children: [
            Expanded(
              child: Text(produto.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            if (produto.promocao == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.red[700], borderRadius: BorderRadius.circular(4)),
                child: const Text(
                  'PROMO',
                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(produto.descricao, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'R\$ ${produto.preco.toStringAsFixed(2).replaceAll('.', ',')}',
              style: TextStyle(color: produto.promocao == true ? Colors.red[700] : Colors.green[800], fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (produto.promocao == true)
              Text(
                'R\$ ${produto.precoPromocional.toStringAsFixed(2).replaceAll('.', ',')}',
                style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough, fontSize: 11),
              ),
          ],
        ),
        onTap: () {
          CarrinhoManager.instance.adicionarProduto(produto);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${produto.nome} adicionado ao carrinho!')));
        },
      ),
    );
  }

  // Função que abre o painel deslizante com o HTML completo
  void _abrirModalDetalhes(BuildContext context, String htmlConteudo, String nomeLoja) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que o modal se ajuste bem se o texto for gigante
      backgroundColor: Colors.transparent, // Deixa o fundo invisível para fazermos bordas arredondadas
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7, // Ocupa 70% da altura da tela
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Barrinha cinza de arrastar (padrão de apps modernos)
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),

              // Título do Modal
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sobre $nomeLoja', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              const Divider(),

              // Conteúdo HTML com Scroll independente
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Html(
                    data: htmlConteudo,
                    style: {
                      "body": Style(
                        fontSize: FontSize(14.0),
                        color: Colors.grey[800],
                        fontFamily: 'Poppins',
                        lineHeight: LineHeight.normal, // Deixa o texto mais espaçado e gostoso de ler
                      ),
                      "strong": Style(
                        color: const Color(0xFFE65100), // Mantém o Laranja Aliuai nos destaques
                      ),
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
