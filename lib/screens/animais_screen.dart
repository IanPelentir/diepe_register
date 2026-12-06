import 'package:flutter/material.dart';
import '../models/animal.dart';

class AnimaisScreen extends StatefulWidget {
  const AnimaisScreen({super.key});

  @override
  State<AnimaisScreen> createState() => _AnimaisScreenState();
}

class _AnimaisScreenState extends State<AnimaisScreen> {
  // Lista inicial simulando os dados que virão do PostgreSQL
  final List<Animal> _animais = [
    Animal(
      id: '1',
      brinco: 'BR-101',
      nome: 'Mimosa',
      sexo: 'F',
      categoria: 'Vaca em Lactação',
      raca: 'Girolando',
    ),
    Animal(
      id: '2',
      brinco: 'BR-204',
      sexo: 'M',
      categoria: 'Boi de Engorda',
      raca: 'Nelore',
    ),
  ];

  void _abrirFormularioCadastro() {
    final brincoController = TextEditingController();
    final nomeController = TextEditingController();
    final racaController = TextEditingController();
    String sexoSelecionado = 'F';
    String categoriaSelecionada = 'Vaca em Lactação';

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
                      'Cadastrar Novo Animal',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: brincoController,
                      decoration: const InputDecoration(
                        labelText: 'Número do Brinco *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome (Opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: racaController,
                      decoration: const InputDecoration(
                        labelText: 'Raça (Ex: Nelore, Holandesa) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: sexoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Sexo',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'F', child: Text('Fêmea')),
                        DropdownMenuItem(value: 'M', child: Text('Macho')),
                      ],
                      onChanged: (val) => setModalState(() => sexoSelecionado = val!),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: categoriaSelecionada,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Vaca em Lactação', child: Text('Vaca em Lactação')),
                        DropdownMenuItem(value: 'Vaca Seca', child: Text('Vaca Seca')),
                        DropdownMenuItem(value: 'Bezerro(a)', child: Text('Bezerro(a)')),
                        DropdownMenuItem(value: 'Boi de Engorda', child: Text('Boi de Engorda')),
                        DropdownMenuItem(value: 'Touro', child: Text('Touro')),
                      ],
                      onChanged: (val) => setModalState(() => categoriaSelecionada = val!),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[800],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        if (brincoController.text.isEmpty || racaController.text.isEmpty) {
                          return;
                        }
                        setState(() {
                          _animais.add(
                            Animal(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              brinco: brincoController.text,
                              nome: nomeController.text.isEmpty ? null : nomeController.text,
                              sexo: sexoSelecionado,
                              categoria: categoriaSelecionada,
                              raca: racaController.text,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Salvar Animal'),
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

  void _alternarDescarte(int index) {
    setState(() {
      final atual = _animais[index];
      final novoStatus = atual.status == 'ATIVO' ? 'COTADO_DESCARTE' : 'ATIVO';
      _animais[index] = Animal(
        id: atual.id,
        brinco: atual.brinco,
        nome: atual.nome,
        sexo: atual.sexo,
        categoria: atual.categoria,
        raca: atual.raca,
        status: novoStatus,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Rebanho'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _animais.length,
        itemBuilder: (context, index) {
          final animal = _animais[index];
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
              trailing: IconButton(
                icon: Icon(
                  isDescarte ? Icons.undo : Icons.warning_amber_rounded,
                  color: isDescarte ? Colors.grey[700] : Colors.red[700],
                ),
                tooltip: isDescarte ? 'Remover de descarte' : 'Cotar para descarte',
                onPressed: () => _alternarDescarte(index),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioCadastro,
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo Animal'),
      ),
    );
  }
}