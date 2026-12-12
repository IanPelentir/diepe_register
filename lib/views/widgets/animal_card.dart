import 'package:flutter/material.dart';
import '../../models/animal_model.dart';

/// Widget reutilizável: exibe os dados resumidos de um Animal em formato de Card.
class AnimalCard extends StatelessWidget {
  // ==========================================================
  // BLOCO 1: PROPRIEDADES E CALLBACKS DE AÇÃO
  // ==========================================================
  final Animal animal;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  const AnimalCard({
    super.key,
    required this.animal,
    required this.onEditar,
    required this.onExcluir,
  });

  // ==========================================================
  // BLOCO 2: CONSTRUÇÃO VISUAL DO CARD
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    final isDescarte = animal.status == 'COTADO_DESCARTE';

    return Card(
      color: isDescarte ? Colors.red[50] : Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDescarte ? Colors.red[700] : Colors.green[700],
          foregroundColor: Colors.white,
          child: Text(animal.sexo),
        ),
        title: Text(
          'Brinco: ${animal.brinco} ${animal.nome != null ? "(${animal.nome})" : ""}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${animal.categoria} • Raça: ${animal.raca}\nStatus: ${isDescarte ? "Cotado para Descarte" : "Ativo"}',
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