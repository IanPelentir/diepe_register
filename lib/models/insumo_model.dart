/// Camada Model: representa um item de insumo no estoque.
class Insumo {
  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String nome;
  final String categoria;
  final double quantidade;
  final String unidade;
  final String validade;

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

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (PRONTO PARA INTEGRAÇÃO COM A API)
  // ==========================================================
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'categoria': categoria,
      'quantidade': quantidade,
      'unidade': unidade,
      'validade': validade,
    };
  }

  factory Insumo.fromJson(Map<String, dynamic> json) {
    return Insumo(
      id: (json['id'] ?? '').toString(),
      nome: (json['nome'] ?? '').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      quantidade: double.tryParse((json['quantidade'] ?? 0).toString()) ?? 0.0,
      unidade: (json['unidade'] ?? '').toString(),
      validade: (json['validade'] ?? '').toString(),
    );
  }
}