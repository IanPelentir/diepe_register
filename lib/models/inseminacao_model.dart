/// Camada Model: representa um registro de inseminação/reprodução.
class Inseminacao {
  // ==========================================================
  // BLOCO 1: ATRIBUTOS
  // ==========================================================
  final String id;
  final String brincoVaca;
  final DateTime dataInseminacao;
  final String identificacaoSemen;
  final String statusGestacao;

  // ==========================================================
  // BLOCO 2: CONSTRUTOR
  // ==========================================================
  Inseminacao({
    required this.id,
    required this.brincoVaca,
    required this.dataInseminacao,
    required this.identificacaoSemen,
    this.statusGestacao = 'Aguardando',
  });

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (PRONTO PARA INTEGRAÇÃO COM A API)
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
    return Inseminacao(
      id: (json['id'] ?? '').toString(),
      brincoVaca: (json['brinco_vaca'] ?? '').toString(),
      dataInseminacao: DateTime.tryParse(
            (json['data_inseminacao'] ?? '').toString(),
          ) ??
          DateTime.now(),
      identificacaoSemen: (json['identificacao_semen'] ?? '').toString(),
      statusGestacao: (json['status_gestacao'] ?? 'Aguardando').toString(),
    );
  }
}