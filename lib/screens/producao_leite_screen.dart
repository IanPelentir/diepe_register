import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; //
import '../models/producao_leite.dart';

class ProducaoLeiteScreen extends StatefulWidget {
  const ProducaoLeiteScreen({super.key});

  @override
  State<ProducaoLeiteScreen> createState() => _ProducaoLeiteScreenState();
}

class _ProducaoLeiteScreenState extends State<ProducaoLeiteScreen> {
  // Lista simulada de produções
  final List<ProducaoLeite> _producoes = [
    ProducaoLeite(
      id: '1',
      brincoVaca: 'BR-101',
      dataOrdenha: DateTime.now().subtract(const Duration(days: 1)),
      turno: 'Manhã',
      quantidadeLitros: 18.5,
    ),
    ProducaoLeite(
      id: '2',
      brincoVaca: 'BR-101',
      dataOrdenha: DateTime.now().subtract(const Duration(days: 1)),
      turno: 'Tarde',
      quantidadeLitros: 14.0,
    ),
  ];

  void _abrirFormularioRegistro() {
    final brincoController = TextEditingController();
    final litrosController = TextEditingController();
    String turnoSelecionado = 'Manhã';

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
                      'Registrar Ordenha',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: brincoController,
                      decoration: const InputDecoration(
                        labelText: 'Número do Brinco da Vaca *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: litrosController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantidade em Litros *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: turnoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Turno da Ordenha',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Manhã', child: Text('Manhã')),
                        DropdownMenuItem(value: 'Tarde', child: Text('Tarde')),
                      ],
                      onChanged: (val) => setModalState(() => turnoSelecionado = val!),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        if (brincoController.text.isEmpty || litrosController.text.isEmpty) {
                          return;
                        }
                        final litros = double.tryParse(litrosController.text) ?? 0.0;

                        setState(() {
                          _producoes.insert(
                            0,
                            ProducaoLeite(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              brincoVaca: brincoController.text,
                              dataOrdenha: DateTime.now(),
                              turno: turnoSelecionado,
                              quantidadeLitros: litros,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Salvar Registro'),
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
    // Calcula o total de litros acumulados na lista
    double totalLitros = _producoes.fold(0, (sum, item) => sum + item.quantidadeLitros);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produção de Leite'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            width: double.infinity,
            child: Text(
              'Total Registrado: ${totalLitros.toStringAsFixed(1)} Litros',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _producoes.length,
              itemBuilder: (context, index) {
                final prod = _producoes[index];

                // Formatando a data para o padrão brasileiro (DD/MM/AAAA)
                String dataFormatada = DateFormat('dd/MM/yyyy').format(prod.dataOrdenha);

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.water_drop),
                    ),
                    title: Text(
                      'Vaca: Brinco ${prod.brincoVaca}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Turno: ${prod.turno} • Data: $dataFormatada',
                    ),
                    trailing: Text(
                      '${prod.quantidadeLitros} L',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioRegistro,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Ordenha'),
      ),
    );
  }
}