import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/insumo_model.dart';
import '../services/api_service.dart';

/// Camada Controller: gerencia o estado, validações e comunicação com a ApiService
/// para o módulo de Estoque & Saúde (Insumos).
class EstoqueController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES E ESTADO DA TELA
  // ==========================================================
  final List<String> categoriasDisponiveis = Insumo.categoriasValidas;

  static const Map<String, String> categoriaLabels = {
    'MEDICAMENTO': 'Medicamento',
    'VACINA': 'Vacina',
    'RACAO': 'Ração',
    'SUPLEMENTO': 'Suplemento',
  };

  static String labelCategoria(String categoria) {
    return categoriaLabels[categoria] ?? categoria;
  }

  List<Insumo> _insumos = [];
  bool _carregando = false;
  String? _erro;
  String? _erroOperacao;

  List<Insumo> get insumos => List.unmodifiable(_insumos);
  bool get carregando => _carregando;
  String? get erro => _erro;
  String? get erroOperacao => _erroOperacao;

  // ==========================================================
  // BLOCO 2: FORMATAÇÃO
  // ==========================================================

  /// Formata a validade para exibição no padrão brasileiro (DD/MM/AAAA).
  String formatarData(DateTime data) {
    return DateFormat('dd/MM/yyyy').format(data);
  }

  /// Formata a data para exibição ISO reduzida (YYYY-MM-DD).
  String formatarDataIso(DateTime data) {
    return Insumo.formatarDataIso(data);
  }

  // ==========================================================
  // BLOCO 3: COMUNICAÇÃO COM A API (CRUD)
  // ==========================================================

  /// [GET] Busca todos os insumos cadastrados na API.
  Future<void> carregarInsumos() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final dados = await ApiService.listarInsumos();
      _insumos = dados
          .map((json) => Insumo.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _erro = e.message;
    } catch (e) {
      _erro = 'Erro ao carregar insumos: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// [POST / PUT] Valida os campos e cadastra ou atualiza um insumo.
  Future<bool> salvarInsumo({
    Insumo? insumoExistente,
    required String nome,
    required String? categoria,
    required String quantidadeTexto,
    required String unidade,
    required DateTime? validade,
  }) async {
    final nomeLimpo = nome.trim();
    final unidadeLimpa = unidade.trim();

    if (nomeLimpo.isEmpty || unidadeLimpa.isEmpty) {
      _erroOperacao = 'Preencha os campos obrigatórios (Nome e Unidade).';
      return false;
    }

    if (categoria == null || !Insumo.categoriasValidas.contains(categoria)) {
      _erroOperacao = 'Selecione uma categoria válida para o insumo.';
      return false;
    }

    final quantidade =
        double.tryParse(quantidadeTexto.trim().replaceAll(',', '.'));
    if (quantidade == null || quantidade <= 0) {
      _erroOperacao = 'Informe uma quantidade maior que zero.';
      return false;
    }

    if (validade == null) {
      _erroOperacao = 'Selecione uma data de validade válida.';
      return false;
    }

    _erroOperacao = null;
    final isEdicao = insumoExistente != null;

    try {
      final bool sucesso = isEdicao
          ? await ApiService.atualizarInsumo(
              id: insumoExistente.id,
              nome: nomeLimpo,
              categoria: categoria,
              quantidade: quantidade,
              unidade: unidadeLimpa,
              validade: validade,
            )
          : await ApiService.cadastrarInsumo(
              nome: nomeLimpo,
              categoria: categoria,
              quantidade: quantidade,
              unidade: unidadeLimpa,
              validade: validade,
            );

      if (sucesso) {
        await carregarInsumos();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao salvar insumo: $e';
      return false;
    }
  }

  /// [DELETE] Exclui um insumo pelo ID na API.
  Future<bool> excluirInsumo(String id) async {
    _erroOperacao = null;

    try {
      final sucesso = await ApiService.excluirInsumo(id);

      if (sucesso) {
        await carregarInsumos();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao excluir insumo: $e';
      return false;
    }
  }
}