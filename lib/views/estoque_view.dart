import 'package:flutter/material.dart';
import '../controllers/estoque_controller.dart';

/// Camada View: exibe a lista de insumos e o formulário de cadastro.
/// Não manipula a lista diretamente; delega toda ação ao EstoqueController.
class EstoqueView extends StatefulWidget {
  const EstoqueView({super.key});

  @override
  State<EstoqueView> createState() => _EstoqueViewState();
}

class _EstoqueViewState extends State<EstoqueView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final EstoqueController _controller = EstoqueController();

  @override
  void dispose() {
    _controller.dispose(); // Libera o controller da memória ao fechar a tela
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: AUXILIARES VISUAIS (ÍCONE POR CATEGORIA)
  // ==========================================================
  IconData _obterIconeCategoria(String categoria) {
    if (categoria == 'Vacina') {
      return Icons.vaccines;
    } else if (categoria == 'Suplemento' || categoria == 'Ração') {
      return Icons.grass;
    }
    return Icons.medical_services;
  }

  // ==========================================================
  // BLOCO 3: MODAL DE FORMULÁRIO PARA NOVO INSUMO
  // ==========================================================
  void _abrirFormularioRegistro() {
    final nomeController = TextEditingController();
    final quantidadeController = TextEditingController();
    final unidadeController = TextEditingController();
    final validadeController = TextEditingController();
    String categoriaSelecionada = _controller.categoriasDisponiveis.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Cadastrar Novo Insumo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Produto *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: categoriaSelecionada,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.categoriasDisponiveis
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setModalState(() => categoriaSelecionada = val!),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: quantidadeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantidade Atual *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: unidadeController,
                      decoration: const InputDecoration(
                        labelText: 'Unidade (Ex: Doses, Kg, Frascos) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: validadeController,
                      decoration: const InputDecoration(
                        labelText: 'Validade (Ex: 12/2027) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[800],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        final salvou = _controller.adicionarInsumo(
                          nome: nomeController.text,
                          categoria: categoriaSelecionada,
                          quantidadeTexto: quantidadeController.text,
                          unidade: unidadeController.text,
                          validade: validadeController.text,
                        );

                        if (salvou) {
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Salvar no Estoque'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================================
  // BLOCO 4: CONSTRUÇÃO DA TELA PRINCIPAL
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estoque & Saúde'),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
      ),
      // ListenableBuilder redesenha apenas a lista quando o controller chama notifyListeners()
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final insumos = _controller.insumos;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: insumos.length,
            itemBuilder: (context, index) {
              final item = insumos[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange[800],
                    foregroundColor: Colors.white,
                    child: Icon(_obterIconeCategoria(item.categoria)),
                  ),
                  title: Text(
                    item.nome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Categoria: ${item.categoria}\nValidade: ${item.validade}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    '${item.quantidade} ${item.unidade}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[900],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioRegistro,
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo Insumo'),
      ),
    );
  }
}