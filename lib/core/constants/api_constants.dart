import 'package:flutter/foundation.dart';

/// Centraliza as URLs e endpoints da API.
/// Quando a API for hospedada, basta alterar a baseUrl aqui.
class ApiConstants {
  // ==========================================================
  // BLOCO 1: URL BASE (AMBIENTE LOCAL vs PRODUÇÃO)
  // ==========================================================
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://diepe-api.onrender.com',
  );

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return 'http://localhost:8080';
    } else {
      // No Emulador Android, 10.0.2.2 aponta para o localhost do PC
      return 'http://10.0.2.2:8080';
    }
  }

  // ==========================================================
  // BLOCO 2: ENDPOINTS (ROTAS DA API)
  // ==========================================================
  static const String animais = '/animais';
  static const String insumos = '/insumos';
  static const String producaoLeite = '/producao-leite';
  static const String inseminacoes = '/inseminacoes';
}