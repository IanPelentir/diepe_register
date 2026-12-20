/// Camada Model: representa a entidade Animal e sabe se converter de/para JSON.
class Animal {
  /// Valores canônicos aceitos para o campo [status] na API.
  static const List<String> statusValidos = [
    'ATIVO',
    'COTADO_DESCARTE',
    'DESCARTADO',
  ];

  // ==========================================================
  // BLOCO 1: ATRIBUTOS (DADOS DO ANIMAL)
  // ==========================================================
  final String id;
  final String brinco;
  final String? nome;
  final String sexo; // 'M' ou 'F'
  final String categoria;
  final String raca;
  final String? dataNascimento;
  final String status; // 'ATIVO', 'COTADO_DESCARTE' ou 'DESCARTADO'

  // ==========================================================
  // BLOCO 2: CONSTRUTOR
  // ==========================================================
  Animal({
    required this.id,
    required this.brinco,
    this.nome,
    required this.sexo,
    required this.categoria,
    required this.raca,
    this.dataNascimento,
    this.status = 'ATIVO',
  });

  // ==========================================================
  // BLOCO 3: SERIALIZAÇÃO (CONVERSÃO ENTRE DART E JSON DA API)
  // ==========================================================

  /// Converte o objeto Animal para Map (usado ao enviar dados para a API).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brinco': brinco,
      'nome': nome,
      'sexo': sexo,
      'categoria': categoria,
      'raca': raca,
      'data_nascimento': dataNascimento,
      'status': status,
    };
  }

  /// Cria um objeto Animal a partir do JSON recebido da API.
  factory Animal.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim();
    if (rawId == null || rawId.isEmpty) {
      throw const FormatException(
        'Campo obrigatório "id" ausente ou vazio no JSON de Animal.',
      );
    }

    final rawStatus = json['status']?.toString().trim();

    return Animal(
      id: rawId,
      brinco: (json['brinco'] ?? '').toString(),
      nome: json['nome']?.toString(),
      sexo: (json['sexo'] ?? '').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      raca: (json['raca'] ?? '').toString(),
      dataNascimento: json['data_nascimento']?.toString(),
      status: (rawStatus != null && rawStatus.isNotEmpty) ? rawStatus : 'ATIVO',
    );
  }
}