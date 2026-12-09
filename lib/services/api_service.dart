import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Define o IP base dependendo de onde o app está rodando
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    } else {
      // Para o Emulador Android, 10.0.2.2 aponta para o localhost da máquina hospedeira
      return 'http://10.0.2.2:8080';
    }
  }

  // 1. Buscar lista de animais
  static Future<List<dynamic>> listarAnimais() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/animais'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erro ao carregar animais: ${response.body}');
      }
    } catch (e) {
      print('Erro de conexão: $e');
      return [];
    }
  }

  // 2. Cadastrar um novo animal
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
        Uri.parse('$baseUrl/animais'),
        headers: {'Content-Type': 'application/json'},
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
      print('Erro ao cadastrar: $e');
      return false;
    }
  }

  // 3. Atualizar um animal existente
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
        Uri.parse('$baseUrl/animais/$id'),
        headers: {'Content-Type': 'application/json'},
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
      print('Erro ao atualizar: $e');
      return false;
    }
  }

  // 4. Excluir um animal pelo ID
  static Future<bool> excluirAnimal(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/animais/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Erro ao excluir: $e');
      return false;
    }
  }
}