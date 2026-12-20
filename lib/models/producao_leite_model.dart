/// Camada Model: representa um registro de ordenha e produção de leite.
class ProducaoLeite {
  /// Valores canônicos aceitos para o campo [turno] na API.
  static const List<String> turnosValidos = [
    'MANHA',
    'TARDE',
  ];

  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String brincoVaca;
  final DateTime dataOrdenha;
  final String turno; // 'MANHA' ou 'TARDE'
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
  // BLOCO 3: SERIALIZAÇÃO (CONVERSÃO ENTRE DART E JSON DA API)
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
    final rawId = json['id']?.toString().trim();
    if (rawId == null || rawId.isEmpty) {
      throw const FormatException(
        'Campo obrigatório "id" ausente ou vazio no JSON de ProducaoLeite.',
      );
    }

    final parsedData = DateTime.tryParse(
      (json['data_ordenha'] ?? '').toString(),
    );
    if (parsedData == null) {
      throw const FormatException(
        'Campo obrigatório "data_ordenha" inválido no JSON de ProducaoLeite.',
      );
    }

    final rawTurno = (json['turno'] ?? '').toString().trim().toUpperCase();
    final turnoNormalizado = rawTurno == 'MANHÃ' ? 'MANHA' : rawTurno;

    return ProducaoLeite(
      id: rawId,
      brincoVaca: (json['brinco_vaca'] ?? '').toString(),
      dataOrdenha: parsedData,
      turno: turnoNormalizado.isNotEmpty ? turnoNormalizado : 'MANHA',
      quantidadeLitros:
          double.tryParse((json['quantidade_litros'] ?? 0).toString()) ?? 0.0,
    );
  }
}