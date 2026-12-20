import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/inseminacao_model.dart';
import '../services/api_service.dart';

/// Camada Controller: gerencia o estado, validações e comunicação com a ApiService
/// para o módulo de Reprodução (Inseminações).
class ReproducaoController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES E ESTADO DA TELA
  // ==========================================================
  final List<String> statusOpcoes = Inseminacao.statusValidos;

  static const Map<String, String> statusLabels = {
    'AGUARDANDO': 'Aguardando',
    'PRENHE': 'Prenhe',
    'FALHOU': 'Falhou',
  };

  static String labelStatus(String status) {
    return statusLabels[status] ?? status;
  }

  List<Inseminacao> _inseminacoes = [];
  bool _carregando = false;
  String? _erro;
  String? _erroOperacao;

  List<Inseminacao> get inseminacoes => List.unmodifiable(_inseminacoes);
  bool get carregando => _carregando;
  String? get erro => _erro;
  String? get erroOperacao => _erroOperacao;

  // ==========================================================
  // BLOCO 2: FORMATAÇÃO
  // ==========================================================

  /// Formata a data da inseminação para o padrão brasileiro (DD/MM/AAAA).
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

  /// [GET] Busca todos os registros de inseminação na API.
  Future<void> carregarInseminacoes() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final dados = await ApiService.listarInseminacoes();
      _inseminacoes = dados
          .map((json) => Inseminacao.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _erro = e.message;
    } catch (e) {
      _erro = 'Erro ao carregar inseminações: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// [POST / PUT] Valida os campos e cadastra ou atualiza uma inseminação.
  Future<bool> salvarInseminacao({
    Inseminacao? inseminacaoExistente,
    required String brincoVaca,
    required String identificacaoSemen,
    required DateTime? dataInseminacao,
    required String statusGestacao,
  }) async {
    final brincoLimpo = brincoVaca.trim();
    final semenLimpo = identificacaoSemen.trim();

    if (brincoLimpo.isEmpty || semenLimpo.isEmpty) {
      _erroOperacao =
          'Preencha os campos obrigatórios (Brinco da Vaca e Sêmen/Touro).';
      return false;
    }

    if (dataInseminacao == null) {
      _erroOperacao = 'Selecione uma data de inseminação válida.';
      return false;
    }

    if (!Inseminacao.statusValidos.contains(statusGestacao)) {
      _erroOperacao = 'Selecione um status de gestação válido.';
      return false;
    }

    _erroOperacao = null;
    final isEdicao = inseminacaoExistente != null;

    try {
      final bool sucesso = isEdicao
          ? await ApiService.atualizarInseminacao(
              id: inseminacaoExistente.id,
              brincoVaca: brincoLimpo,
              dataInseminacao: dataInseminacao,
              identificacaoSemen: semenLimpo,
              statusGestacao: statusGestacao,
            )
          : await ApiService.cadastrarInseminacao(
              brincoVaca: brincoLimpo,
              dataInseminacao: dataInseminacao,
              identificacaoSemen: semenLimpo,
              statusGestacao: statusGestacao,
            );

      if (sucesso) {
        await carregarInseminacoes();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao salvar inseminação: $e';
      return false;
    }
  }

  /// [PUT] Atualiza rapidamente o status de gestação de uma inseminação na API.
  Future<bool> alterarStatus(Inseminacao inseminacao, String novoStatus) {
    return salvarInseminacao(
      inseminacaoExistente: inseminacao,
      brincoVaca: inseminacao.brincoVaca,
      identificacaoSemen: inseminacao.identificacaoSemen,
      dataInseminacao: inseminacao.dataInseminacao,
      statusGestacao: novoStatus,
    );
  }

  /// [DELETE] Exclui uma inseminação pelo ID na API.
  Future<bool> excluirInseminacao(String id) async {
    _erroOperacao = null;

    try {
      final sucesso = await ApiService.excluirInseminacao(id);

      if (sucesso) {
        await carregarInseminacoes();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao excluir inseminação: $e';
      return false;
    }
  }
}