import 'package:flutter/material.dart';
import '../models/insumo.dart';

class EstoqueScreen extends StatefulWidget {
  const EstoqueScreen({super.key});

  @override
  State<EstoqueScreen> createState() => _EstoqueScreenState();
}

class _EstoqueScreenState extends State<EstoqueScreen> {
  // Lista simulada de insumos e medicamentos com a validade incluída
  final List<Insumo> _insumos = [
    Insumo(
      id: '1',
      nome: 'Vacina Aftosa',
      categoria: 'Vacina',
      quantidade: 50.0,
      unidade: 'Doses',
      validade: '12/2027',
    ),
    Insumo(
      id: '2',
      nome: 'Sal Mineral Proteinado',
      categoria: 'Suplemento',
      quantidade: 15.0,
      unidade: 'Sacos (25kg)',
      validade: '06/2028',
    ),
    Insumo(
      id: '3',
      nome: 'Antibiótico Longa Ação',
      categoria: 'Medicamento',
      quantidade: 4.0,
      unidade: 'Frascos',
      validade: '10/2026',
    ),
  ];

  void _abrirFormularioRegistro() {
    final nomeController = TextEditingController();
    final quantidadeController = TextEditingController();
    final unidadeController = TextEditingController();
    final validadeController = TextEditingController(); // Controlador para a validade
    String categoriaSelecionada = 'Medicamento';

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
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      items: const [
                        DropdownMenuItem(value: 'Medicamento', child: Text('Medicamento')),
                        DropdownMenuItem(value: 'Vacina', child: Text('Vacina')),
                        DropdownMenuItem(value: 'Ração', child: Text('Ração')),
                        DropdownMenuItem(value: 'Suplemento', child: Text('Suplemento')),
                      ],
                      onChanged: (val) => setModalState(() => categoriaSelecionada = val!),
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
                        if (nomeController.text.isEmpty ||
                            quantidadeController.text.isEmpty ||
                            unidadeController.text.isEmpty ||
                            validadeController.text.isEmpty) {
                          return;
                        }

                        final qtd = double.tryParse(quantidadeController.text) ?? 0.0;

                        setState(() {
                          _insumos.insert(
                            0,
                            Insumo(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              nome: nomeController.text,
                              categoria: categoriaSelecionada,
                              quantidade: qtd,
                              unidade: unidadeController.text,
                              validade: validadeController.text, // Passando o valor preenchido
                            ),
                          );
                        });
                        Navigator.pop(context);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estoque & Saúde'),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _insumos.length,
        itemBuilder: (context, index) {
          final item = _insumos[index];

          // Define uma cor de ícone baseada na categoria
          IconData iconeCategoria;
          if (item.categoria == 'Vacina') {
            iconeCategoria = Icons.vaccines;
          } else if (item.categoria == 'Suplemento' || item.categoria == 'Ração') {
            iconeCategoria = Icons.grass;
          } else {
            iconeCategoria = Icons.medical_services;
          }

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange[800],
                foregroundColor: Colors.white,
                child: Icon(iconeCategoria),
              ),
              title: Text(
                item.nome,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              // Exibindo a categoria e agora também a validade no subtítulo
              subtitle: Text('Categoria: ${item.categoria}\nValidade: ${item.validade}'),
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