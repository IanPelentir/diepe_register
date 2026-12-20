import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/animal_model.dart';
import '../models/inseminacao_model.dart';
import '../models/insumo_model.dart';
import '../models/producao_leite_model.dart';

/// Exceção padronizada para falhas de comunicação ou resposta de erro da API.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic details;

  const ApiException({
    this.statusCode,
    required this.message,
    this.details,
  });

  @override
  String toString() => message;
}

/// Camada de Serviço: responsável exclusivamente pela comunicação HTTP com a API.
/// Regra MVC: apenas os Controllers devem chamar esta classe (nunca as Views).
class ApiService {
  // ==========================================================
  // BLOCO 1: CONFIGURAÇÕES PADRÃO DAS REQUISIÇÕES
  // ==========================================================
  static const Duration _requestTimeout = Duration(seconds: 30);

  static const Map<String, String> _acceptJsonHeaders = {
    'Accept': 'application/json',
  };

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Uri _buildUri(String endpoint) {
    return Uri.parse('${ApiConstants.baseUrl}$endpoint');
  }

  static Future<http.Response> _sendRequest(
    Future<http.Response> Function() request, {
    required String connectionErrorMessage,
  }) async {
    try {
      return await request().timeout(_requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        message: 'Tempo limite de conexão excedido ao comunicar com a API.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      debugPrint('$connectionErrorMessage: $e');
      throw ApiException(
        message: '$connectionErrorMessage. Verifique a conexão com a API.',
        details: e.toString(),
      );
    }
  }

  static ApiException _parseApiException(
    http.Response response, {
    required String fallbackMessage,
  }) {
    String message = response.statusCode == 409
        ? 'Conflito de dados (HTTP 409).'
        : fallbackMessage;
    dynamic details;

    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final apiError = decoded['error']?.toString().trim();
          if (apiError != null && apiError.isNotEmpty) {
            message = apiError;
          }
          details = decoded['details'];
        }
      } catch (_) {
        // Corpo não é JSON válido; mantém mensagem de fallback.
      }
    }

    return ApiException(
      statusCode: response.statusCode,
      message: message,
      details: details,
    );
  }

  static void _validarId(String id, {String recurso = 'animal'}) {
    if (id.trim().isEmpty) {
      throw ApiException(
        message: 'ID de $recurso inválido ou ausente.',
      );
    }
  }

  static Future<List<dynamic>> _getList(
    String endpoint, {
    required String resourceLabel,
  }) async {
    final response = await _sendRequest(
      () => http.get(
        _buildUri(endpoint),
        headers: _acceptJsonHeaders,
      ),
      connectionErrorMessage: 'Erro de conexão ao listar $resourceLabel',
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is List<dynamic>) {
        return decoded;
      }
      throw ApiException(
        statusCode: 200,
        message: 'Formato de resposta inválido ao listar $resourceLabel.',
      );
    }

    throw _parseApiException(
      response,
      fallbackMessage:
          'Erro ao carregar $resourceLabel (HTTP ${response.statusCode}).',
    );
  }

  static Future<bool> _post(
    String endpoint, {
    required Map<String, dynamic> body,
    required String resourceLabel,
  }) async {
    final response = await _sendRequest(
      () => http.post(
        _buildUri(endpoint),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
      connectionErrorMessage: 'Erro de conexão ao cadastrar $resourceLabel',
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage:
          'Erro ao cadastrar $resourceLabel (HTTP ${response.statusCode}).',
    );
  }

  static Future<bool> _put(
    String endpoint,
    String id, {
    required Map<String, dynamic> body,
    required String resourceLabel,
  }) async {
    _validarId(id, recurso: resourceLabel);

    final response = await _sendRequest(
      () => http.put(
        _buildUri('$endpoint/$id'),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      ),
      connectionErrorMessage: 'Erro de conexão ao atualizar $resourceLabel',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage:
          'Erro ao atualizar $resourceLabel (HTTP ${response.statusCode}).',
    );
  }

  static Future<bool> _delete(
    String endpoint,
    String id, {
    required String resourceLabel,
  }) async {
    _validarId(id, recurso: resourceLabel);

    final response = await _sendRequest(
      () => http.delete(
        _buildUri('$endpoint/$id'),
        headers: _acceptJsonHeaders,
      ),
      connectionErrorMessage: 'Erro de conexão ao excluir $resourceLabel',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage:
          'Erro ao excluir $resourceLabel (HTTP ${response.statusCode}).',
    );
  }

  // ==========================================================
  // BLOCO 2: OPERAÇÕES DE ANIMAIS (CRUD)
  // ==========================================================

  /// [GET] Busca a lista completa de animais cadastrados na API.
  static Future<List<dynamic>> listarAnimais() async {
    final response = await _sendRequest(
      () => http.get(
        _buildUri(ApiConstants.animais),
        headers: _acceptJsonHeaders,
      ),
      connectionErrorMessage: 'Erro de conexão ao listar animais',
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is List<dynamic>) {
        return decoded;
      }
      throw const ApiException(
        statusCode: 200,
        message: 'Formato de resposta inválido ao listar animais.',
      );
    }

    throw _parseApiException(
      response,
      fallbackMessage: 'Erro ao carregar animais (HTTP ${response.statusCode}).',
    );
  }

  /// [POST] Envia os dados de um novo animal para cadastro.
  static Future<bool> cadastrarAnimal({
    required String brinco,
    required String? nome,
    required String categoria,
    required String raca,
    required String sexo,
    String? dataNascimento,
  }) async {
    final response = await _sendRequest(
      () => http.post(
        _buildUri(ApiConstants.animais),
        headers: _jsonHeaders,
        body: jsonEncode({
          'brinco': brinco,
          'nome': nome,
          'categoria': categoria,
          'raca': raca,
          'sexo': sexo,
          'data_nascimento': dataNascimento,
          'status': 'ATIVO',
        }),
      ),
      connectionErrorMessage: 'Erro de conexão ao cadastrar animal',
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage: 'Erro ao cadastrar animal (HTTP ${response.statusCode}).',
    );
  }

  /// [PUT] Atualiza os dados de um animal existente pelo ID.
  static Future<bool> atualizarAnimal({
    required String id,
    required String brinco,
    required String? nome,
    required String categoria,
    required String raca,
    required String sexo,
    String? dataNascimento,
    required String status,
  }) async {
    _validarId(id);

    final statusCanonico = status.trim().toUpperCase();
    if (!Animal.statusValidos.contains(statusCanonico)) {
      throw ApiException(
        message: 'Status inválido para atualização: "$status".',
      );
    }

    final response = await _sendRequest(
      () => http.put(
        _buildUri('${ApiConstants.animais}/$id'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'brinco': brinco,
          'nome': nome,
          'categoria': categoria,
          'raca': raca,
          'sexo': sexo,
          'data_nascimento': dataNascimento,
          'status': statusCanonico,
        }),
      ),
      connectionErrorMessage: 'Erro de conexão ao atualizar animal',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage: 'Erro ao atualizar animal (HTTP ${response.statusCode}).',
    );
  }

  /// [DELETE] Remove um animal do banco de dados pelo ID.
  static Future<bool> excluirAnimal(String id) async {
    _validarId(id);

    final response = await _sendRequest(
      () => http.delete(
        _buildUri('${ApiConstants.animais}/$id'),
        headers: _acceptJsonHeaders,
      ),
      connectionErrorMessage: 'Erro de conexão ao excluir animal',
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    throw _parseApiException(
      response,
      fallbackMessage: 'Erro ao excluir animal (HTTP ${response.statusCode}).',
    );
  }

  // ==========================================================
  // BLOCO 3: OPERAÇÕES DE PRODUÇÃO DE LEITE (CRUD)
  // ==========================================================

  /// [GET] Busca todos os registros de ordenha.
  static Future<List<dynamic>> listarProducoesLeite() {
    return _getList(
      ApiConstants.producaoLeite,
      resourceLabel: 'produções de leite',
    );
  }

  /// [POST] Cadastra um novo registro de ordenha.
  static Future<bool> cadastrarProducaoLeite({
    required String brincoVaca,
    required DateTime dataOrdenha,
    required String turno,
    required double quantidadeLitros,
  }) {
    final turnoCanonico = turno.trim().toUpperCase();
    if (!ProducaoLeite.turnosValidos.contains(turnoCanonico)) {
      throw ApiException(message: 'Turno inválido: "$turno".');
    }

    return _post(
      ApiConstants.producaoLeite,
      resourceLabel: 'produção de leite',
      body: {
        'brinco_vaca': brincoVaca,
        'data_ordenha': dataOrdenha.toIso8601String(),
        'turno': turnoCanonico,
        'quantidade_litros': quantidadeLitros,
      },
    );
  }

  /// [PUT] Atualiza um registro de ordenha existente pelo ID.
  static Future<bool> atualizarProducaoLeite({
    required String id,
    required String brincoVaca,
    required DateTime dataOrdenha,
    required String turno,
    required double quantidadeLitros,
  }) {
    final turnoCanonico = turno.trim().toUpperCase();
    if (!ProducaoLeite.turnosValidos.contains(turnoCanonico)) {
      throw ApiException(message: 'Turno inválido: "$turno".');
    }

    return _put(
      ApiConstants.producaoLeite,
      id,
      resourceLabel: 'produção de leite',
      body: {
        'brinco_vaca': brincoVaca,
        'data_ordenha': dataOrdenha.toIso8601String(),
        'turno': turnoCanonico,
        'quantidade_litros': quantidadeLitros,
      },
    );
  }

  /// [DELETE] Remove um registro de ordenha pelo ID.
  static Future<bool> excluirProducaoLeite(String id) {
    return _delete(
      ApiConstants.producaoLeite,
      id,
      resourceLabel: 'produção de leite',
    );
  }

  // ==========================================================
  // BLOCO 4: OPERAÇÕES DE INSUMOS / ESTOQUE (CRUD)
  // ==========================================================

  /// [GET] Busca todos os insumos cadastrados no estoque.
  static Future<List<dynamic>> listarInsumos() {
    return _getList(
      ApiConstants.insumos,
      resourceLabel: 'insumos',
    );
  }

  /// [POST] Cadastra um novo insumo no estoque.
  static Future<bool> cadastrarInsumo({
    required String nome,
    required String categoria,
    required double quantidade,
    required String unidade,
    required DateTime validade,
  }) {
    final categoriaCanonica = categoria.trim().toUpperCase();
    if (!Insumo.categoriasValidas.contains(categoriaCanonica)) {
      throw ApiException(message: 'Categoria de insumo inválida: "$categoria".');
    }

    return _post(
      ApiConstants.insumos,
      resourceLabel: 'insumo',
      body: {
        'nome': nome,
        'categoria': categoriaCanonica,
        'quantidade': quantidade,
        'unidade': unidade,
        'validade': Insumo.formatarDataIso(validade),
      },
    );
  }

  /// [PUT] Atualiza os dados de um insumo existente pelo ID.
  static Future<bool> atualizarInsumo({
    required String id,
    required String nome,
    required String categoria,
    required double quantidade,
    required String unidade,
    required DateTime validade,
  }) {
    final categoriaCanonica = categoria.trim().toUpperCase();
    if (!Insumo.categoriasValidas.contains(categoriaCanonica)) {
      throw ApiException(message: 'Categoria de insumo inválida: "$categoria".');
    }

    return _put(
      ApiConstants.insumos,
      id,
      resourceLabel: 'insumo',
      body: {
        'nome': nome,
        'categoria': categoriaCanonica,
        'quantidade': quantidade,
        'unidade': unidade,
        'validade': Insumo.formatarDataIso(validade),
      },
    );
  }

  /// [DELETE] Remove um insumo do estoque pelo ID.
  static Future<bool> excluirInsumo(String id) {
    return _delete(
      ApiConstants.insumos,
      id,
      resourceLabel: 'insumo',
    );
  }

  // ==========================================================
  // BLOCO 5: OPERAÇÕES DE INSEMINAÇÃO / REPRODUÇÃO (CRUD)
  // ==========================================================

  /// [GET] Busca todos os registros de inseminação.
  static Future<List<dynamic>> listarInseminacoes() {
    return _getList(
      ApiConstants.inseminacoes,
      resourceLabel: 'inseminações',
    );
  }

  /// [POST] Cadastra um novo registro de inseminação.
  static Future<bool> cadastrarInseminacao({
    required String brincoVaca,
    required DateTime dataInseminacao,
    required String identificacaoSemen,
    String statusGestacao = 'AGUARDANDO',
  }) {
    final statusCanonico = statusGestacao.trim().toUpperCase();
    if (!Inseminacao.statusValidos.contains(statusCanonico)) {
      throw ApiException(
        message: 'Status de gestação inválido: "$statusGestacao".',
      );
    }

    return _post(
      ApiConstants.inseminacoes,
      resourceLabel: 'inseminação',
      body: {
        'brinco_vaca': brincoVaca,
        'data_inseminacao': dataInseminacao.toIso8601String(),
        'identificacao_semen': identificacaoSemen,
        'status_gestacao': statusCanonico,
      },
    );
  }

  /// [PUT] Atualiza um registro de inseminação existente pelo ID.
  static Future<bool> atualizarInseminacao({
    required String id,
    required String brincoVaca,
    required DateTime dataInseminacao,
    required String identificacaoSemen,
    required String statusGestacao,
  }) {
    final statusCanonico = statusGestacao.trim().toUpperCase();
    if (!Inseminacao.statusValidos.contains(statusCanonico)) {
      throw ApiException(
        message: 'Status de gestação inválido: "$statusGestacao".',
      );
    }

    return _put(
      ApiConstants.inseminacoes,
      id,
      resourceLabel: 'inseminação',
      body: {
        'brinco_vaca': brincoVaca,
        'data_inseminacao': dataInseminacao.toIso8601String(),
        'identificacao_semen': identificacaoSemen,
        'status_gestacao': statusCanonico,
      },
    );
  }

  /// [DELETE] Remove um registro de inseminação pelo ID.
  static Future<bool> excluirInseminacao(String id) {
    return _delete(
      ApiConstants.inseminacoes,
      id,
      resourceLabel: 'inseminação',
    );
  }
}