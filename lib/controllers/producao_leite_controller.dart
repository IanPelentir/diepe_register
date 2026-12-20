import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/producao_leite_model.dart';
import '../services/api_service.dart';

/// Camada Controller: gerencia o estado, cálculos e comunicação com a ApiService
/// para o módulo de Produção de Leite.
class ProducaoLeiteController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES E ESTADO DA TELA
  // ==========================================================
  final List<String> turnosDisponiveis = ProducaoLeite.turnosValidos;

  static const Map<String, String> turnoLabels = {
    'MANHA': 'Manhã',
    'TARDE': 'Tarde',
  };

  static String labelTurno(String turno) {
    return turnoLabels[turno] ?? turno;
  }

  List<ProducaoLeite> _producoes = [];
  bool _carregando = false;
  String? _erro;
  String? _erroOperacao;

  List<ProducaoLeite> get producoes => List.unmodifiable(_producoes);
  bool get carregando => _carregando;
  String? get erro => _erro;
  String? get erroOperacao => _erroOperacao;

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

  /// Formata a data para exibição ISO reduzida (YYYY-MM-DD).
  String formatarDataIso(DateTime data) {
    return DateFormat('yyyy-MM-dd').format(data);
  }

  // ==========================================================
  // BLOCO 3: COMUNICAÇÃO COM A API (CRUD)
  // ==========================================================

  /// [GET] Busca os registros de produção de leite na API.
  Future<void> carregarProducoes() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final dados = await ApiService.listarProducoesLeite();
      _producoes = dados
          .map((json) => ProducaoLeite.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _erro = e.message;
    } catch (e) {
      _erro = 'Erro ao carregar produções de leite: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// [POST / PUT] Valida os campos e cadastra ou atualiza um registro de ordenha.
  Future<bool> salvarProducao({
    ProducaoLeite? producaoExistente,
    required String brincoVaca,
    required String litrosTexto,
    required String? turno,
    required DateTime? dataOrdenha,
  }) async {
    final brincoLimpo = brincoVaca.trim();
    if (brincoLimpo.isEmpty) {
      _erroOperacao = 'Informe o número do brinco da vaca.';
      return false;
    }

    final litros =
        double.tryParse(litrosTexto.trim().replaceAll(',', '.'));
    if (litros == null || litros <= 0) {
      _erroOperacao = 'Informe uma quantidade de litros maior que zero.';
      return false;
    }

    if (turno == null || !ProducaoLeite.turnosValidos.contains(turno)) {
      _erroOperacao = 'Selecione um turno válido (Manhã ou Tarde).';
      return false;
    }

    if (dataOrdenha == null) {
      _erroOperacao = 'Selecione uma data de ordenha válida.';
      return false;
    }

    _erroOperacao = null;
    final isEdicao = producaoExistente != null;

    try {
      final bool sucesso = isEdicao
          ? await ApiService.atualizarProducaoLeite(
              id: producaoExistente.id,
              brincoVaca: brincoLimpo,
              dataOrdenha: dataOrdenha,
              turno: turno,
              quantidadeLitros: litros,
            )
          : await ApiService.cadastrarProducaoLeite(
              brincoVaca: brincoLimpo,
              dataOrdenha: dataOrdenha,
              turno: turno,
              quantidadeLitros: litros,
            );

      if (sucesso) {
        await carregarProducoes();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao salvar registro de ordenha: $e';
      return false;
    }
  }

  /// [DELETE] Exclui um registro de ordenha pelo ID na API.
  Future<bool> excluirProducao(String id) async {
    _erroOperacao = null;

    try {
      final sucesso = await ApiService.excluirProducaoLeite(id);

      if (sucesso) {
        await carregarProducoes();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao excluir registro de ordenha: $e';
      return false;
    }
  }
}