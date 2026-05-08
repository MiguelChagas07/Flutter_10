import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catálogo de Filmes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TelaPrincipal(),
    );
  }
}

// ─── MODELO DE FILME ──────────────────────────────────────────────────────────

class Filme {
  final String nome;
  final String imagemUrl;

  Filme({required this.nome, required this.imagemUrl});
}

// ─── TELA PRINCIPAL ───────────────────────────────────────────────────────────

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _imagemController = TextEditingController();
  final List<Filme> _filmes = [];

  Color _corDeFundo = Colors.white;
  final List<Color> _cores = [
    Colors.white,
    Colors.blue.shade50,
    Colors.purple.shade50,
    Colors.green.shade50,
    Colors.orange.shade50,
    Colors.pink.shade50,
  ];
  int _indiceCor = 0;

  void _adicionarFilme() {
    final nome = _nomeController.text.trim();
    final imagemUrl = _imagemController.text.trim();
    if (nome.isEmpty) return;
    setState(() {
      _filmes.add(Filme(nome: nome, imagemUrl: imagemUrl));
      _nomeController.clear();
      _imagemController.clear();
    });
  }

  void _removerFilme(int index) {
    setState(() {
      _filmes.removeAt(index);
    });
  }

  void _alterarCorDeFundo() {
    setState(() {
      _indiceCor = (_indiceCor + 1) % _cores.length;
      _corDeFundo = _cores[_indiceCor];
    });
  }

  void _irParaDetalhes(Filme filme) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TelaDetalhes(filme: filme),
      ),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _imagemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _corDeFundo,
      appBar: AppBar(
        title: const Text('🎬 Catálogo de Filmes'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Alterar cor de fundo',
            icon: const Icon(Icons.color_lens),
            onPressed: _alterarCorDeFundo,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Formulário de entrada ──
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _nomeController,
                  decoration: InputDecoration(
                    labelText: 'Nome do filme',
                    hintText: 'Ex: Interestelar',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.movie),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _imagemController,
                  decoration: InputDecoration(
                    labelText: 'URL da imagem (opcional)',
                    hintText: 'https://...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.image),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _adicionarFilme,
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar Filme'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _alterarCorDeFundo,
                    icon: const Icon(Icons.color_lens),
                    label: const Text('Alterar cor de fundo'),
                  ),
                ),
              ],
            ),
          ),

          // ── Lista de filmes ──
          Expanded(
            child: _filmes.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.movie_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'Nenhum filme cadastrado ainda.',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filmes.length,
                    itemBuilder: (context, index) {
                      final filme = _filmes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: filme.imagemUrl.isNotEmpty
                                ? Image.network(
                                    filme.imagemUrl,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _placeholderImagem(),
                                  )
                                : _placeholderImagem(),
                          ),
                          title: Text(
                            filme.nome,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: const Text('Toque para ver detalhes'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Remover filme',
                            onPressed: () => _removerFilme(index),
                          ),
                          onTap: () => _irParaDetalhes(filme),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _placeholderImagem() {
    return Container(
      width: 50,
      height: 50,
      color: Colors.deepPurple.shade100,
      child: const Icon(Icons.movie, color: Colors.deepPurple),
    );
  }
}

// ─── TELA DE DETALHES ─────────────────────────────────────────────────────────

class TelaDetalhes extends StatelessWidget {
  final Filme filme;

  const TelaDetalhes({super.key, required this.filme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Filme'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Imagem grande ──
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: filme.imagemUrl.isNotEmpty
                    ? Image.network(
                        filme.imagemUrl,
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholderGrande(),
                      )
                    : _placeholderGrande(),
              ),
              const SizedBox(height: 24),

              // ── Nome do filme ──
              Text(
                filme.nome,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Cadastrado no seu catálogo',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 40),

              // ── Botão voltar ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Voltar ao catálogo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderGrande() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.movie, size: 80, color: Colors.deepPurple),
    );
  }
}