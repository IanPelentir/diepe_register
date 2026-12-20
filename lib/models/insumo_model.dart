/// Camada Model: representa um item de insumo no estoque.
class Insumo {
  /// Valores canônicos aceitos para o campo [categoria] na API.
  static const List<String> categoriasValidas = [
    'MEDICAMENTO',
    'VACINA',
    'MATERIAL DE APLICACAO',
    'RACAO',
    'SUPLEMENTO',
  ];

  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String nome;
  final String
  categoria; // 'MEDICAMENTO', 'VACINA', 'MATERIAL DE APLICACAO', 'RACAO', 'SUPLEMENTO'
  final double quantidade;
  final String unidade;
  final DateTime validade;

  // ==========================================================
  // BLOCO 2: CONSTRUTOR
  // ==========================================================
  Insumo({
    required this.id,
    required this.nome,
    required this.categoria,
    required this.quantidade,
    required this.unidade,
    required this.validade,
  });

  /// Formata uma data no padrão ISO-8601 reduzido (`YYYY-MM-DD`).
  static String formatarDataIso(DateTime data) {
    final mes = data.month.toString().padLeft(2, '0');
    final dia = data.day.toString().padLeft(2, '0');
    return '${data.year}-$mes-$dia';
  }

  static String _normalizarCategoria(dynamic rawCategoria) {
    final normalizada = (rawCategoria ?? '').toString().trim().toUpperCase();
    if (normalizada == 'RAÇÃO') {
      return 'RACAO';
    }
    if (normalizada == 'MATERIAIS DE APLICACAO') {
      return 'MATERIAL DE APLICACAO';
    }
    return normalizada;
  }

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (CONVERSÃO ENTRE DART E JSON DA API)
  // ==========================================================
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'categoria': categoria,
      'quantidade': quantidade,
      'unidade': unidade,
      'validade': formatarDataIso(validade),
    };
  }

  factory Insumo.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    if (rawId == null || rawId.isEmpty) {
      throw const FormatException(
        'Campo obrigatório "id" ausente ou vazio no JSON de Insumo.',
      );
    }

    final parsedValidade = DateTime.tryParse(
      (json['validade'] ?? '').toString(),
    );
    if (parsedValidade == null) {
      throw const FormatException(
        'Campo obrigatório "validade" inválido no JSON de Insumo.',
      );
    }

    final categoriaNormalizada = _normalizarCategoria(json['categoria']);

    return Insumo(
      id: rawId,
      nome: (json['nome'] ?? '').toString(),
      categoria: categoriaNormalizada,
      quantidade: double.tryParse((json['quantidade'] ?? 0).toString()) ?? 0.0,
      unidade: (json['unidade'] ?? '').toString(),
      validade: parsedValidade,
    );
  }
}