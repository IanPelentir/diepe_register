import 'package:flutter/material.dart';
import '../../controllers/estoque_controller.dart';
import '../../models/insumo_model.dart';

/// Widget reutilizável: exibe um insumo do estoque com ações de editar e excluir.
class InsumoCard extends StatelessWidget {
  final Insumo insumo;
  final String validadeFormatada;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const InsumoCard({
    super.key,
    required this.insumo,
    required this.validadeFormatada,
    required this.onEditar,
    required this.onExcluir,
  });

  IconData _obterIconeCategoria(String categoria) {
    switch (categoria) {
      case 'VACINA':
        return Icons.vaccines;
      case 'RACAO':
      case 'SUPLEMENTO':
        return Icons.grass;
      default:
        return Icons.medical_services;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriaLabel = EstoqueController.labelCategoria(insumo.categoria);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange[800],
          foregroundColor: Colors.white,
          child: Icon(_obterIconeCategoria(insumo.categoria)),
        ),
        title: Text(
          insumo.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Categoria: $categoriaLabel • Validade: $validadeFormatada\nQuantidade: ${insumo.quantidade} ${insumo.unidade}',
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
