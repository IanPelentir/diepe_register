import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/inseminacao.dart';

class ReproducaoScreen extends StatefulWidget {
  const ReproducaoScreen({super.key});

  @override
  State<ReproducaoScreen> createState() => _ReproducaoScreenState();
}

class _ReproducaoScreenState extends State<ReproducaoScreen> {
  // Lista simulada de inseminações
  final List<Inseminacao> _inseminacoes = [
    Inseminacao(
      id: '1',
      brincoVaca: 'BR-101',
      dataInseminacao: DateTime.now().subtract(const Duration(days: 45)),
      identificacaoSemen: 'Touro Nelore Elite - 049',
      statusGestacao: 'Prenhe',
    ),
    Inseminacao(
      id: '2',
      brincoVaca: 'BR-105',
      dataInseminacao: DateTime.now().subtract(const Duration(days: 20)),
      identificacaoSemen: 'Touro Girolando - 120',
      statusGestacao: 'Aguardando',
    ),
  ];

  void _abrirFormularioRegistro() {
    final brincoController = TextEditingController();
    final semenController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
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
                  'Registrar Inseminação',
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
                  controller: semenController,
                  decoration: const InputDecoration(
                    labelText: 'Identificação do Sêmen / Touro *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (brincoController.text.isEmpty || semenController.text.isEmpty) {
                      return;
                    }

                    setState(() {
                      _inseminacoes.insert(
                        0,
                        Inseminacao(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          brincoVaca: brincoController.text,
                          dataInseminacao: DateTime.now(),
                          identificacaoSemen: semenController.text,
                          statusGestacao: 'Aguardando',
                        ),
                      );
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Salvar Inseminação'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // Função para mudar o status (Prenhe, Falhou ou Aguardando)
  void _mudarStatus(int index, String novoStatus) {
    setState(() {
      final atual = _inseminacoes[index];
      _inseminacoes[index] = Inseminacao(
        id: atual.id,
        brincoVaca: atual.brincoVaca,
        dataInseminacao: atual.dataInseminacao,
        identificacaoSemen: atual.identificacaoSemen,
        statusGestacao: novoStatus,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Reprodução'),
        backgroundColor: Colors.pink[700],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _inseminacoes.length,
        itemBuilder: (context, index) {
          final ins = _inseminacoes[index];
          String dataFormatada = DateFormat('dd/MM/yyyy').format(ins.dataInseminacao);

          // Cores baseadas no status
          Color corStatus;
          if (ins.statusGestacao == 'Prenhe') {
            corStatus = Colors.green;
          } else if (ins.statusGestacao == 'Falhou') {
            corStatus = Colors.red;
          } else {
            corStatus = Colors.orange;
          }

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Vaca: Brinco ${ins.brincoVaca}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text(
                          ins.statusGestacao,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        backgroundColor: corStatus,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Sêmen/Touro: ${ins.identificacaoSemen}'),
                  Text('Data da IA: $dataFormatada'),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text('Alterar status: ', style: TextStyle(fontSize: 12)),
                      TextButton(
                        onPressed: () => _mudarStatus(index, 'Prenhe'),
                        child: const Text('Prenhe', style: TextStyle(color: Colors.green)),
                      ),
                      TextButton(
                        onPressed: () => _mudarStatus(index, 'Falhou'),
                        child: const Text('Falhou', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioRegistro,
        backgroundColor: Colors.pink[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Inseminação'),
      ),
    );
  }
}