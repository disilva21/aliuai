import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UtilidadesScreen extends StatelessWidget {
  const UtilidadesScreen({super.key});

  // Lista mockada de telefones úteis da cidade
  final List<Map<String, String>> _telefones = const [
    {'nome': 'Hospital Municipal', 'numero': '3138991111', 'tipo': 'Emergência'},
    {'nome': 'Polícia Militar', 'numero': '190', 'tipo': 'Emergência'},
    {'nome': 'Conselho Tutelar', 'numero': '31988882222', 'tipo': 'Serviço Público'},
    {'nome': 'Prefeitura Municipal', 'numero': '3138992222', 'tipo': 'Serviço Público'},
    {'nome': 'Câmara de Vereadores', 'numero': '3138993333', 'tipo': 'Serviço Público'},
    {'nome': 'Rádio Local FM', 'numero': '31999994444', 'tipo': 'Entretenimento'},
  ];

  // Lista mockada de horários de ônibus (Intermunicipal / Circular)
  final List<Map<String, dynamic>> _onibus = const [
    {
      'linha': 'Porto Firme ➔ Viçosa',
      'empresa': 'Viação Unida',
      'horarios': ['06:00', '08:30', '12:15', '15:45', '18:20'],
      'tipo': 'Diário',
    },
    {
      'linha': 'Porto Firme ➔ Piranga',
      'empresa': 'Viação Pássaro Verde',
      'horarios': ['07:15', '13:00', '17:30'],
      'tipo': 'Segunda a Sexta',
    },
  ];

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
      length: 2, // Define as duas abas
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Utilidades Locais',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          bottom: TabBar(
            labelColor: const Color(0xFFE65100),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFFE65100),
            tabs: const [
              Tab(icon: Icon(Icons.phone), text: 'Telefones Úteis'),
              Tab(icon: Icon(Icons.directions_bus), text: 'Ônibus e Horários'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ABA 1: LISTA DE TELEFONES
            _buildListaTelefones(),

            // ABA 2: LISTA DE HORÁRIOS DE ÔNIBUS
            _buildListaOnibus(),
          ],
        ),
      ),
    );
  }

  Widget _buildListaTelefones() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _telefones.length,
      itemBuilder: (context, index) {
        final item = _telefones[index];
        final isEmergencia = item['tipo'] == 'Emergência';

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(item['nome']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '${item['numero']} • ${item['tipo']}',
                style: TextStyle(color: isEmergencia ? Colors.red[700] : Colors.grey[600], fontWeight: isEmergencia ? FontWeight.bold : FontWeight.normal),
              ),
            ),
            trailing: CircleAvatar(
              backgroundColor: isEmergencia ? Colors.red[50] : Colors.orange[50],
              child: IconButton(
                icon: Icon(Icons.phone_forwarded, color: isEmergencia ? Colors.red[700] : const Color(0xFFE65100)),
                onPressed: () => _fazerLigacao(item['numero']!),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildListaOnibus() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _onibus.length,
      itemBuilder: (context, index) {
        final rota = _onibus[index];

        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(rota['linha'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(6)),
                      child: Text(rota['tipo'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                Text(rota['empresa'], style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                const Divider(height: 24),
                const Text(
                  'Horários de Partida:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                // Cria chips horizontais para os horários
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (rota['horarios'] as List<String>).map((horario) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE65100).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE65100).withOpacity(0.2)),
                      ),
                      child: Text(
                        horario,
                        style: const TextStyle(color: Color(0xFFE65100), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
