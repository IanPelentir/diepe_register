import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

/// Camada de Serviço: responsável exclusivamente pela comunicação HTTP com a API.
/// Regra MVC: apenas os Controllers devem chamar esta classe (nunca as Views).
class ApiService {
  // ==========================================================
  // BLOCO 1: CONFIGURAÇÕES PADRÃO DAS REQUISIÇÕES
  // ==========================================================
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  static Uri _buildUri(String endpoint) {
    return Uri.parse('${ApiConstants.baseUrl}$endpoint');
  }

  // ==========================================================
  // BLOCO 2: OPERAÇÕES DE ANIMAIS (CRUD)
  // ==========================================================

  /// [GET] Busca a lista completa de animais cadastrados na API.
  static Future<List<dynamic>> listarAnimais() async {
    try {
      final response = await http.get(_buildUri(ApiConstants.animais));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Erro ao carregar animais: ${response.body}');
      }
    } catch (e) {
      debugPrint('Erro de conexão ao listar animais: $e');
      return [];
    }
  }

  /// [POST] Envia os dados de um novo animal para cadastro.
  static Future<bool> cadastrarAnimal({
    required String brinco,
    required String? nome,
    required String categoria,
    required String? raca,
    String? sexo,
    String? dataNascimento,
  }) async {
    try {
      final response = await http.post(
        _buildUri(ApiConstants.animais),
        headers: _jsonHeaders,
        body: jsonEncode({
          'brinco': brinco,
          'nome': nome,
          'categoria': categoria,
          'raca': raca,
          'sexo': sexo,
          'data_nascimento': dataNascimento,
          'status': 'Ativo',
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Erro ao cadastrar animal: $e');
      return false;
    }
  }

  /// [PUT] Atualiza os dados de um animal existente pelo ID.
  static Future<bool> atualizarAnimal({
    required String id,
    required String brinco,
    required String? nome,
    required String categoria,
    required String? raca,
    String? sexo,
    String? dataNascimento,
    required String status,
  }) async {
    try {
      final response = await http.put(
        _buildUri('${ApiConstants.animais}/$id'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'brinco': brinco,
          'nome': nome,
          'categoria': categoria,
          'raca': raca,
          'sexo': sexo,
          'data_nascimento': dataNascimento,
          'status': status,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao atualizar animal: $e');
      return false;
    }
  }

  /// [DELETE] Remove um animal do banco de dados pelo ID.
  static Future<bool> excluirAnimal(String id) async {
    try {
      final response = await http.delete(
        _buildUri('${ApiConstants.animais}/$id'),
        headers: _jsonHeaders,
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erro ao excluir animal: $e');
      return false;
    }
  }
}