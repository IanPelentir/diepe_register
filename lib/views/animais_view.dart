import 'package:flutter/material.dart';
import '../controllers/animais_controller.dart';
import '../models/animal_model.dart';
import 'widgets/animal_card.dart';

/// Camada View: exibe o controle de rebanho, formulário de cadastro/edição
/// e diálogo de confirmação de exclusão.
class AnimaisView extends StatefulWidget {
  const AnimaisView({super.key});

  @override
  State<AnimaisView> createState() => _AnimaisViewState();
}

class _AnimaisViewState extends State<AnimaisView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final AnimaisController _controller = AnimaisController();

  @override
  void initState() {
    super.initState();
    _controller.carregarAnimais();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: MODAL DE FORMULÁRIO (CADASTRAR OU EDITAR ANIMAL)
  // ==========================================================
  void _abrirFormulario({Animal? animal}) {
    final isEdicao = animal != null;
    final brincoController = TextEditingController(text: animal?.brinco ?? '');
    final nomeController = TextEditingController(text: animal?.nome ?? '');
    final racaController = TextEditingController(text: animal?.raca ?? '');

    String? sexoSelecionado = animal == null
        ? 'F'
        : ((animal.sexo == 'F' || animal.sexo == 'M') ? animal.sexo : null);

    String categoriaSelecionada =
        _controller.categorias.contains(animal?.categoria)
            ? animal!.categoria
            : _controller.categorias.first;

    String statusSelecionado =
        _controller.statusOpcoes.contains(animal?.status)
            ? animal!.status
            : 'ATIVO';

    String? erroModal;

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
                      initialValue: sexoSelecionado,
                      hint: const Text('Selecione o sexo *'),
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
                      initialValue: categoriaSelecionada,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.categorias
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
                        initialValue: statusSelecionado,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: _controller.statusOpcoes
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(
                                  AnimaisController.labelStatus(status),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => statusSelecionado = val);
                          }
                        },
                      ),
                    ],
                    if (erroModal != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        erroModal!,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.w500,
                        ),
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
                        final sucesso = await _controller.salvarAnimal(
                          animalExistente: animal,
                          brinco: brincoController.text,
                          nome: nomeController.text,
                          raca: racaController.text,
                          sexo: sexoSelecionado,
                          categoria: categoriaSelecionada,
                          status: statusSelecionado,
                        );

                        if (sucesso) {
                          if (!modalContext.mounted) return;
                          Navigator.pop(modalContext);
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Animal atualizado com sucesso!'
                                    : 'Animal cadastrado com sucesso!',
                              ),
                            ),
                          );
                        } else {
                          final mensagemErro = _controller.erroOperacao ??
                              (isEdicao
                                  ? 'Verifique os campos ou tente atualizar novamente.'
                                  : 'Verifique os campos obrigatórios ou tente novamente.');
                          if (modalContext.mounted) {
                            setModalState(() => erroModal = mensagemErro);
                          }
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(mensagemErro)),
                          );
                        }
                      },
                      child:
                          Text(isEdicao ? 'Salvar Alterações' : 'Salvar Animal'),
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

  // ==========================================================
  // BLOCO 3: DIÁLOGO DE CONFIRMAÇÃO DE EXCLUSÃO
  // ==========================================================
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

    final sucesso = await _controller.excluirAnimal(animal.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Animal excluído com sucesso!'
              : (_controller.erroOperacao ?? 'Erro ao excluir animal.'),
        ),
      ),
    );
  }

  // ==========================================================
  // BLOCO 4: CONSTRUÇÃO DA TELA PRINCIPAL
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Rebanho'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          // Estado 1: Carregando dados da API
          if (_controller.carregando) {
            return const Center(child: CircularProgressIndicator());
          }

          // Estado 2: Erro de conexão ou servidor
          if (_controller.erro != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _controller.erro!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _controller.carregarAnimais,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Estado 3: Lista vazia
          if (_controller.animais.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum animal cadastrado.\nClique em "Novo Animal" para começar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // Estado 4: Lista preenchida
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _controller.animais.length,
            itemBuilder: (context, index) {
              final animal = _controller.animais[index];

              return AnimalCard(
                animal: animal,
                onEditar: () => _abrirFormulario(animal: animal),
                onExcluir: () => _confirmarExclusao(animal),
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