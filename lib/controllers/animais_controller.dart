import 'package:flutter/material.dart';
import '../models/animal_model.dart';
import '../services/api_service.dart';

/// Camada Controller: gerencia o estado, validações e comunicação com a ApiService
/// para o módulo de Rebanho (Animais).
class AnimaisController extends ChangeNotifier {
  // ==========================================================
  // BLOCO 1: CONSTANTES DO MÓDULO (OPÇÕES DE FORMULÁRIO)
  // ==========================================================
  final List<String> categorias = const [
    'Vaca em Lactação',
    'Vaca Seca',
    'Bezerro(a)',
    'Boi de Engorda',
    'Touro',
  ];

  final List<String> statusOpcoes = Animal.statusValidos;

  static const Map<String, String> statusLabels = {
    'ATIVO': 'Ativo',
    'COTADO_DESCARTE': 'Cotado para Descarte',
    'DESCARTADO': 'Descartado',
  };

  static String labelStatus(String status) {
    return statusLabels[status] ?? status;
  }

  // ==========================================================
  // BLOCO 2: ESTADO DA TELA (LISTA, CARREGAMENTO E ERRO)
  // ==========================================================
  List<Animal> _animais = [];
  bool _carregando = false;
  String? _erro;
  String? _erroOperacao;

  List<Animal> get animais => List.unmodifiable(_animais);
  bool get carregando => _carregando;
  String? get erro => _erro;
  String? get erroOperacao => _erroOperacao;

  // ==========================================================
  // BLOCO 3: COMUNICAÇÃO COM A API (CRUD)
  // ==========================================================

  /// [GET] Busca a lista de animais na API e atualiza o estado da tela.
  Future<void> carregarAnimais() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final dados = await ApiService.listarAnimais();
      _animais = dados
          .map((json) => Animal.fromJson(json as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _erro = e.message;
    } catch (e) {
      _erro = 'Erro ao carregar animais: $e';
    } finally {
      _carregando = false;
      notifyListeners();
    }
  }

  /// [POST / PUT] Valida os campos e cadastra um novo animal ou atualiza um existente.
  /// Retorna `true` se a API confirmou a operação, ou `false` em caso de erro/validação.
  Future<bool> salvarAnimal({
    Animal? animalExistente,
    required String brinco,
    required String nome,
    required String raca,
    required String? sexo,
    required String categoria,
    required String status,
  }) async {
    final brincoLimpo = brinco.trim();
    final racaLimpa = raca.trim();

    if (brincoLimpo.isEmpty || racaLimpa.isEmpty) {
      _erroOperacao = 'Preencha os campos obrigatórios (Brinco e Raça).';
      return false;
    }

    if (sexo == null || (sexo != 'M' && sexo != 'F')) {
      _erroOperacao = 'Selecione um sexo válido (M ou F).';
      return false;
    }

    final nomeLimpo = nome.trim().isEmpty ? null : nome.trim();
    final isEdicao = animalExistente != null;
    _erroOperacao = null;

    try {
      final bool sucesso = isEdicao
          ? await ApiService.atualizarAnimal(
              id: animalExistente.id,
              brinco: brincoLimpo,
              nome: nomeLimpo,
              categoria: categoria,
              raca: racaLimpa,
              sexo: sexo,
              dataNascimento: animalExistente.dataNascimento,
              status: status,
            )
          : await ApiService.cadastrarAnimal(
              brinco: brincoLimpo,
              nome: nomeLimpo,
              categoria: categoria,
              raca: racaLimpa,
              sexo: sexo,
              dataNascimento: null,
            );

      if (sucesso) {
        await carregarAnimais();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao salvar animal: $e';
      return false;
    }
  }

  /// [DELETE] Exclui um animal pelo ID na API e recarrega a lista.
  Future<bool> excluirAnimal(String id) async {
    _erroOperacao = null;

    try {
      final sucesso = await ApiService.excluirAnimal(id);

      if (sucesso) {
        await carregarAnimais();
      }

      return sucesso;
    } on ApiException catch (e) {
      _erroOperacao = e.message;
      return false;
    } catch (e) {
      _erroOperacao = 'Erro ao excluir animal: $e';
      return false;
    }
  }
}