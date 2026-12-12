/// Camada Model: representa a entidade Animal e sabe se converter de/para JSON.
class Animal {
  // ==========================================================
  // BLOCO 1: ATRIBUTOS (DADOS DO ANIMAL)
  // ==========================================================
  final String id;
  final String brinco;
  final String? nome;
  final String sexo; // 'M' ou 'F'
  final String categoria; // 'BEZERRO', 'VACA_LACTACAO', 'BOI', etc.
  final String raca;
  final String? dataNascimento;
  final String status; // 'ATIVO', 'DESCARTE', etc.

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
      'categoria': categoria,
      'raca': raca,
      'sexo': sexo,
      'data_nascimento': dataNascimento,
      'status': status,
    };
  }

  /// Cria um objeto Animal a partir do JSON recebido da API.
  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: (json['id'] ?? '').toString(),
      brinco: (json['brinco'] ?? '').toString(),
      nome: json['nome']?.toString(),
      sexo: (json['sexo'] ?? '-').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      raca: (json['raca'] ?? '').toString(),
      dataNascimento:
          (json['data_nascimento'] ?? json['DataNascimento'])?.toString(),
      status: (json['status'] ?? 'ATIVO').toString(),
    );
  }
}