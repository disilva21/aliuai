import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';

class UtilidadesScreen extends StatefulWidget {
  final String cidadeId; // 🔴 Recebe o ID da cidade selecionada no app do cliente

  const UtilidadesScreen({super.key, required this.cidadeId});

  @override
  State<UtilidadesScreen> createState() => _UtilidadesScreenState();
}

class _UtilidadesScreenState extends State<UtilidadesScreen> {
  // Função para abrir o discador nativo do celular
  Future<void> _fazerLigacao(String numero) async {
    final Uri url = Uri.parse('tel:$numero');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // 🔴 Mudou para 3 abas agora (Telefones, Ônibus e Eventos)
      child: Scaffold(
        backgroundColor: Colors.grey[100], // Alinhado com o tema escuro do Aliuai
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E1E26),
          elevation: 0,
          title: const Text(
            'Utilidades',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: const TabBar(
            labelColor: Color(0xFFE65100),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFFE65100),
            tabs: [
              Tab(icon: Icon(Icons.phone), text: 'Telefones Públicos'),
              Tab(icon: Icon(Icons.directions_bus), text: 'Ônibus'),
              // Tab(icon: Icon(Icons.event), text: 'Eventos'), // 🔴 Nova Aba
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildListaStream(tipo: 'telefone'),
            _buildListaStream(tipo: 'onibus'),
            // _buildListaStream(tipo: 'evento'),
          ],
        ),
      ),
    );
  }

  // 🔴 Centraliza as buscas do banco em um único componente reativo
  Widget _buildListaStream({required String tipo}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('utilidades_locais')
          .where('cidade_id', isEqualTo: widget.cidadeId) // Filtra pela cidade ativa
          .where('tipo', isEqualTo: tipo)
          .orderBy('ordem') // Filtra pelo tipo da aba
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFE65100)));
        }

        if (snapshot.hasError) {
          print("Erro Firestore: ${snapshot.error}"); // Ajuda no debug sô!
          return const Center(child: Text('Uai, deu erro ao carregar utilidades!'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text('Nenhum registro para esta categoria sô!', style: const TextStyle(color: Colors.grey, fontSize: 14)),
          );
        }

        final listaItens = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: listaItens.length,
          itemBuilder: (context, index) {
            final dados = listaItens[index].data() as Map<String, dynamic>;

            // Renderiza o card correto baseado no tipo de aba
            if (tipo == 'telefone') return _cardTelefone(dados);
            if (tipo == 'onibus') return _cardOnibus(dados);
            // return _cardEvento(dados); // Se for evento
          },
        );
      },
    );
  }

  // Card de Telefone adaptado para ler do Firebase
  Widget _cardTelefone(Map<String, dynamic> item) {
    final String nome = item['titulo'] ?? '';
    final String numero = item['subtitulo'] ?? '';
    final String observacao = item['detalhes'] ?? '';
    final bool isEmergencia = observacao.toLowerCase().contains('emergência') || nome.toLowerCase().contains('hospital');

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        title: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(nome, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0, left: 10),
          child: Html(
            data: observacao,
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
        trailing: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextButton.icon(
            onPressed: () {
              _fazerLigacao(numero);
            },
            label: Text(numero, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            iconAlignment: IconAlignment.end,
            icon: Icon(Icons.phone_enabled_rounded, color: Colors.redAccent, size: 22),
          ),
        ),
      ),
    );
  }

  // Card de Ônibus adaptado para ler a String de Horários do Firebase
  Widget _cardOnibus(Map<String, dynamic> rota) {
    final String linha = rota['titulo'] ?? '';
    final String itinerario = rota['subtitulo'] ?? '';
    final String horariosRaw = rota['detalhes'] ?? '';

    // Divide os horários por vírgula se o admin tiver digitado separado por vírgula
    final List<String> listaHorarios = horariosRaw.isNotEmpty ? horariosRaw.split(',').map((e) => e.trim()).toList() : [];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(itinerario, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(linha, style: TextStyle(fontSize: 14)),
            const Divider(height: 24, color: Colors.grey),
            const Text('Horários de Partida:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            listaHorarios.isEmpty
                ? Text(horariosRaw, style: const TextStyle(color: Color(0xFFE65100)))
                : Html(
                    data: horariosRaw,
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

            // Wrap(
            //     spacing: 8,
            //     runSpacing: 8,
            //     children: listaHorarios.map((horario) {
            //       return Container(
            //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            //         decoration: BoxDecoration(
            //           color: const Color(0xFFE65100).withOpacity(0.08),
            //           borderRadius: BorderRadius.circular(8),
            //           border: Border.all(color: const Color(0xFFE65100).withOpacity(0.2)),
            //         ),
            //         child: Text(
            //           horario,
            //           style: const TextStyle(color: Color(0xFFE65100), fontWeight: FontWeight.bold, fontSize: 15),
            //         ),
            //       );
            //     }).toList(),
            //   ),
          ],
        ),
      ),
    );
  }

  // 🔴 NOVO: Card de Eventos Local da Cidade
  Widget _cardEvento(Map<String, dynamic> evento) {
    final String titulo = evento['titulo'] ?? '';
    final String dataLocal = evento['subtitulo'] ?? '';
    final String descricao = evento['detalhes'] ?? '';
    final String urlImagem = evento['imagem'] ?? '';

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (urlImagem.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: urlImagem,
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
            padding: const EdgeInsets.all(16.0),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_month, color: Color(0xFFE65100), size: 16),
                    const SizedBox(width: 6),
                    Text(
                      dataLocal,
                      style: const TextStyle(color: Color(0xFFE65100), fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const Divider(height: 20, color: Colors.grey),
                Text(descricao, style: TextStyle(fontSize: 14, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
