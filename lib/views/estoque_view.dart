import 'package:flutter/material.dart';
import '../controllers/estoque_controller.dart';
import '../models/insumo_model.dart';
import 'widgets/insumo_card.dart';

/// Camada View: exibe a lista de insumos e o formulário de cadastro/edição.
/// Não manipula a lista diretamente; delega toda ação ao EstoqueController.
class EstoqueView extends StatefulWidget {
  const EstoqueView({super.key});

  @override
  State<EstoqueView> createState() => _EstoqueViewState();
}

class _EstoqueViewState extends State<EstoqueView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final EstoqueController _controller = EstoqueController();

  @override
  void initState() {
    super.initState();
    _controller.carregarInsumos();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: MODAL DE FORMULÁRIO (CADASTRAR OU EDITAR INSUMO)
  // ==========================================================
  void _abrirFormulario({Insumo? insumo}) {
    final isEdicao = insumo != null;
    final nomeController = TextEditingController(text: insumo?.nome ?? '');
    final quantidadeController = TextEditingController(
      text: insumo != null ? insumo.quantidade.toString() : '',
    );
    final unidadeController =
        TextEditingController(text: insumo?.unidade ?? '');
    DateTime validadeSelecionada =
        insumo?.validade ?? DateTime.now().add(const Duration(days: 365));
    final validadeController = TextEditingController(
      text: _controller.formatarDataIso(validadeSelecionada),
    );

    String? categoriaSelecionada = insumo == null
        ? _controller.categoriasDisponiveis.first
        : (_controller.categoriasDisponiveis.contains(insumo.categoria)
            ? insumo.categoria
            : null);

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
                      isEdicao ? 'Editar Insumo' : 'Cadastrar Novo Insumo',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Produto *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: categoriaSelecionada,
                      hint: const Text('Selecione a categoria *'),
                      decoration: const InputDecoration(
                        labelText: 'Categoria *',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.categoriasDisponiveis
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(
                                EstoqueController.labelCategoria(cat),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => categoriaSelecionada = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: quantidadeController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Quantidade Atual *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: unidadeController,
                      decoration: const InputDecoration(
                        labelText: 'Unidade (Ex: Doses, Kg, Frascos) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: validadeController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Validade (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final escolhida = await showDatePicker(
                          context: modalContext,
                          initialDate: validadeSelecionada,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (escolhida != null && modalContext.mounted) {
                          setModalState(() {
                            validadeSelecionada = escolhida;
                            validadeController.text =
                                _controller.formatarDataIso(escolhida);
                          });
                        }
                      },
                    ),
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
                        backgroundColor: Colors.orange[800],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final sucesso = await _controller.salvarInsumo(
                          insumoExistente: insumo,
                          nome: nomeController.text,
                          categoria: categoriaSelecionada,
                          quantidadeTexto: quantidadeController.text,
                          unidade: unidadeController.text,
                          validade: validadeSelecionada,
                        );

                        if (sucesso) {
                          if (!modalContext.mounted) return;
                          Navigator.pop(modalContext);
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Insumo atualizado com sucesso!'
                                    : 'Insumo cadastrado com sucesso!',
                              ),
                            ),
                          );
                        } else {
                          final mensagemErro = _controller.erroOperacao ??
                              'Verifique os campos obrigatórios ou tente novamente.';
                          if (modalContext.mounted) {
                            setModalState(() => erroModal = mensagemErro);
                          }
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text(mensagemErro)),
                          );
                        }
                      },
                      child: Text(
                        isEdicao ? 'Salvar Alterações' : 'Salvar no Estoque',
                      ),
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
  Future<void> _confirmarExclusao(Insumo insumo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir insumo'),
        content: Text('Deseja realmente excluir "${insumo.nome}"?'),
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

    final sucesso = await _controller.excluirInsumo(insumo.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Insumo excluído com sucesso!'
              : (_controller.erroOperacao ?? 'Erro ao excluir insumo.'),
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
        title: const Text('Estoque & Saúde'),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.carregando) {
            return const Center(child: CircularProgressIndicator());
          }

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
                      onPressed: _controller.carregarInsumos,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final insumos = _controller.insumos;

          if (insumos.isEmpty) {
            return const Center(
              child: Text(
                'Nenhum insumo cadastrado.\nClique em "Novo Insumo" para começar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: insumos.length,
            itemBuilder: (context, index) {
              final item = insumos[index];
              return InsumoCard(
                insumo: item,
                validadeFormatada: _controller.formatarData(item.validade),
                onEditar: () => _abrirFormulario(insumo: item),
                onExcluir: () => _confirmarExclusao(item),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Novo Insumo'),
      ),
    );
  }
}