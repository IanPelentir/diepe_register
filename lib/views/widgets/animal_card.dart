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

  ({Color cardColor, Color? avatarColor, String statusLabel}) _visualPorStatus(
    String status,
  ) {
    switch (status) {
      case 'ATIVO':
        return (
          cardColor: Colors.white,
          avatarColor: Colors.green[700],
          statusLabel: 'Ativo',
        );
      case 'COTADO_DESCARTE':
        return (
          cardColor: Colors.orange[50] ?? Colors.white,
          avatarColor: Colors.orange[800],
          statusLabel: 'Cotado para Descarte',
        );
      case 'DESCARTADO':
        return (
          cardColor: Colors.red[50] ?? Colors.white,
          avatarColor: Colors.red[700],
          statusLabel: 'Descartado',
        );
      default:
        return (
          cardColor: Colors.grey[100] ?? Colors.white,
          avatarColor: Colors.grey[700],
          statusLabel: status,
        );
    }
  }

  // ==========================================================
  // BLOCO 2: CONSTRUÇÃO VISUAL DO CARD
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    final visual = _visualPorStatus(animal.status);
    final hasNome = animal.nome != null && animal.nome!.trim().isNotEmpty;

    return Card(
      color: visual.cardColor,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: visual.avatarColor,
          foregroundColor: Colors.white,
          child: Text(animal.sexo),
        ),
        title: Text(
          'Brinco: ${animal.brinco}${hasNome ? " (${animal.nome!.trim()})" : ""}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${animal.categoria} • Raça: ${animal.raca}\nStatus: ${visual.statusLabel}',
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