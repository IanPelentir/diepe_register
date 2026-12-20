import 'package:flutter/material.dart';
import '../../controllers/reproducao_controller.dart';
import '../../models/inseminacao_model.dart';

/// Widget reutilizável: exibe um registro de inseminação com alteração rápida de status,
/// edição e exclusão.
class InseminacaoCard extends StatelessWidget {
  final Inseminacao inseminacao;
  final String dataFormatada;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;
  final ValueChanged<String> onAlterarStatus;

  const InseminacaoCard({
    super.key,
    required this.inseminacao,
    required this.dataFormatada,
    required this.onEditar,
    required this.onExcluir,
    required this.onAlterarStatus,
  });

  Color _obterCorStatus(String status) {
    switch (status) {
      case 'PRENHE':
        return Colors.green;
      case 'FALHOU':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusLabel =
        ReproducaoController.labelStatus(inseminacao.statusGestacao);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Vaca: Brinco ${inseminacao.brincoVaca}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    statusLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _obterCorStatus(inseminacao.statusGestacao),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Sêmen/Touro: ${inseminacao.identificacaoSemen}'),
            Text('Data da IA: $dataFormatada'),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueGrey),
                      tooltip: 'Editar',
                      onPressed: onEditar,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Excluir',
                      onPressed: onExcluir,
                    ),
                  ],
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => onAlterarStatus('PRENHE'),
                      child: const Text(
                        'Prenhe',
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                    TextButton(
                      onPressed: () => onAlterarStatus('FALHOU'),
                      child: const Text(
                        'Falhou',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
