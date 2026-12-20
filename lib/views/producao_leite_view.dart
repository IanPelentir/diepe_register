import 'package:flutter/material.dart';
import '../controllers/producao_leite_controller.dart';
import '../models/producao_leite_model.dart';
import 'widgets/producao_leite_card.dart';

/// Camada View: exibe o resumo, a lista de ordenhas e o formulário de registro/edição.
class ProducaoLeiteView extends StatefulWidget {
  const ProducaoLeiteView({super.key});

  @override
  State<ProducaoLeiteView> createState() => _ProducaoLeiteViewState();
}

class _ProducaoLeiteViewState extends State<ProducaoLeiteView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final ProducaoLeiteController _controller = ProducaoLeiteController();

  @override
  void initState() {
    super.initState();
    _controller.carregarProducoes();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: MODAL DE FORMULÁRIO (CADASTRAR OU EDITAR ORDENHA)
  // ==========================================================
  void _abrirFormulario({ProducaoLeite? producao}) {
    final isEdicao = producao != null;
    final brincoController =
        TextEditingController(text: producao?.brincoVaca ?? '');
    final litrosController = TextEditingController(
      text: producao != null ? producao.quantidadeLitros.toString() : '',
    );
    DateTime dataSelecionada = producao?.dataOrdenha ?? DateTime.now();
    final dataController = TextEditingController(
      text: _controller.formatarDataIso(dataSelecionada),
    );

    String? turnoSelecionado = producao == null
        ? _controller.turnosDisponiveis.first
        : (_controller.turnosDisponiveis.contains(producao.turno)
            ? producao.turno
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
                      isEdicao ? 'Editar Ordenha' : 'Registrar Ordenha',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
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
                      controller: litrosController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Quantidade em Litros *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: turnoSelecionado,
                      hint: const Text('Selecione o turno *'),
                      decoration: const InputDecoration(
                        labelText: 'Turno da Ordenha *',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.turnosDisponiveis
                          .map(
                            (turno) => DropdownMenuItem(
                              value: turno,
                              child: Text(
                                ProducaoLeiteController.labelTurno(turno),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => turnoSelecionado = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dataController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Data da Ordenha (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final escolhida = await showDatePicker(
                          context: modalContext,
                          initialDate: dataSelecionada,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (escolhida != null && modalContext.mounted) {
                          setModalState(() {
                            dataSelecionada = DateTime(
                              escolhida.year,
                              escolhida.month,
                              escolhida.day,
                              dataSelecionada.hour,
                              dataSelecionada.minute,
                            );
                            dataController.text =
                                _controller.formatarDataIso(dataSelecionada);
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
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final sucesso = await _controller.salvarProducao(
                          producaoExistente: producao,
                          brincoVaca: brincoController.text,
                          litrosTexto: litrosController.text,
                          turno: turnoSelecionado,
                          dataOrdenha: dataSelecionada,
                        );

                        if (sucesso) {
                          if (!modalContext.mounted) return;
                          Navigator.pop(modalContext);
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Ordenha atualizada com sucesso!'
                                    : 'Ordenha registrada com sucesso!',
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
                        isEdicao ? 'Salvar Alterações' : 'Salvar Registro',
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
  Future<void> _confirmarExclusao(ProducaoLeite producao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir ordenha'),
        content: Text(
          'Deseja excluir o registro da vaca ${producao.brincoVaca} (${producao.quantidadeLitros.toStringAsFixed(1)} L)?',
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

    final sucesso = await _controller.excluirProducao(producao.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Ordenha excluída com sucesso!'
              : (_controller.erroOperacao ?? 'Erro ao excluir ordenha.'),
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
        title: const Text('Produção de Leite'),
        backgroundColor: Colors.blue[700],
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
                      onPressed: _controller.carregarProducoes,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final producoes = _controller.producoes;

          if (producoes.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma ordenha registrada.\nClique em "Nova Ordenha" para começar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue[50],
                width: double.infinity,
                child: Text(
                  'Total Registrado: ${_controller.totalLitros.toStringAsFixed(1)} Litros',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: producoes.length,
                  itemBuilder: (context, index) {
                    final prod = producoes[index];
                    return ProducaoLeiteCard(
                      producao: prod,
                      dataFormatada: _controller.formatarData(prod.dataOrdenha),
                      onEditar: () => _abrirFormulario(producao: prod),
                      onExcluir: () => _confirmarExclusao(prod),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Ordenha'),
      ),
    );
  }
}