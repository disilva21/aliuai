import 'package:aliuai/carrinho_manager.dart';
import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/models/produto_model.dart';
import 'package:aliuai/resumo_pedido_page.dart';
import 'package:aliuai/service/firebase_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class EstabelecimentoScreen extends StatefulWidget {
  final EstabelecimentoModel? loja;
  final String? lojaId;
  const EstabelecimentoScreen({super.key, required this.loja, required this.lojaId});

  @override
  State<EstabelecimentoScreen> createState() => _EstabelecimentoScreenState();
}

class _EstabelecimentoScreenState extends State<EstabelecimentoScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  // Simulando o cardápio/produtos desta loja específica
  List<ProdutoModel> produtos = [];

  EstabelecimentoModel? lojaAtiva;
  bool carregandoDadosLoja = false;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    _inicializarDadosDoEstabelecimento();
  }

  Future<void> _computarAcessoOriginal(String lojaId) async {
    final prefs = await SharedPreferences.getInstance();
    final String dataHoje = DateTime.now().toString().split(' ')[0]; // Pega só o "2026-06-09"

    // Cria uma chave única para esse lojista no dia de hoje sô
    final String chaveAcesso = 'acesso_${lojaId}_$dataHoje';

    final bool jaAcessouHoje = prefs.getBool(chaveAcesso) ?? false;

    if (!jaAcessouHoje) {
      // 🟠 1. Se é a primeira vez dele no dia, computa a leitura real do QR Code no Firestore!
      FirebaseFirestore.instance.collection('estabelecimentos').doc(lojaId).update({'total_leituras_qrcode': FieldValue.increment(1)});

      // Também grava na subcoleção para alimentar o gráfico de picos por hora
      FirebaseFirestore.instance.collection('estabelecimentos').doc(lojaId).collection('historico_metricas').add({'tipo': 'leitura_qrcode', 'criado_em': FieldValue.serverTimestamp()});

      // 💾 2. Salva no navegador do cliente para ele não pontuar de novo se der F5
      await prefs.setBool(chaveAcesso, true);
    }
  }

  Future<void> _inicializarDadosDoEstabelecimento() async {
    // CASO 1: Veio da Home ou Categoria (O modelo já está mastigado sô!)
    if (widget.loja != null) {
      lojaAtiva = widget.loja;
      // _buscarProdutosDoCardapio(); // Dispara direto a busca dos produtos sô!

      await FirebaseFirestore.instance.collection('estabelecimentos').doc(lojaAtiva!.id).update({'total_acessos_cardapio': FieldValue.increment(1)});
      return;
    }

    // CASO 2: Veio do QR Code (Só temos o ID, precisamos fazer o GET no Firestore)
    setState(() => carregandoDadosLoja = true);

    try {
      final docLoja = await _firestore.collection('estabelecimentos').doc(widget.lojaId).get();

      if (docLoja.exists && mounted) {
        setState(() {
          // Converte o DocumentSnapshot para o seu modelo de dados
          lojaAtiva = EstabelecimentoModel.fromFirestore(docLoja);
          carregandoDadosLoja = false;
        });

        await _computarAcessoOriginal(lojaAtiva!.id);

        // Com os dados da loja em mãos, busca o cardápio dela
        // _buscarProdutosDoCardapio();
      } else {
        // Contingência caso o QR Code aponte para um ID deletado ou errado sô
        if (mounted) {
          setState(() => carregandoDadosLoja = false);

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              // 1. Avisa o cliente com educação
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Uai, este estabelecimento está temporariamente indisponível! 🏪'), backgroundColor: Colors.orange, duration: Duration(seconds: 3)));

              // 2. Chuta ele de volta para a Home limpando a tela
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          });
        }
      }
    } catch (e) {
      print('Erro ao buscar estabelecimento por ID via QR Code: $e');
      if (mounted) setState(() => carregandoDadosLoja = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Agrupando os produtos por categoria para a UX ficar organizada igual aos apps grandes
    // final categorias = produtos.map((p) => p.categoriaCardapio).toSet().toList();

    // final produtosEmPromocao = produtos.where((p) => p.promocao == true).toList();
    // final produtosNormais = produtos.where((p) => p.promocao == false).toList();

    if (carregandoDadosLoja) {
      return const Scaffold(
        backgroundColor: Color(0xFF13131A),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFE65100))),
      );
    }

    if (lojaAtiva == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // 1. Avisa o cliente com educação
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Uai, este estabelecimento está temporariamente indisponível! 🏪'), backgroundColor: Colors.orange, duration: Duration(seconds: 3)));

          // 2. Chuta ele de volta para a Home limpando a tela
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });

      // Enquanto o frame roda e joga ele para a home, mostramos uma tela preta de transição rápida
      return const Scaffold(
        backgroundColor: Color(0xFF13131A),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFE65100))),
      );
    }

    // if (status == 'atrasado' || status == 'pendente' || status == 'inadimplente') {
    //   // Usamos o WidgetsBinding para o Flutter não chiar de rodar navegação no meio do build sô!
    //   WidgetsBinding.instance.addPostFrameCallback((_) {
    //     if (mounted) {
    //       // 1. Avisa o cliente com educação
    //       ScaffoldMessenger.of(
    //         context,
    //       ).showSnackBar(const SnackBar(content: Text('Uai, este estabelecimento está temporariamente indisponível! 🏪'), backgroundColor: Colors.orange, duration: Duration(seconds: 3)));

    //       // 2. Chuta ele de volta para a Home limpando a tela
    //       Navigator.of(context).popUntil((route) => route.isFirst);
    //     }
    //   });

    //   // Enquanto o frame roda e joga ele para a home, mostramos uma tela preta de transição rápida
    //   return const Scaffold(
    //     backgroundColor: Color(0xFF13131A),
    //     body: Center(child: CircularProgressIndicator(color: Color(0xFFE65100))),
    //   );
    // }

    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: FutureBuilder<List<ProdutoModel>>(
        future: _firebaseService.getProdutosDoEstabelecimento(lojaAtiva!.id),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError) {
            print(asyncSnapshot.error);
            return Center(child: Text('Erro ao carregar produtos: ${asyncSnapshot.error}'));
          }

          produtos = asyncSnapshot.data ?? [];

          // if (produtos.isEmpty) {
          //   return const Center(child: Text('Este local ainda não cadastrou produtos.'));
          // }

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
                    lojaAtiva!.nome,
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
                      // Image.network(lojaAtiva!.logo ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600', fit: BoxFit.cover),
                      CachedNetworkImage(
                        imageUrl: lojaAtiva!.logo ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
                        fit: BoxFit.cover,
                        width: 80,
                        height: 80,
                        // ⏳ Enquanto a imagem está sendo baixada pela primeira vez, mostra um loading discreto
                        placeholder: (context, url) => Container(
                          color: Colors.grey.withOpacity(0.1),
                          child: Center(
                            child: SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.blue.withOpacity(0.1), strokeWidth: 2)),
                          ),
                        ),
                        // ⚠️ Se o link falhar ou quebrar, mostra um design elegante de erro
                        errorWidget: (context, url, error) => Container(color: Colors.grey.withOpacity(0.1), child: const Icon(Icons.broken_image_rounded, size: 32)),
                      ),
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
                        onTap: () => _abrirModalDetalhes(context, lojaAtiva!.descricao, lojaAtiva!.nome),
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

                      if (lojaAtiva!.aberta == false && produtos.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.shade800),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.amber),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Atenção: Estamos fechado no momento. Você pode montar seu carrinho, mas o pedido só será atendido assim que abrirmos! 🌾',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // if (lojaAtiva!.nota > 0)
                          //   Row(
                          //     children: [
                          //       Icon(Icons.star, color: Colors.amber[700], size: 20),
                          //       const SizedBox(width: 4),
                          //       Text('${lojaAtiva!.nota}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          //       const SizedBox(width: 4),
                          //     ],
                          //   ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: lojaAtiva!.isDelivery ? Colors.green[50] : Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              lojaAtiva!.isDelivery ? 'Faz Entrega 🏍️' : 'Retirada no Local 🏪',
                              style: TextStyle(color: lojaAtiva!.isDelivery ? Colors.green[800] : Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                          if (lojaAtiva!.isDelivery)
                            Row(
                              children: [
                                const SizedBox(width: 4),
                                const Icon(Icons.access_time, color: Colors.grey, size: 18),
                                const SizedBox(width: 4),
                                Text(lojaAtiva!.tempoEntrega),
                                const SizedBox(width: 4),
                              ],
                            ),

                          if (lojaAtiva!.telefoneWhatsapp.isNotEmpty)
                            IconButton(
                              icon: const FaIcon(
                                FontAwesomeIcons.whatsapp,
                                color: Color(0xFF25D366), // 👈 A cor verde exata do WhatsApp!
                                size: 28,
                              ),
                              // label: Text(lojaAtiva!.telefoneWhatsapp, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              onPressed: () async {
                                final String numeroLimpo = lojaAtiva!.telefoneWhatsapp.replaceAll(RegExp(r'[^0-9]'), '');

                                // 2. Garante que tem o código do país (55 para o Brasil) no início do número se o lojista não digitou
                                final String numeroInternacional = numeroLimpo.startsWith('55') ? numeroLimpo : '55$numeroLimpo';

                                // 3. Usa as chaves {} para interpolar a variável do widget corretamente
                                final Uri urlWhatsapp = Uri.parse('https://wa.me/$numeroInternacional?text=${Uri.encodeComponent("Olá, gostaria de mais informações!")}');

                                if (await canLaunchUrl(urlWhatsapp)) {
                                  await launchUrl(urlWhatsapp, mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                          if (lojaAtiva!.telefoneFixo.isNotEmpty)
                            IconButton(
                              icon: Icon(
                                Icons.phone_outlined,
                                color: Colors.orange[800], // 👈 A cor verde exata do WhatsApp!
                                size: 28,
                              ),
                              // label: Text(lojaAtiva!.telefoneFixo, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                              onPressed: () {
                                final Uri launchUri = Uri(scheme: 'tel', path: lojaAtiva!.telefoneFixo);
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
                            child: Text(lojaAtiva!.endereco, style: const TextStyle(fontSize: 13, color: Colors.black87)),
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

                    // =========================================================================
                    // SEÇÃO 1 (INDEX 0): EXCLUSIVA PARA PROMOÇÕES
                    // =========================================================================
                    if (index == 0) {
                      if (produtosEmPromocao.isEmpty) return const SizedBox.shrink(); // Se não tiver promoção, não ocupa espaço

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 16.0, right: 16.0, top: 24.0, bottom: 8),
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

                          ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: produtosEmPromocao.length,
                            itemBuilder: (context, pIndex) {
                              final produto = produtosEmPromocao[pIndex];
                              if (produto.fotoUrl == '') {
                                produto.fotoUrl = null;
                              }
                              // Mantém o seu visual do Card de Promoção...
                              return InkWell(
                                onTap: () => _exibirDetalhesProduto(context, produto),
                                child: Card(
                                  margin: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                                  color: Colors.white.withOpacity(0.3),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: const Color.fromARGB(255, 245, 188, 151)!, width: 1),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.only(right: 12, left: 4),
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: produto.fotoUrl == null
                                          ? Image.network(
                                              'https://firebasestorage.googleapis.com/v0/b/aliuai.firebasestorage.app/o/imagens_defaut%2FImage-not-found.png?alt=media&token=1ed676c9-0b00-4f42-b822-74b860f91544',
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                              // Tratamento de erro caso o link da imagem quebre sô!
                                              errorBuilder: (context, error, stackTrace) => Container(
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                              ),
                                            )
                                          : CachedNetworkImage(imageUrl: produto.fotoUrl!, fit: BoxFit.cover, width: 80, height: 80),
                                    ),
                                    title: Text(produto.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Row(
                                      children: [
                                        Text(
                                          'R\$ ${produto.precoPromocional.toStringAsFixed(2).replaceAll('.', ',')}',
                                          style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'R\$ ${(produto.preco).toStringAsFixed(2).replaceAll('.', ',')}',
                                          style: const TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    trailing: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(30),
                                        onTap: () {
                                          CarrinhoManager.instance.adicionarProduto(produto);
                                          ScaffoldMessenger.of(context).clearSnackBars();
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('${produto.nome} adicionado ao carrinho! 🛒'), backgroundColor: Colors.deepOrange, duration: const Duration(seconds: 1)),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(color: Colors.red[700]!.withOpacity(0.12), shape: BoxShape.circle),
                                          child: Icon(Icons.add_shopping_cart_rounded, color: Colors.red[700], size: 18),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    }

                    // =========================================================================
                    // SEÇÃO 2 (INDEX 1): EXCLUSIVA PARA PRODUTOS NORMAIS (O RESTANTE DO CARDÁPIO)
                    // =========================================================================
                    if (index == 1) {
                      if (produtosNormais.isEmpty) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 16.0, right: 16.0, top: 24.0, bottom: 12),
                            child: Text(
                              'Nossos Produtos!',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ),

                          // 🔥 CORREÇÃO: O ListView agora varre a lista completa de produtos normais sem travar no index pai!
                          ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: produtosNormais.length,
                            itemBuilder: (context, indexProduto) {
                              final produto = produtosNormais[indexProduto];
                              return _construirCardProduto(context, produto);
                            },
                          ),
                        ],
                      );
                    }

                    return null;
                  },
                  // 🔥 TRAVA O CHILD COUNT EM 2 COLUNAS FIXAS (Promoção + Produtos Normais) sô!
                  childCount: 2,
                ),
              ),
            ],
            //  ],
          );
        },
      ),

      bottomNavigationBar:
          // lojaAtiva!.isDelivery == false ? null :
          ValueListenableBuilder<List<ItemCarrinho>>(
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
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ResumoPedidoScreen(loja: lojaAtiva!)));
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

  Widget _construirCardProduto(BuildContext context, ProdutoModel produto) {
    final String nome = produto.nome;
    final String descricao = produto.descricao;
    final double preco = (produto.preco).toDouble();
    final String? fotoUrl = produto.fotoUrl != null && produto.fotoUrl.toString().isNotEmpty ? produto.fotoUrl : null;

    final String precoFormatado = NumberFormat.simpleCurrency(locale: 'pt_BR').format(preco);

    return InkWell(
      // 🟢 CLIQUE FORA DO BOTÃO: Abre o modal de detalhes do produto
      onTap: () => _exibirDetalhesProduto(context, produto),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            if (fotoUrl != null && fotoUrl != '')
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: CachedNetworkImage(
                    imageUrl: fotoUrl,
                    fit: BoxFit.cover,
                    width: 80,
                    height: 80,
                    // ⏳ Enquanto a imagem está sendo baixada pela primeira vez, mostra um loading discreto
                    placeholder: (context, url) => Container(
                      color: Colors.grey.withOpacity(0.1),
                      child: Center(
                        child: SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.blue.withOpacity(0.1), strokeWidth: 2)),
                      ),
                    ),
                    // ⚠️ Se o link falhar ou quebrar, mostra um design elegante de erro
                    errorWidget: (context, url, error) => Container(color: Colors.grey.withOpacity(0.1), child: const Icon(Icons.broken_image_rounded, size: 32)),
                  ),
                ),
              )
            else
              Image.network(
                'https://firebasestorage.googleapis.com/v0/b/aliuai.firebasestorage.app/o/imagens_defaut%2FImage-not-found.png?alt=media&token=1ed676c9-0b00-4f42-b822-74b860f91544',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                // Tratamento de erro caso o link da imagem quebre sô!
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),

            const SizedBox(width: 12),

            // 📝 Textos (Nome, Descrição, Preço)
            Expanded(
              child: SizedBox(
                height: 83, // Trava a altura para alinhar o botão no rodapé
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          descricao,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.2),
                        ),
                      ],
                    ),

                    // Linha de Preço + Botão de Carrinho
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          precoFormatado,
                          style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 15),
                        ),

                        // 🛒 BOTÃO DE AÇÃO RÁPIDA: Adicionar ao Carrinho
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () {
                              // 🔴 EXECUTA A SUA FUNÇÃO ATUAL DE ADICIONAR AO CARRINHO AQUI:
                              CarrinhoManager.instance.adicionarProduto(produto);

                              // 🔔 Feedback visual imediato (SnackBar rápido)
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text('$nome adicionado ao carrinho! 🛒'), duration: const Duration(seconds: 1), backgroundColor: Colors.deepOrange));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.deepOrange,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.deepOrange.withOpacity(0.3)),
                              ),
                              child: Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exibirDetalhesProduto(BuildContext context, ProdutoModel produto) {
    final String nome = produto.nome;
    final String descricao = produto.descricao;
    final double preco = (produto.precoPromocional <= 0 ? produto.preco : produto.precoPromocional).toDouble();
    final String? fotoUrl = produto.fotoUrl != null && produto.fotoUrl.toString().isNotEmpty ? produto.fotoUrl : null;

    final String precoFormatado = NumberFormat.simpleCurrency(locale: 'pt_BR').format(preco);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9, // Abre em 60% da tela
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SafeArea(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Indicador de fechar
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 12, bottom: 12),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2)),
                      ),
                    ),

                    // Foto Grande do Produto
                    if (fotoUrl != null)
                      Container(
                        padding: const EdgeInsets.all(8.0),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20.0),

                            child: CachedNetworkImage(
                              imageUrl: fotoUrl,
                              fit: BoxFit.cover,

                              placeholder: (context, url) => Container(
                                color: Colors.grey.withOpacity(0.1),
                                child: Center(
                                  child: SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: Colors.blue.withOpacity(0.1), strokeWidth: 2)),
                                ),
                              ),
                              // ⚠️ Se o link falhar ou quebrar, mostra um design elegante de erro
                              errorWidget: (context, url, error) => Container(color: Colors.grey.withOpacity(0.1), child: const Icon(Icons.broken_image_rounded, size: 32)),
                            ),
                          ),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nome, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                          const SizedBox(height: 8),
                          Text(
                            precoFormatado,
                            style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Detalhes:',
                            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          Text(descricao, style: const TextStyle(color: Colors.grey, fontSize: 14, height: 1.4)),
                          const SizedBox(height: 32),

                          // Botão de Adicionar grandão no fim do modal
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.shopping_basket_rounded, color: Colors.deepOrange),
                              label: const Text(
                                'Adicionar ao Carrinho',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              onPressed: () {
                                CarrinhoManager.instance.adicionarProduto(produto);

                                Navigator.pop(context); // Fecha o modal

                                // Feedback
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$nome adicionado ao carrinho! 🛒'), backgroundColor: Colors.deepOrange));
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
