/// Camada Model: representa um registro de inseminação/reprodução.
class Inseminacao {
  /// Valores canônicos aceitos para o campo [statusGestacao] na API.
  static const List<String> statusValidos = [
    'AGUARDANDO',
    'PRENHE',
    'FALHOU',
  ];

  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String brincoVaca;
  final DateTime dataInseminacao;
  final String identificacaoSemen;
  final String statusGestacao; // 'AGUARDANDO', 'PRENHE' ou 'FALHOU'

  // ==========================================================
  // BLOCO 2: CONSTRUTOR
  // ==========================================================
  Inseminacao({
    required this.id,
    required this.brincoVaca,
    required this.dataInseminacao,
    required this.identificacaoSemen,
    this.statusGestacao = 'AGUARDANDO',
  });

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (CONVERSÃO ENTRE DART E JSON DA API)
  // ==========================================================
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brinco_vaca': brincoVaca,
      'data_inseminacao': dataInseminacao.toIso8601String(),
      'identificacao_semen': identificacaoSemen,
      'status_gestacao': statusGestacao,
    };
  }

  factory Inseminacao.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    if (rawId == null || rawId.isEmpty) {
      throw const FormatException(
        'Campo obrigatório "id" ausente ou vazio no JSON de Inseminacao.',
      );
    }

    final parsedData = DateTime.tryParse(
      (json['data_inseminacao'] ?? '').toString(),
    );
    if (parsedData == null) {
      throw const FormatException(
        'Campo obrigatório "data_inseminacao" inválido no JSON de Inseminacao.',
      );
    }

    final rawStatus =
        (json['status_gestacao'] ?? '').toString().trim().toUpperCase();

    return Inseminacao(
      id: rawId,
      brincoVaca: (json['brinco_vaca'] ?? '').toString(),
      dataInseminacao: parsedData,
      identificacaoSemen: (json['identificacao_semen'] ?? '').toString(),
      statusGestacao: rawStatus.isNotEmpty ? rawStatus : 'AGUARDANDO',
    );
  }
}