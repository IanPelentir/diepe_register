import 'package:flutter/material.dart';
import '../models/insumo_model.dart';

/// Camada Controller: gerencia o estado e as regras de negócio do Estoque.
/// Estende ChangeNotifier para avisar a View automaticamente quando a lista mudar.
class EstoqueController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES E ESTADO (DADOS EM MEMÓRIA)
  // ==========================================================
  final List<String> categoriasDisponiveis = const [
    'Medicamento',
    'Vacina',
    'Ração',
    'Suplemento',
  ];

  // Lista simulada (futuramente será preenchida via ApiService)
  final List<Insumo> _insumos = [
    Insumo(
      id: '1',
      nome: 'Vacina Aftosa',
      categoria: 'Vacina',
      quantidade: 50.0,
      unidade: 'Doses',
      validade: '12/2027',
    ),
    Insumo(
      id: '2',
      nome: 'Sal Mineral Proteinado',
      categoria: 'Suplemento',
      quantidade: 15.0,
      unidade: 'Sacos (25kg)',
      validade: '06/2028',
    ),
    Insumo(
      id: '3',
      nome: 'Antibiótico Longa Ação',
      categoria: 'Medicamento',
      quantidade: 4.0,
      unidade: 'Frascos',
      validade: '10/2026',
    ),
  ];

  /// Exposição segura da lista (evita que a View modifique a lista diretamente).
  List<Insumo> get insumos => List.unmodifiable(_insumos);

  // ==========================================================
  // BLOCO 2: REGRAS DE NEGÓCIO (CADASTRO E VALIDAÇÃO)
  // ==========================================================

  /// Valida os campos e adiciona um novo insumo no topo da lista.
  /// Retorna `true` se salvou com sucesso ou `false` se faltou algum campo obrigatório.
  bool adicionarInsumo({
    required String nome,
    required String categoria,
    required String quantidadeTexto,
    required String unidade,
    required String validade,
  }) {
    if (nome.trim().isEmpty ||
        quantidadeTexto.trim().isEmpty ||
        unidade.trim().isEmpty ||
        validade.trim().isEmpty) {
      return false;
    }

    // Aceita vírgula ou ponto na digitação da quantidade
    final quantidade =
        double.tryParse(quantidadeTexto.trim().replaceAll(',', '.')) ?? 0.0;

    final novoInsumo = Insumo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome.trim(),
      categoria: categoria,
      quantidade: quantidade,
      unidade: unidade.trim(),
      validade: validade.trim(),
    );

    _insumos.insert(0, novoInsumo);
    notifyListeners(); // Avisa a View para redesenhar a lista
    return true;
  }
}