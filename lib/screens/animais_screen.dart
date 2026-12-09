import 'package:flutter/material.dart';
import '../models/animal.dart';
import 'package:diepe_register/services/api_service.dart';

class AnimaisScreen extends StatefulWidget {
  const AnimaisScreen({super.key});

  @override
  State<AnimaisScreen> createState() => _AnimaisScreenState();
}

class _AnimaisScreenState extends State<AnimaisScreen> {
  late Future<List<Animal>> _futureAnimais;

  static const List<String> _categorias = [
    'Vaca em Lactação',
    'Vaca Seca',
    'Bezerro(a)',
    'Boi de Engorda',
    'Touro',
  ];

  static const List<String> _statusOpcoes = [
    'Ativo',
    'COTADO_DESCARTE',
  ];

  @override
  void initState() {
    super.initState();
    _carregarAnimais();
  }

  void _carregarAnimais() {
    setState(() {
      _futureAnimais = ApiService.listarAnimais().then((dados) {
        return dados.map((json) => Animal.fromJson(json)).toList();
      });
    });
  }

  void _abrirFormulario({Animal? animal}) {
    final isEdicao = animal != null;
    final brincoController = TextEditingController(text: animal?.brinco ?? '');
    final nomeController = TextEditingController(text: animal?.nome ?? '');
    final racaController = TextEditingController(text: animal?.raca ?? '');

    String sexoSelecionado =
    (animal?.sexo == 'F' || animal?.sexo == 'M') ? animal!.sexo : 'F';

    String categoriaSelecionada = _categorias.contains(animal?.categoria)
        ? animal!.categoria
        : _categorias.first;

    String statusSelecionado = _statusOpcoes.contains(animal?.status)
        ? animal!.status
        : 'Ativo';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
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
                    Text(
                      isEdicao ? 'Editar Animal' : 'Cadastrar Novo Animal',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => sexoSelecionado = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: categoriaSelecionada,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                      ),
                      items: _categorias
                          .map(
                            (cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        ),
                      )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => categoriaSelecionada = val);
                        }
                      },
                    ),
                    if (isEdicao) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: statusSelecionado,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Ativo',
                            child: Text('Ativo'),
                          ),
                          DropdownMenuItem(
                            value: 'COTADO_DESCARTE',
                            child: Text('Cotado para Descarte'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => statusSelecionado = val);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[800],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        if (brincoController.text.trim().isEmpty ||
                            racaController.text.trim().isEmpty) {
                          return;
                        }

                        final nomeLimpo = nomeController.text.trim().isEmpty
                            ? null
                            : nomeController.text.trim();

                        final bool sucesso = isEdicao
                            ? await ApiService.atualizarAnimal(
                          id: animal.id,
                          brinco: brincoController.text.trim(),
                          nome: nomeLimpo,
                          categoria: categoriaSelecionada,
                          raca: racaController.text.trim(),
                          sexo: sexoSelecionado,
                          dataNascimento: animal.dataNascimento,
                          status: statusSelecionado,
                        )
                            : await ApiService.cadastrarAnimal(
                          brinco: brincoController.text.trim(),
                          nome: nomeLimpo,
                          categoria: categoriaSelecionada,
                          raca: racaController.text.trim(),
                          sexo: sexoSelecionado,
                          dataNascimento: null,
                        );

                        if (!mounted) return;

                        if (sucesso) {
                          Navigator.pop(modalContext);
                          _carregarAnimais();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Animal atualizado com sucesso!'
                                    : 'Animal cadastrado com sucesso!',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Erro ao atualizar animal.'
                                    : 'Erro ao cadastrar animal.',
                              ),
                            ),
                          );
                        }
                      },
                      child: Text(isEdicao ? 'Salvar Alterações' : 'Salvar Animal'),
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

  Future<void> _confirmarExclusao(Animal animal) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir animal'),
        content: Text(
          'Deseja realmente excluir o animal do brinco ${animal.brinco}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final sucesso = await ApiService.excluirAnimal(animal.id);
    if (!mounted) return;

    if (sucesso) {
      _carregarAnimais();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Animal excluído com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao excluir animal.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Rebanho'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Animal>>(
        future: _futureAnimais,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum animal cadastrado.\nClique em "Novo Animal" para começar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final animais = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: animais.length,
            itemBuilder: (context, index) {
              final animal = animais[index];
              final isDescarte = animal.status == 'COTADO_DESCARTE';

              return Card(
                color: isDescarte ? Colors.red[50] : Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                    isDescarte ? Colors.red[700] : Colors.green[700],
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
                        onPressed: () => _abrirFormulario(animal: animal),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Excluir',
                        onPressed: () => _confirmarExclusao(animal),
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
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo Animal'),
      ),
    );
  }
}