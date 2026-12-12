import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/producao_leite_model.dart';

/// Camada Controller: gerencia o estado, cálculos e regras da Produção de Leite.
class ProducaoLeiteController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES E ESTADO (DADOS EM MEMÓRIA)
  // ==========================================================
  final List<String> turnosDisponiveis = const ['Manhã', 'Tarde'];

  // Lista simulada (futuramente será carregada via ApiService)
  final List<ProducaoLeite> _producoes = [
    ProducaoLeite(
      id: '1',
      brincoVaca: 'BR-101',
      dataOrdenha: DateTime.now().subtract(const Duration(days: 1)),
      turno: 'Manhã',
      quantidadeLitros: 18.5,
    ),
    ProducaoLeite(
      id: '2',
      brincoVaca: 'BR-101',
      dataOrdenha: DateTime.now().subtract(const Duration(days: 1)),
      turno: 'Tarde',
      quantidadeLitros: 14.0,
    ),
  ];

  /// Exposição segura da lista para a View.
  List<ProducaoLeite> get producoes => List.unmodifiable(_producoes);

  // ==========================================================
  // BLOCO 2: CÁLCULOS E FORMATAÇÃO
  // ==========================================================

  /// Soma todos os litros registrados na lista atual.
  double get totalLitros =>
      _producoes.fold(0.0, (soma, item) => soma + item.quantidadeLitros);

  /// Formata a data da ordenha para o padrão brasileiro (DD/MM/AAAA).
  String formatarData(DateTime data) {
    return DateFormat('dd/MM/yyyy').format(data);
  }

  // ==========================================================
  // BLOCO 3: REGRAS DE NEGÓCIO (CADASTRO E VALIDAÇÃO)
  // ==========================================================

  /// Valida os campos e insere um novo registro de ordenha no topo da lista.
  /// Retorna `true` se salvou com sucesso ou `false` se faltou campo obrigatório.
  bool adicionarProducao({
    required String brincoVaca,
    required String litrosTexto,
    required String turno,
  }) {
    if (brincoVaca.trim().isEmpty || litrosTexto.trim().isEmpty) {
      return false;
    }

    // Aceita vírgula ou ponto na digitação dos litros
    final litros =
        double.tryParse(litrosTexto.trim().replaceAll(',', '.')) ?? 0.0;

    final novoRegistro = ProducaoLeite(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      brincoVaca: brincoVaca.trim(),
      dataOrdenha: DateTime.now(),
      turno: turno,
      quantidadeLitros: litros,
    );

    _producoes.insert(0, novoRegistro);
    notifyListeners(); // Avisa a View para atualizar o total e a lista
    return true;
  }
}