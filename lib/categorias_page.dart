import 'package:aliuai/estabelecimentos.dart';
import 'package:aliuai/models/estabelecimento_model.dart';
import 'package:aliuai/service/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CategoriaScreen extends StatefulWidget {
  final String categoriaId;
  final String categoriaNome;

  const CategoriaScreen({super.key, required this.categoriaId, required this.categoriaNome});

  @override
  State<CategoriaScreen> createState() => _CategoriaScreenState();
}

class _CategoriaScreenState extends State<CategoriaScreen> {
  Future<String> _buscarCidadeFiltro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('cidade_id') ?? 'kAVXQ5EK1cmV2ESNvoK2'; // 'porto_firme' como padrão de segurança
  }

  String _cidadeIdAtual = 'kAVXQ5EK1cmV2ESNvoK2';

  @override
  void initState() {
    super.initState();
    _buscarCidadeFiltro().then((cidadeId) {
      setState(() {
        // Atualiza o estado com o ID da cidade recuperada
        _cidadeIdAtual = cidadeId;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          widget.categoriaNome,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      // 🔐 1. Primeiro garantimos que sabemos qual é a cidade do filtro!
      body: FutureBuilder<String>(
        future: _buscarCidadeFiltro(),
        builder: (context, snapshotCidade) {
          if (snapshotCidade.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Se achou a cidade no SharedPreferences usa ela, senão usa o padrão sô
          final String cidadeIdPronta = snapshotCidade.data ?? 'kAVXQ5EK1cmV2ESNvoK2';

          // 📡 2. Agora sim, com a cidade travada, abrimos o Stream dos dados reais!
          return StreamBuilder<List<EstabelecimentoModel>>(
            stream: firebaseService.streamEstabelecimentosPorCategoria(cidadeId: cidadeIdPronta, categoriaId: widget.categoriaId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                print("Erro Firestore: ${snapshot.error}"); // Ajuda no debug sô!
                return const Center(child: Text('Uai, deu erro ao carregar os estabelecimentos!'));
              }

              final lojas = snapshot.data ?? [];

              if (lojas.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32.0),
                        child: Text(
                          'Nenhum(a) ${widget.categoriaNome} encontrado',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final Uri url = Uri.parse('https://painel.aliuai.com.br');

                          try {
                            // 2. Tenta abrir o navegador externo do celular/PC
                            if (await canLaunchUrl(url)) {
                              // Fecha a modal antes para o app ficar limpo uai
                              Navigator.pop(context);

                              // Dispara o link direto no Chrome/Safari sô
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication, // Força abrir no navegador de verdade
                              );
                            } else {
                              throw 'Não consegui abrir a porteira do link sô!';
                            }
                          } catch (e) {
                            print("Erro ao tentar ir para o painel: $e");
                            // Caso dê algum soluço, avisa o caboclo na tela
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uai, não consegui abrir o navegador. Tente acessar painel.aliuai.com.br manualmente sô!')));
                          }
                        },
                        icon: const Icon(Icons.rocket_launch, color: Colors.white),
                        label: Text(
                          'Seja o primeiro a divulgar!',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange, // Cor do AliUai sô!
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: lojas.length,
                itemBuilder: (context, index) {
                  final loja = lojas[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                    child: ListTile(
                      tileColor: Colors.white,
                      contentPadding: const EdgeInsets.all(12),
                      leading: SizedBox(
                        width: 60,
                        height: 60,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            loja.logo ??
                                'https://firebasestorage.googleapis.com/v0/b/aliuai.firebasestorage.app/o/imagens_defaut%2FImage-not-found.png?alt=media&token=1ed676c9-0b00-4f42-b822-74b860f91544',
                            height: 60,
                            width: 60,
                            fit: BoxFit.cover,
                            // Tratamento de erro caso o link da imagem quebre sô!
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),
                      title: Text(loja.nome, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              decoration: BoxDecoration(color: loja.isDelivery ? Colors.green[50] : Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                              child: Text(
                                loja.isDelivery ? 'Faz Entrega 🏍️' : 'Retirada no Local 🏪',
                                style: TextStyle(color: loja.isDelivery ? Colors.green[800] : Colors.blue[800], fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // if (loja.nota > 0)
                            //   Row(
                            //     children: [
                            //       Icon(Icons.star, color: Colors.amber[700], size: 16),
                            //       const SizedBox(width: 4),
                            //       Text(
                            //         loja.nota.toString(),
                            //         style: TextStyle(color: Colors.amber[700], fontWeight: FontWeight.bold),
                            //       ),
                            //     ],
                            //   ),
                          ],
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => EstabelecimentoScreen(loja: loja, lojaId: null)));
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
