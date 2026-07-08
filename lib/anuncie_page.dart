import 'package:aliuai/service/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AnuncieScreen extends StatefulWidget {
  const AnuncieScreen({super.key});

  @override
  State<AnuncieScreen> createState() => _AnuncieScreenState();
}

class _AnuncieScreenState extends State<AnuncieScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String chavePix = '';
  String whatsappAdmin = '5511947579781';

  @override
  void initState() {
    _firebaseService.getConfiguracoes().then((configuracoes) {
      if (configuracoes.isNotEmpty) {
        final config = configuracoes.first;
        setState(() {
          chavePix = config.chavePix;
          whatsappAdmin = config.whatsappAdmin;
        });
      }
    });
    super.initState();
  }

  // Função para abrir o WhatsApp do ADMINISTRADOR do app
  Future<void> _falarComAdmin() async {
    // Insira aqui o SEU número de telefone com o código do país e DDD
    // Exemplo: 55 (Brasil) 31 (DDD) 999999999

    final mensagem = StringBuffer();
    mensagem.writeln('*Olá! Gostaria de anunciar no aplicativo aliuai.* 🚀');
    mensagem.writeln('Quero saber mais sobre os planos de destaque e promoções.');

    final textoCodificado = Uri.encodeComponent(mensagem.toString());

    final Uri urlWhatsapp = Uri.parse('https://wa.me/$whatsappAdmin?text=$textoCodificado');

    if (await canLaunchUrl(urlWhatsapp)) {
      await launchUrl(urlWhatsapp, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text(
          'Anuncie no aliuai',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Imagem ou Ícone principal
            const Icon(Icons.rocket_launch, size: 72, color: Color(0xFFE65100)),
            const SizedBox(height: 16),
            const Text(
              'Sua marca vista por toda a cidade! 🌍',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Gere mais vendas e tráfego para o seu negócio aparecendo no aplicativo de delivery e guia local mais querido da região.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4),
            ),
            const SizedBox(height: 32),

            // LISTA DE VANTAGENS
            _construirItemVantagem(Icons.visibility, 'Alta Visibilidade', 'Apareça na tela inicial de milhares de usuários locais diariamente.'),
            _construirItemVantagem(Icons.ads_click, 'Promova seus produtos', 'Exiba ofertas especiais, combos e promoções diretamente no app para atrair mais clientes.'),
            _construirItemVantagem(Icons.trending_up, 'Planos Acessíveis', 'Formatos de anúncio que cabem no bolso do pequeno e do grande comerciante.'),

            const SizedBox(height: 40),

            // BOTÃO DE CHAMADA PARA AÇÃO (CTA)
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // Verde do WhatsApp
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.chat),
                label: const Text('Conversar pelo WhatsApp', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: _falarComAdmin,
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  // 1. O endereço da porteira do seu painel sô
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
                icon: const Icon(Icons.open_in_browser_rounded, color: Colors.orange),
                label: const Text(
                  'Ir para o Painel do Lojista 💻',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.orange, width: 2),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget auxiliar para desenhar a lista de vantagens bonitinha
  Widget _construirItemVantagem(IconData icone, String titulo, String descricao) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFE65100).withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icone, color: const Color(0xFFE65100), size: 20),
          ),
          const SizedBox(width: 16),

          // Textos explicativos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 2),
                Text(descricao, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
