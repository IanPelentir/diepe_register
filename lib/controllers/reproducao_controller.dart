import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/inseminacao_model.dart';

/// Camada Controller: gerencia o estado e as regras de negócio de Reprodução.
class ReproducaoController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: ESTADO (DADOS EM MEMÓRIA)
  // ==========================================================

  // Lista simulada (futuramente será carregada via ApiService)
  final List<Inseminacao> _inseminacoes = [
    Inseminacao(
      id: '1',
      brincoVaca: 'BR-101',
      dataInseminacao: DateTime.now().subtract(const Duration(days: 45)),
      identificacaoSemen: 'Touro Nelore Elite - 049',
      statusGestacao: 'Prenhe',
    ),
    Inseminacao(
      id: '2',
      brincoVaca: 'BR-105',
      dataInseminacao: DateTime.now().subtract(const Duration(days: 20)),
      identificacaoSemen: 'Touro Girolando - 120',
      statusGestacao: 'Aguardando',
    ),
  ];

  /// Exposição segura da lista para a View.
  List<Inseminacao> get inseminacoes => List.unmodifiable(_inseminacoes);

  // ==========================================================
  // BLOCO 2: FORMATAÇÃO
  // ==========================================================

  /// Formata a data da inseminação para o padrão brasileiro (DD/MM/AAAA).
  String formatarData(DateTime data) {
    return DateFormat('dd/MM/yyyy').format(data);
  }

  // ==========================================================
  // BLOCO 3: REGRAS DE NEGÓCIO (CADASTRO E ATUALIZAÇÃO DE STATUS)
  // ==========================================================

  /// Valida os campos e registra uma nova inseminação com status inicial 'Aguardando'.
  /// Retorna `true` se salvou com sucesso ou `false` se faltou campo obrigatório.
  bool adicionarInseminacao({
    required String brincoVaca,
    required String identificacaoSemen,
  }) {
    if (brincoVaca.trim().isEmpty || identificacaoSemen.trim().isEmpty) {
      return false;
    }

    final novaInseminacao = Inseminacao(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      brincoVaca: brincoVaca.trim(),
      dataInseminacao: DateTime.now(),
      identificacaoSemen: identificacaoSemen.trim(),
      statusGestacao: 'Aguardando',
    );

    _inseminacoes.insert(0, novaInseminacao);
    notifyListeners(); // Avisa a View para redesenhar a lista
    return true;
  }

  /// Atualiza o status de gestação ('Prenhe', 'Falhou' ou 'Aguardando') de um item.
  void alterarStatus(int index, String novoStatus) {
    if (index < 0 || index >= _inseminacoes.length) return;

    final atual = _inseminacoes[index];
    _inseminacoes[index] = Inseminacao(
      id: atual.id,
      brincoVaca: atual.brincoVaca,
      dataInseminacao: atual.dataInseminacao,
      identificacaoSemen: atual.identificacaoSemen,
      statusGestacao: novoStatus,
    );

    notifyListeners(); // Avisa a View para atualizar o Chip de status
  }
}