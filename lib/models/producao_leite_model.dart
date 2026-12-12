/// Camada Model: representa um registro de ordenha e produção de leite.
class ProducaoLeite {
  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String brincoVaca;
  final DateTime dataOrdenha;
  final String turno; // 'Manha' ou 'Tarde'
  final double quantidadeLitros;

  // ==========================================================
  // BLOCO 2: CONSTRUTOR
  // ==========================================================
  ProducaoLeite({
    required this.id,
    required this.brincoVaca,
    required this.dataOrdenha,
    required this.turno,
    required this.quantidadeLitros,
  });

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (PRONTO PARA INTEGRAÇÃO COM A API)
  // ==========================================================
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brinco_vaca': brincoVaca,
      'data_ordenha': dataOrdenha.toIso8601String(),
      'turno': turno,
      'quantidade_litros': quantidadeLitros,
    };
  }

  factory ProducaoLeite.fromJson(Map<String, dynamic> json) {
    return ProducaoLeite(
      id: (json['id'] ?? '').toString(),
      brincoVaca: (json['brinco_vaca'] ?? '').toString(),
      dataOrdenha: DateTime.tryParse(
            (json['data_ordenha'] ?? '').toString(),
          ) ??
          DateTime.now(),
      turno: (json['turno'] ?? 'Manha').toString(),
      quantidadeLitros:
          double.tryParse((json['quantidade_litros'] ?? 0).toString()) ?? 0.0,
    );
  }
}