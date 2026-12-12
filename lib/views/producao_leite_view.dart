import 'package:flutter/material.dart';
import '../controllers/producao_leite_controller.dart';

/// Camada View: exibe o resumo, a lista de ordenhas e o formulário de registro.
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==========================================================
  // BLOCO 2: MODAL DE FORMULÁRIO PARA NOVA ORDENHA
  // ==========================================================
  void _abrirFormularioRegistro() {
    final brincoController = TextEditingController();
    final litrosController = TextEditingController();
    String turnoSelecionado = _controller.turnosDisponiveis.first;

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
                      'Registrar Ordenha',
                      style: TextStyle(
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
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantidade em Litros *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: turnoSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Turno da Ordenha',
                        border: OutlineInputBorder(),
                      ),
                      items: _controller.turnosDisponiveis
                          .map(
                            (turno) => DropdownMenuItem(
                              value: turno,
                              child: Text(turno),
                            ),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setModalState(() => turnoSelecionado = val!),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        final salvou = _controller.adicionarProducao(
                          brincoVaca: brincoController.text,
                          litrosTexto: litrosController.text,
                          turno: turnoSelecionado,
                        );

                        if (salvou) {
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Salvar Registro'),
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
  // BLOCO 3: CONSTRUÇÃO DA TELA PRINCIPAL
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produção de Leite'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      // Escuta o controller para atualizar tanto o resumo quanto a lista
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final producoes = _controller.producoes;

          return Column(
            children: [
              // Faixa superior com o total acumulado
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
              // Lista de registros de ordenha
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: producoes.length,
                  itemBuilder: (context, index) {
                    final prod = producoes[index];
                    final dataFormatada =
                        _controller.formatarData(prod.dataOrdenha);

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          child: const Icon(Icons.water_drop),
                        ),
                        title: Text(
                          'Vaca: Brinco ${prod.brincoVaca}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Turno: ${prod.turno} • Data: $dataFormatada',
                        ),
                        trailing: Text(
                          '${prod.quantidadeLitros} L',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioRegistro,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nova Ordenha'),
      ),
    );
  }
}