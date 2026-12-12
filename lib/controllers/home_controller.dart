import 'package:flutter/material.dart';
import '../views/animais_view.dart';
import '../views/estoque_view.dart';
import '../views/producao_leite_view.dart';
import '../views/reproducao_view.dart';

/// Camada Controller: gerencia as ações e navegações da tela inicial.
/// Futuramente, se a Home exibir resumos (ex: total de animais), a lógica virá aqui.
class HomeController {
  // ==========================================================
  // BLOCO 1: MÉTODOS DE NAVEGAÇÃO ENTRE OS MÓDULOS
  // ==========================================================

  void abrirRebanho(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AnimaisView()),
    );
  }

  void abrirProducaoLeite(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProducaoLeiteView()),
    );
  }

  void abrirReproducao(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReproducaoView()),
    );
  }

  void abrirEstoque(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EstoqueView()),
    );
  }
}