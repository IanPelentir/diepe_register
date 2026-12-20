import 'package:flutter/material.dart';
import '../controllers/reproducao_controller.dart';
import '../models/inseminacao_model.dart';
import 'widgets/inseminacao_card.dart';

/// Camada View: exibe os registros de reprodução e o formulário de cadastro/edição.
class ReproducaoView extends StatefulWidget {
  const ReproducaoView({super.key});

  @override
  State<ReproducaoView> createState() => _ReproducaoViewState();
}

class _ReproducaoViewState extends State<ReproducaoView> {
  // ==========================================================
  // BLOCO 1: CICLO DE VIDA E INSTÂNCIA DO CONTROLLER
  // ==========================================================
  final ReproducaoController _controller = ReproducaoController();

  @override
  void initState() {
    super.initState();
    _controller.carregarInseminacoes();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: MODAL DE FORMULÁRIO (CADASTRAR OU EDITAR INSEMINAÇÃO)
  // ==========================================================
  void _abrirFormulario({Inseminacao? inseminacao}) {
    final isEdicao = inseminacao != null;
    final brincoController =
        TextEditingController(text: inseminacao?.brincoVaca ?? '');
    final semenController =
        TextEditingController(text: inseminacao?.identificacaoSemen ?? '');
    DateTime dataSelecionada = inseminacao?.dataInseminacao ?? DateTime.now();
    final dataController = TextEditingController(
      text: _controller.formatarDataIso(dataSelecionada),
    );

    String statusSelecionado =
        _controller.statusOpcoes.contains(inseminacao?.statusGestacao)
            ? inseminacao!.statusGestacao
            : 'AGUARDANDO';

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
                      isEdicao
                          ? 'Editar Inseminação'
                          : 'Registrar Inseminação',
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
                      controller: semenController,
                      decoration: const InputDecoration(
                        labelText: 'Identificação do Sêmen / Touro *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dataController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Data da Inseminação (YYYY-MM-DD) *',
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
                    if (isEdicao) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: statusSelecionado,
                        decoration: const InputDecoration(
                          labelText: 'Status de Gestação',
                          border: OutlineInputBorder(),
                        ),
                        items: _controller.statusOpcoes
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(
                                  ReproducaoController.labelStatus(status),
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
                        backgroundColor: Colors.pink[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final sucesso = await _controller.salvarInseminacao(
                          inseminacaoExistente: inseminacao,
                          brincoVaca: brincoController.text,
                          identificacaoSemen: semenController.text,
                          dataInseminacao: dataSelecionada,
                          statusGestacao: statusSelecionado,
                        );

                        if (sucesso) {
                          if (!modalContext.mounted) return;
                          Navigator.pop(modalContext);
                          if (!mounted) return;
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEdicao
                                    ? 'Inseminação atualizada com sucesso!'
                                    : 'Inseminação registrada com sucesso!',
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
                        isEdicao ? 'Salvar Alterações' : 'Salvar Inseminação',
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
  // BLOCO 3: AÇÕES RÁPIDAS E EXCLUSÃO
  // ==========================================================
  Future<void> _alterarStatus(Inseminacao inseminacao, String novoStatus) async {
    final sucesso = await _controller.alterarStatus(inseminacao, novoStatus);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Status atualizado para ${ReproducaoController.labelStatus(novoStatus)}.'
              : (_controller.erroOperacao ?? 'Erro ao atualizar status.'),
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao(Inseminacao inseminacao) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir inseminação'),
        content: Text(
          'Deseja excluir o registro da vaca ${inseminacao.brincoVaca}?',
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

    final sucesso = await _controller.excluirInseminacao(inseminacao.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sucesso
              ? 'Inseminação excluída com sucesso!'
              : (_controller.erroOperacao ?? 'Erro ao excluir inseminação.'),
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
        title: const Text('Controle de Reprodução'),
        backgroundColor: Colors.pink[700],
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
                      onPressed: _controller.carregarInseminacoes,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final inseminacoes = _controller.inseminacoes;

          if (inseminacoes.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma inseminação registrada.\nClique em "Nova Inseminação" para começar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: inseminacoes.length,
            itemBuilder: (context, index) {
              final ins = inseminacoes[index];
              return InseminacaoCard(
                inseminacao: ins,
                dataFormatada: _controller.formatarData(ins.dataInseminacao),
                onEditar: () => _abrirFormulario(inseminacao: ins),
                onExcluir: () => _confirmarExclusao(ins),
                onAlterarStatus: (status) => _alterarStatus(ins, status),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: Colors.pink[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Inseminação'),
      ),
    );
  }
}