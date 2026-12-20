import 'package:flutter/material.dart';
import '../../controllers/producao_leite_controller.dart';
import '../../models/producao_leite_model.dart';

/// Widget reutilizável: exibe um registro de ordenha com ações de editar e excluir.
class ProducaoLeiteCard extends StatelessWidget {
  final ProducaoLeite producao;
  final String dataFormatada;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const ProducaoLeiteCard({
    super.key,
    required this.producao,
    required this.dataFormatada,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final turnoLabel = ProducaoLeiteController.labelTurno(producao.turno);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          child: const Icon(Icons.water_drop),
        ),
        title: Text(
          'Vaca: Brinco ${producao.brincoVaca}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Turno: $turnoLabel • Data: $dataFormatada\nVolume: ${producao.quantidadeLitros.toStringAsFixed(1)} L',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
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
      ),
    );
  }
}
