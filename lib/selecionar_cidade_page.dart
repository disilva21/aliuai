import 'package:aliuai/home_page.dart';
import 'package:aliuai/service/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SelecionarCidadeScreen extends StatefulWidget {
  const SelecionarCidadeScreen({super.key});

  @override
  State<SelecionarCidadeScreen> createState() => _SelecionarCidadeScreenState();
}

class _SelecionarCidadeScreenState extends State<SelecionarCidadeScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  final _buscaController = TextEditingController();

  bool _carregando = false;
  List<Map<String, dynamic>> _todasCidades = [];
  List<Map<String, dynamic>> _cidadesFiltradas = [];

  @override
  void initState() {
    super.initState();
    _carregarCidades();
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

  // Carrega as cidades uma única vez ao abrir a tela
  Future<void> _carregarCidades() async {
    setState(() => _carregando = true);

    final vindasDoFirebase = await _firebaseService.getCidadesAtivas();

    setState(() {
      if (vindasDoFirebase.isEmpty) {
        // Fallback de segurança caso o Firebase falhe ou esteja vazio
        _todasCidades = [
          {'id': 'porto_firme', 'nome': 'Porto Firme', 'uf': 'MG'},
          {'id': 'vicosa', 'nome': 'Viçosa', 'uf': 'MG'},
          {'id': 'guiricema', 'nome': 'Guiricema', 'uf': 'MG'},
          {'id': 'ponte_nova', 'nome': 'Ponte Nova', 'uf': 'MG'},
          {'id': 'erick', 'nome': 'Ervália', 'uf': 'MG'},
        ];
      } else {
        _todasCidades = vindasDoFirebase;
      }
      // Inicialmente, a lista filtrada mostra todas as cidades
      _cidadesFiltradas = _todasCidades;
      _carregando = false;
    });
  }

  // Função que roda a cada letra digitada na barra de pesquisa
  void _filtrarCidades(String termo) {
    setState(() {
      if (termo.isEmpty) {
        _cidadesFiltradas = _todasCidades;
      } else {
        _cidadesFiltradas = _todasCidades.where((cidade) => cidade['nome'].toString().toLowerCase().contains(termo.toLowerCase())).toList();
      }
    });
  }

  // Função para salvar a escolha na memória do aparelho
  Future<void> _salvarCidade(String cidadeId, String nomeCidade, String uf) async {
    setState(() => _carregando = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cidade_id', cidadeId);
    await prefs.setString('cidade_nome', nomeCidade);
    await prefs.setString('cidade_uf', uf);

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _carregando
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFE65100)))
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    const Icon(Icons.location_on, size: 60, color: Color(0xFFE65100)),
                    const SizedBox(height: 12),
                    const Text(
                      'Onde você está agora?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Selecione sua cidade para ver comércios e entregas na sua região.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),

                    // ==========================================
                    // BARRA DE BUSCA INTELIGENTE (COMBO/PESQUISA)
                    // ==========================================
                    TextField(
                      controller: _buscaController,
                      onChanged: _filtrarCidades,
                      decoration: InputDecoration(
                        hintText: 'Digite o nome da cidade...',
                        prefixIcon: const Icon(Icons.search, color: Color(0xFFE65100)),
                        suffixIcon: _buscaController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _buscaController.clear();
                                  _filtrarCidades('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE65100), width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ==========================================
                    // LISTAGEM DINÂMICA FILTRADA
                    // ==========================================
                    Expanded(
                      child: _cidadesFiltradas.isEmpty
                          ? Center(
                              child: SingleChildScrollView(
                                // Evita quebra de layout em telas menores
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.location_off_outlined, size: 56, color: Colors.orange[300]),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'Uai, sua cidade ainda não está aqui!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Estamos expandindo rápido! Que tal dar uma olhada no app usando nossa cidade vitrine?',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                                      ),
                                      const SizedBox(height: 20),

                                      // BOTÃO DE ACESSO DEMONSTRATIVO / VISITANTE
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFFE65100), // Cor laranja do aliuai
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          elevation: 0,
                                        ),
                                        icon: const Icon(Icons.auto_awesome, size: 18),
                                        label: const Text('Conhecer o App (Modo Vitrine)', style: TextStyle(fontWeight: FontWeight.bold)),
                                        onPressed: () {
                                          // Entra no app simulando Porto Firme para ele ver os comércios cheios
                                          _salvarCidade('kAVXQ5EK1cmV2ESNvoK2', 'Porto Firme (Vitrine) 👀', 'MG');
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _cidadesFiltradas.length,
                              itemBuilder: (context, index) {
                                final cidade = _cidadesFiltradas[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 4.0),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: Colors.grey[200]!),
                                  ),
                                  child: ListTile(
                                    leading: const Icon(Icons.location_city, color: Color(0xFFE65100)),
                                    title: Text(cidade['nome'], style: const TextStyle(fontWeight: FontWeight.w500)),
                                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                    onTap: () => _salvarCidade(cidade['id'], cidade['nome'], 'MG'),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
