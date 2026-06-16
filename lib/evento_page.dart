import 'package:aliuai/service/firebase_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:intl/intl.dart';

class EventosListaPage extends StatelessWidget {
  final String cidadeId; // Filtra os eventos da cidade selecionada pelo usuário

  const EventosListaPage({super.key, required this.cidadeId});

  @override
  Widget build(BuildContext context) {
    FirebaseService firebaseService = FirebaseService();
    final DateTime agora = DateTime.now();
    const Color roxoTema = Color(0xFF7B1FA2); // 💜 Cor definida por você

    return Scaffold(
      backgroundColor: const Color(0xFF13131A), // Fundo Dark profundo para dar destaque
      appBar: AppBar(
        backgroundColor: const Color(0xFF13131A),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'O que vai rolar sô!',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text('Fique por dentro dos melhores eventos', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 🔴 FILTRO INTELIGENTE: Status ativo + não expirado + filtrado por cidade
        stream: FirebaseFirestore.instance
            .collection('eventos')
            .where('cidade_id', isEqualTo: cidadeId)
            .where('status', isEqualTo: true)
            .where('data_fim', isGreaterThanOrEqualTo: Timestamp.fromDate(agora))
            .orderBy('data_fim') // Ordena pelos que estão mais próximos de acabar
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            print(snapshot.error);
            return const Center(
              child: Text('Erro ao carregar eventos sô!', style: TextStyle(color: Colors.white)),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: roxoTema));
          }

          final eventos = snapshot.data?.docs ?? [];

          if (eventos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy_rounded, size: 64, color: Colors.grey[700]),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhum evento programado\npara os próximos dias!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: eventos.length,
            itemBuilder: (context, index) {
              final dados = eventos[index].data() as Map<String, dynamic>;

              // Tratamento das informações com segurança
              final String titulo = dados['titulo'] ?? 'Evento sem título';
              final String descricao = dados['descricao'] ?? '';
              final String endereco = dados['endereco'] ?? 'Local não informado';
              final String? bannerUrl = dados['banner'] != null && dados['banner'].toString().isNotEmpty ? dados['banner'] : null;

              final Timestamp startTimestamp = dados['data_inicio'];
              final DateTime dataInicio = startTimestamp.toDate();

              // Formatação de data amigável (Ex: "Sáb, 15:30")
              final String dataFormatada = DateFormat("E, d 'de' MMM 'às' HH:mm", 'pt_BR').format(dataInicio);

              final String? logoEstabelecimento = dados['estabelecimento_logo'];
              final String nomeEstabelecimento = dados['estabelecimento_nome'] ?? '';

              return GestureDetector(
                onTap: () => _exibirDetalhesEvento(context, dados, dataFormatada, roxoTema),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26), // Card grafite escuro
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: roxoTema.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 🖼️ SEÇÃO DO BANNER (Trata se tem imagem ou não)
                        if (bannerUrl != null)
                          Stack(
                            children: [
                              AspectRatio(
                                aspectRatio: 16 / 9, // Mantém a proporção padrão ouro
                                child: CachedNetworkImage(
                                  imageUrl: bannerUrl,
                                  fit: BoxFit.cover,
                                  // ⏳ Enquanto a imagem está sendo baixada pela primeira vez, mostra um loading discreto
                                  placeholder: (context, url) => Container(
                                    color: const Color(0xFF2D2D3A),
                                    child: const Center(
                                      child: SizedBox(width: 30, height: 30, child: CircularProgressIndicator(color: roxoTema, strokeWidth: 2)),
                                    ),
                                  ),
                                  // ⚠️ Se o link falhar ou quebrar, mostra um design elegante de erro
                                  errorWidget: (context, url, error) => Container(
                                    color: roxoTema.withOpacity(0.1),
                                    child: const Icon(Icons.broken_image_rounded, color: roxoTema, size: 32),
                                  ),
                                ),
                              ),
                              // Badge de "Confirmado/Agenda" por cima da foto
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: roxoTema, borderRadius: BorderRadius.circular(30)),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.event_available_rounded, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Agenda',
                                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: logoEstabelecimento ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
                                      fit: BoxFit.cover,
                                      width: 60,
                                      height: 60,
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
                                ),
                              ),
                            ],
                          )
                        else
                          // Layout alternativo atraente caso o lojista não suba banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [roxoTema.withOpacity(0.4), roxoTema.withOpacity(0.1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            ),
                            child: const Icon(Icons.festival_rounded, size: 48, color: Colors.white70),
                          ),

                        // 📝 DETALHES DO EVENTO
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Data em Destaque
                              Text(
                                dataFormatada.toUpperCase(),
                                style: const TextStyle(color: roxoTema, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.1),
                              ),
                              const SizedBox(height: 6),

                              // Título
                              Text(
                                titulo,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              // Título
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: roxoTema.withOpacity(0.05), // Um fundo roxo cirúrgico e bem discreto
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      color: roxoTema, // O roxo 0xFF7B1FA2 guiando o olho do usuário
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        endereco,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Descrição Curta (Ignora tags HTML simples se vier do editor)
                              Text(
                                _removerTagsHtml(descricao),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[400], fontSize: 13, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _exibirDetalhesEvento(BuildContext context, Map<String, dynamic> dados, String dataFormatada, Color roxoTema) {
    final String titulo = dados['titulo'] ?? 'Evento sem título';
    final String descricaoHtml = dados['descricao'] ?? '';
    final String endereco = dados['endereco'] ?? 'Local não informado';
    final String? bannerUrl = dados['banner'] != null && dados['banner'].toString().isNotEmpty ? dados['banner'] : null;

    final String? logoEstabelecimento = dados['estabelecimento_logo'];
    final String nomeEstabelecimento = dados['estabelecimento_nome'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que o modal cresça se o texto for longo
      backgroundColor: Colors.white, // const Color(0xFF1E1E26), // Mesmo grafite escuro do card
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        // DraggableScrollableSheet cria aquele efeito gostoso de puxar para cima e rolar o texto
        return DraggableScrollableSheet(
          initialChildSize: 0.7, // Abre ocupando 70% da tela
          minChildSize: 0.5, // Mínimo de 50%
          maxChildSize: 0.95, // Máximo de 95% da tela
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🛑 Tracinho cinza no topo (indicador visual de arrastar para fechar)
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 16),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2)),
                    ),
                  ),

                  // 🖼️ Imagem de topo do detalhe
                  if (bannerUrl != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: CachedNetworkImage(
                            imageUrl: bannerUrl,
                            fit: BoxFit.cover,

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
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: roxoTema, borderRadius: BorderRadius.circular(10)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: logoEstabelecimento ?? 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
                              fit: BoxFit.cover,
                              width: 40,
                              height: 40,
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
                        ),
                        SizedBox(width: 8),
                        Text(
                          nomeEstabelecimento,
                          style: const TextStyle(color: Color(0xFF1E1E26), fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Título Completo
                        Text(
                          titulo,
                          style: const TextStyle(color: Color(0xFF1E1E26), fontWeight: FontWeight.bold, fontSize: 22),
                        ),
                        const SizedBox(height: 16),

                        // 📍 Bloco do Endereço destacado
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: roxoTema.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dataFormatada.toUpperCase(),
                                style: TextStyle(color: roxoTema, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.1),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.location_on_rounded, color: roxoTema, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(endereco, style: const TextStyle(color: Color(0xFF1E1E26), fontSize: 13, height: 1.3)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 📜 DESCRIÇÃO COM FORMATAÇÃO HTML PURE!
                        const Text(
                          'Sobre o Evento:',
                          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 8),

                        // 🔴 O segredo está aqui: Ele pega as tags <b>, <i>, <ul> e desenha certinho na tela Dark!
                        HtmlWidget(
                          descricaoHtml.isNotEmpty ? descricaoHtml : '<i>Nenhuma descrição detalhada informada sô!</i>',
                          textStyle: const TextStyle(color: Color(0xFF1E1E26), fontSize: 14, height: 1.5),
                          customStylesBuilder: (element) {
                            // Ajusta a cor dos textos fortes (tags <b> ou <strong>) para branco puro
                            if (element.localName == 'b' || element.localName == 'strong') {
                              return {'color': 'white'};
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Função simples para limpar tags HTML básicas na listagem para não quebrar a UI
  String _removerTagsHtml(String htmlString) {
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: false);
    return htmlString.replaceAll(exp, '').trim();
  }
}
