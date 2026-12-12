import 'package:flutter/material.dart';
import '../controllers/reproducao_controller.dart';

/// Camada View: exibe os registros de reprodução e o formulário de nova inseminação.
class ReproducaoView extends StatefulWidget {
  const ReproducaoView({super.key});

  @override
  State<ReproducaoView> createState() => _ReproducaoViewState();
}

class _ReproducaoViewState extends State<ReproducaoView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final ReproducaoController _controller = ReproducaoController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: AUXILIARES VISUAIS (COR DO STATUS)
  // ==========================================================
  Color _obterCorStatus(String status) {
    if (status == 'Prenhe') {
      return Colors.green;
    } else if (status == 'Falhou') {
      return Colors.red;
    }
    return Colors.orange;
  }

  // ==========================================================
  // BLOCO 3: MODAL DE FORMULÁRIO PARA NOVA INSEMINAÇÃO
  // ==========================================================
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
                    final salvou = _controller.adicionarInseminacao(
                      brincoVaca: brincoController.text,
                      identificacaoSemen: semenController.text,
                    );

                    if (salvou) {
                      Navigator.pop(context);
                    }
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

  // ==========================================================
  // BLOCO 4: CONSTRUÇÃO DA TELA PRINCIPAL
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Reprodução'),
        backgroundColor: Colors.pink[700],
        foregroundColor: Colors.white,
      ),
      // Escuta o controller para atualizar a lista e os status automaticamente
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final inseminacoes = _controller.inseminacoes;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: inseminacoes.length,
            itemBuilder: (context, index) {
              final ins = inseminacoes[index];
              final dataFormatada =
                  _controller.formatarData(ins.dataInseminacao);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho do card: brinco e status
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
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor:
                                _obterCorStatus(ins.statusGestacao),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Detalhes da inseminação
                      Text('Sêmen/Touro: ${ins.identificacaoSemen}'),
                      Text('Data da IA: $dataFormatada'),
                      const Divider(height: 16),
                      // Ações rápidas para alterar o status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Text(
                            'Alterar status: ',
                            style: TextStyle(fontSize: 12),
                          ),
                          TextButton(
                            onPressed: () =>
                                _controller.alterarStatus(index, 'Prenhe'),
                            child: const Text(
                              'Prenhe',
                              style: TextStyle(color: Colors.green),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                _controller.alterarStatus(index, 'Falhou'),
                            child: const Text(
                              'Falhou',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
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