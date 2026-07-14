import 'package:aliuai/anuncie_page.dart';
import 'package:aliuai/categorias_page.dart';
import 'package:aliuai/estabelecimentos.dart';
import 'package:aliuai/evento_page.dart';
import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/models/produto_model.dart';
import 'package:aliuai/service/firebase_service.dart';
import 'package:aliuai/utilidades_page.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:html' as html;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  String _cidadeAtual = "Carregando...";
  String _ufAtual = "";
  String _cidadeIdAtual = ""; // Armazena o ID da cidade para consultas mais precisas no Firebase

  final TextEditingController _searchController = TextEditingController();
  String _termoBusca = '';

  // Função auxiliar para converter a string Hex do Firebase em Color no Flutter
  Color _converterHexParaColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  // Mapeamento manual de strings do Firebase para Icons do Flutter
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'local_pharmacy':
        return Icons.local_pharmacy;
      case 'shopping_basket':
        return Icons.shopping_basket;
      case 'event_available_rounded':
        return Icons.calendar_month_rounded;
      case 'sports_bar':
        return Icons.sports_bar;
      case 'home_repair_service':
        return Icons.home_repair_service;
      case 'checkroom':
        return Icons.checkroom;
      case 'info':
        return Icons.diversity_3_rounded;
      case 'build':
        return Icons.build;
      default:
        return Icons.store;
    }
  }

  Future<void> limparCidadeSelecionada() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Remove apenas as chaves da cidade para forçar o app a pedir a seleção de novo
      await prefs.remove('cidade_id');
      await prefs.remove('cidade_nome');
      await prefs.remove('cidade_uf');

      // Se você quiser resetar ABSOLUTAMENTE TUDO do SharedPreferences, use:
      // await prefs.clear();

      print('Memória local zerada com sucesso, uai!');
    } catch (e) {
      print('Erro ao limpar SharedPreferences: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    // limparCidadeSelecionada(); // Limpa a cidade selecionada toda vez que a HomeScreen é iniciada (apenas para testes)
    // _verificarUrlDiretaDoHosting();
    _carregarCidadeSalva();
  }

  // void _verificarUrlDiretaDoHosting() {
  //   // Adicionamos um micro-delay para o Flutter terminar de desenhar o frame inicial antes de mudar de tela
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     try {
  //       // Pega a URL real que está escrita no navegador de produção
  //       final String urlAtual = html.window.location.href;
  //       final Uri uri = Uri.parse(urlAtual);

  //       // Se a URL contiver a query '?loja='
  //       if (uri.queryParameters.containsKey('loja')) {
  //         final String? idDaLoja = uri.queryParameters['loja'];

  //         if (idDaLoja != null && idDaLoja.isNotEmpty && mounted) {
  //           // Força o roteamento pulando da Home direto para a barraca da Cecília sô!
  //           Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => EstabelecimentoScreen(lojaId: idDaLoja, loja: null)));
  //         }
  //       }
  //     } catch (e) {
  //       print('Erro ao interceptar rota direta na Web: $e');
  //     }
  //   });
  // }

  Future<void> _carregarCidadeSalva() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _cidadeAtual = prefs.getString('cidade_nome') ?? 'Selecione uma cidade';
      _ufAtual = prefs.getString('cidade_uf') ?? '';
      _cidadeIdAtual = prefs.getString('cidade_id') ?? ''; // Carrega o ID da cidade para usar nas consultas do Firebase
    });
  }

  Future<void> _salvarNovaCidade(String id, String nome, String uf) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cidade_id', id); // Salvando o ID também, útil para filtros futuros!
    await prefs.setString('cidade_nome', nome);
    await prefs.setString('cidade_uf', uf);

    setState(() {
      _cidadeAtual = nome;
      _ufAtual = uf;
      _cidadeIdAtual = id;
    });

    //💡 DICA: Se precisar recarregar as promoções da tela principal, você pode disparar um callback aqui
  }

  void _mostrarDialogoTrocaCidade() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DialogTrocaCidade(
          onCidadeSelecionada: (id, nome, uf) {
            _salvarNovaCidade(id, nome, uf);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70.0),
        child: AppBar(
          backgroundColor: Color(0xFF1E1E26),
          elevation: 0,
          title: Container(
            height: 80,
            margin: const EdgeInsets.only(top: 10.0),
            padding: const EdgeInsets.only(left: 10.0, top: 5, bottom: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    children: [
                      TextSpan(
                        text: 'ali',
                        style: TextStyle(color: Colors.white), // Altera para #1E1E26 se o fundo for claro
                      ),
                      TextSpan(
                        text: 'uai',
                        style: TextStyle(color: Color(0xFFE65100)), // O seu Laranja Efí oficial!
                      ),
                    ],
                  ),
                ),

                InkWell(
                  onTap: _mostrarDialogoTrocaCidade,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 4.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Color(0xFFE65100)),
                        const SizedBox(width: 4),
                        Text(
                          _ufAtual.isNotEmpty ? "$_cidadeAtual - $_ufAtual" : _cidadeAtual,
                          style: const TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_drop_down, size: 16, color: Colors.white70),
                      ],
                    ),
                  ),
                ),

                // Row(
                //   children: [
                //     Icon(Icons.location_on, size: 14, color: Colors.grey[200]),
                //     const SizedBox(width: 4),
                //     Text(_cidadeNomeAtual, style: TextStyle(color: Colors.grey[200], fontSize: 12)),
                //   ],
                // ),
              ],
            ),
          ),
          actions: [
            // 1. ÍCONE DE ANUNCIAR (Foguete ou Megafone)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10), // Centraliza o botão verticalmente
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  // Se o AppBar for Laranja, o botão ganha um fundo branco bem sutil (com opacidade)
                  // Se o AppBar for Branco, você pode usar Colors.orange[50]
                  // backgroundColor: Colors.white.withOpacity(0.2),
                  // foregroundColor: Colors.white, // Cor do texto e do ícone
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Deixa as bordas arredondadas e modernas
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                ),
                icon: const Icon(Icons.campaign, size: 18), // O ícone do megafone menorzinho
                label: const Text('Anuncie', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AnuncieScreen()));
                },
              ),
            ),
            // IconButton(
            //   icon: Icon(Icons.notifications_none, color: Colors.grey[800]),
            //   onPressed: () {},
            // ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. BARRA DE PESQUISA
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (valor) {
                    if (_searchController.text.isNotEmpty && _searchController.text.length > 1) {
                      setState(() {
                        _termoBusca = valor.toLowerCase(); // Atualiza o termo em caixa baixa
                      });
                    }
                  },
                  decoration: InputDecoration(
                    icon: const Icon(Icons.search, color: Colors.grey),
                    hintText: 'O que você procura ali, uai?',
                    border: InputBorder.none,
                    // OPCIONAL: Adiciona um botão de "X" para limpar a busca se tiver algo digitado
                    suffixIcon: _termoBusca.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _termoBusca = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // 2. SEÇÃO: GUIA COMERCIAL (LOAD DO FIREBASE VIA FUTUREBUILDER)
            if (_termoBusca.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Text('Guia Comercial & Serviços', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),

              FutureBuilder<List<Map<String, dynamic>>>(
                future: _firebaseService.getCategorias(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final categorias = snapshot.data ?? [];
                  if (categorias.isEmpty) {
                    return const Padding(padding: EdgeInsets.all(16.0), child: Text('Nenhuma categoria encontrada.'));
                  }

                  // 🎯 ENVELOPAMOS COM SIZEDBOX PARA CONTROLAR A ALTURA DA GRADE DE 3 LINHAS
                  return SizedBox(
                    height: 340, // Aumentamos um tiquinho de nada para o texto de 2 linhas caber folgado!
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, // Força as 3 linhas fixas
                        crossAxisSpacing: 10, // Espaço vertical entre as linhas
                        mainAxisSpacing: 12, // Espaço horizontal entre os cards
                        childAspectRatio: 1.0, // 🎯 Deixamos 1.0 (quadrado perfeito) para dar mais largura ao texto!
                      ),
                      itemCount: categorias.length,
                      itemBuilder: (context, index) {
                        final cat = categorias[index];
                        final cor = _converterHexParaColor(cat['corHex']);
                        int icone = 58780;
                        try {
                          icone = int.parse(cat['icone']);
                        } catch (e) {}

                        return InkWell(
                          onTap: () {
                            if (cat['nome'] == 'Utilidades') {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => UtilidadesScreen(cidadeId: _cidadeIdAtual)));
                            } else if (cat['nome'] == 'Eventos') {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => EventosListaPage(cidadeId: _cidadeIdAtual)));
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoriaScreen(categoriaId: cat['id'], categoriaNome: cat['nome']),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            // Retiramos a largura fixa limitante para o childAspectRatio trabalhar livre!
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: cor.withOpacity(0.1), shape: BoxShape.circle),
                                  child: Icon(IconData(icone, fontFamily: 'MaterialIcons'), size: 26, color: cor),
                                ),
                                const SizedBox(height: 6),
                                // 🎯 O CORAÇÃO DO AJUSTE: Texto que aceita quebrar linha sem cortar!
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                                  child: Text(
                                    cat['nome'],
                                    style: const TextStyle(
                                      fontSize: 10.5, // Fonte ligeiramente menor para encaixar melhor
                                      fontWeight: FontWeight.w600,
                                      height: 1.1, // Diminui o espaço entre as linhas se quebrar
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2, // 🎯 AGORA ACEITA ATÉ 2 LINHAS! Cabem nomes grandes sô!
                                    softWrap: true, // Permite a quebra automática de palavra
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),
            ],

            // ------------ 3. SEÇÃO: PROMOÇÕES IMPERDÍVEIS ------------
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Ofertas Pipocando Ali, Uai! 🔥',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),

            StreamBuilder<List<ProdutoModel>>(
              stream: _firebaseService.streamProdutosEmPromocao(_cidadeIdAtual),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  print(snapshot.error);
                  return const Center(child: Text('Erro ao carregar as ofertas, uai!'));
                }

                final produtosEmOferta = snapshot.data ?? [];

                if (produtosEmOferta.isEmpty) {
                  return const Center(
                    child: Padding(padding: EdgeInsets.all(24.0), child: Text('Nenhuma promoção ativa no momento.')),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: produtosEmOferta.length,
                  itemBuilder: (context, index) {
                    final produto = produtosEmOferta[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          // 1. Exibe um aviso visual rápido de "carregando" se necessário
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Abrindo loja, uai...'), duration: Duration(milliseconds: 500)));

                          // 2. Busca os dados completos da loja dona do produto usando o ID salvo
                          final lojaCompleta = await _firebaseService.getEstabelecimentoPorId(produto.estabelecimentoId);

                          if (lojaCompleta != null) {
                            // 3. Navega para a tela interna da loja
                            Navigator.push(context, MaterialPageRoute(builder: (context) => EstabelecimentoScreen(loja: lojaCompleta, lojaId: null)));
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                // Ícone da Tag de Desconto
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl:
                                        produto.fotoUrl ??
                                        'https://firebasestorage.googleapis.com/v0/b/aliuai.firebasestorage.app/o/imagens_defaut%2FImage-not-found.png?alt=media&token=1ed676c9-0b00-4f42-b822-74b860f91544',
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
                                const SizedBox(width: 12),

                                // Detalhes do Produto
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        produto.nome,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        produto.descricao,
                                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      // Substitua a linha antiga do preço por este bloco completo de Row:
                                      Row(
                                        children: [
                                          // Preço promocional atual em destaque
                                          Text(
                                            'R\$ ${produto.precoPromocional.toStringAsFixed(2).replaceAll('.', ',')}',
                                            style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          const SizedBox(width: 8),

                                          // PREÇO ANTIGO RISCADO (De volta ao jogo!)
                                          // Criamos uma lógica simples: se por acaso o preço antigo não estiver preenchido,
                                          // ele calcula um valor estimado simulado para o visual não quebrar
                                          Text(
                                            'R\$ ${(produto.preco).toStringAsFixed(2).replaceAll('.', ',')}',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              decoration: TextDecoration.lineThrough, // Faz o efeito riscado
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 6),

                                          // Tag discreta de desconto (Opcional, melhora muito o visual)
                                          // Container(
                                          //   padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          //   decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(4)),
                                          //   child: Text(
                                          //     'OFF',
                                          //     style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.bold, fontSize: 9),
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Seta indicando que o card vai abrir uma nova tela
                                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // 3. SEÇÃO: DESTAQUES (LOAD REAL EM TEMPO REAL VIA STREAMBUILDER)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(_termoBusca.isEmpty ? 'Destaques' : 'Resultados da Busca', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),

            StreamBuilder<List<EstabelecimentoModel>>(
              stream: _firebaseService.streamEstabelecimentos(_cidadeIdAtual),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  print(snapshot.error);
                  return const Center(child: Text('Erro ao carregar os dados comerciais, uai!'));
                }

                // 1. Pega todas as lojas vindas da nuvem
                final todasAsLojas = snapshot.data ?? [];

                // 2. FILTRA AS LOJAS LOCALMENTE NA MEMÓRIA
                final lojas = todasAsLojas.where((loja) {
                  final nomeLoja = loja.nome.toLowerCase();
                  // Retorna verdadeiro se o nome da loja contiver o termo digitado
                  return nomeLoja.contains(_termoBusca);
                }).toList();

                // 3. Se a busca não encontrar nada, avisa o usuário
                if (lojas.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(_termoBusca.isEmpty ? 'Nenhum comércio aberto na sua região ainda.' : 'Uai, não achamos nenhuma loja com esse nome!', style: TextStyle(color: Colors.grey[600])),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lojas.length,
                  itemBuilder: (context, index) {
                    final loja = lojas[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      child: Container(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          tileColor: Colors.white,
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
                            child: Stack(
                              clipBehavior: Clip.none, // Permite o logo "sair" um pouquinho para fora da imagem
                              children: [
                                // 🖼️ Foto de Capa do Estabelecimento
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    loja.logo ??
                                        'https://firebasestorage.googleapis.com/v0/b/aliuai.firebasestorage.app/o/imagens_defaut%2FImage-not-found.png?alt=media&token=1ed676c9-0b00-4f42-b822-74b860f91544',
                                    height: 100,
                                    width: 160,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                // 🎯 O LOGO FLUTUANTE
                                // Positioned(
                                //   bottom: -15,
                                //   left: 12,
                                //   child: Container(
                                //     decoration: BoxDecoration(
                                //       shape: BoxShape.circle,
                                //       border: Border.all(color: Colors.white, width: 2), // Borda branca para dar destaque
                                //       boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                                //     ),
                                //     child: CircleAvatar(radius: 20, backgroundColor: Colors.white, backgroundImage: NetworkImage(loja.logo ?? 'https://via.placeholder.com/50')),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          title: Text(loja.nome, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          subtitle: Row(
                            children: [
                              if (loja.nota > 0) Icon(Icons.star, color: Colors.amber[700], size: 16),
                              if (loja.nota > 0) const SizedBox(width: 4),
                              if (loja.nota > 0)
                                Text(
                                  loja.nota.toString(),
                                  style: TextStyle(color: Colors.amber[700], fontWeight: FontWeight.bold),
                                ),
                              if (loja.nota > 0) const SizedBox(width: 12),
                              if (loja.isDelivery) Icon(Icons.access_time, color: Colors.grey, size: 14),
                              if (loja.isDelivery) const SizedBox(width: 4),
                              if (loja.isDelivery) Text(loja.tempoEntrega, style: const TextStyle(fontSize: 12)),
                              if (loja.isDelivery) SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: loja.isDelivery ? Colors.green[50] : Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                                child: Text(
                                  loja.isDelivery ? 'Faz Entrega 🏍️' : 'Retirada no Local 🏪',
                                  style: TextStyle(color: loja.isDelivery ? Colors.green[800] : Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => EstabelecimentoScreen(loja: loja, lojaId: null)));
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// =======================================================================
// WIDGET DO DIÁLOGO ATUALIZADO (BUSCANDO APENAS CIDADES DO FIREBASE)
// =======================================================================
class DialogTrocaCidade extends StatefulWidget {
  final Function(String id, String nome, String uf) onCidadeSelecionada;

  const DialogTrocaCidade({super.key, required this.onCidadeSelecionada});

  @override
  State<DialogTrocaCidade> createState() => _DialogTrocaCidadeState();
}

class _DialogTrocaCidadeState extends State<DialogTrocaCidade> {
  String? _cidadeSelecionadaId;
  bool _carregando = true;

  // Armazena a lista mapeada de cidades ativas do banco
  List<Map<String, dynamic>> _cidadesComLojistas = [];

  @override
  void initState() {
    super.initState();
    _buscarCidadesAtivasDoFirebase();
  }

  Future<void> _buscarCidadesAtivasDoFirebase() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('cidades')
          .where('ativo', isEqualTo: true) // Traz apenas onde há praça aberta
          .get();

      final List<Map<String, dynamic>> cidadesMapeadas = snapshot.docs.map((doc) {
        final dados = doc.data();
        return {'id': doc.id, 'nome': dados['nome'] ?? 'Cidade sem nome', 'uf': dados['uf'] ?? ''};
      }).toList();

      // Organiza por ordem alfabética do nome da cidade
      cidadesMapeadas.sort((a, b) => a['nome'].compareTo(b['nome']));

      setState(() {
        _cidadesComLojistas = cidadesMapeadas;
        _carregando = false;
      });
    } catch (e) {
      print('Erro ao carregar cidades ativas: $e');
      setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Selecionar Região',
        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE65100)),
      ),
      content: _carregando
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator(color: Color(0xFFE65100))),
            )
          : _cidadesComLojistas.isEmpty
          ? const Text('Nenhuma região disponível com parceiros no momento, uai.')
          : DropdownButtonFormField<String>(
              value: _cidadeSelecionadaId,
              hint: const Text('Escolha uma cidade ativa'),
              decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              items: _cidadesComLojistas.map((cidade) {
                return DropdownMenuItem<String>(value: cidade['id'], child: Text("${cidade['nome']} - ${cidade['uf']}"));
              }).toList(),
              onChanged: (id) {
                setState(() => _cidadeSelecionadaId = id);
              },
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE65100),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _cidadeSelecionadaId == null
              ? null
              : () {
                  // Encontra a cidade selecionada para extrair o nome e o uf limpos
                  final cidade = _cidadesComLojistas.firstWhere((c) => c['id'] == _cidadeSelecionadaId);

                  widget.onCidadeSelecionada(cidade['id'], cidade['nome'], cidade['uf']);
                  Navigator.pop(context);
                },
          child: const Text('Confirmar', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
