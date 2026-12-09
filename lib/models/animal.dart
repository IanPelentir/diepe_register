class Animal {
  final String id;
  final String brinco;
  final String? nome;
  final String sexo; // 'M' ou 'F'
  final String categoria; // 'BEZERRO', 'VACA_LACTACAO', 'BOI', etc.
  final String raca;
  final String? dataNascimento;
  final String status; // 'ativo', 'descarte'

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

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: (json['id'] ?? '').toString(),
      brinco: (json['brinco'] ?? '').toString(),
      nome: json['nome']?.toString(),
      sexo: (json['sexo'] ?? '-').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      raca: (json['raca'] ?? '').toString(),
      dataNascimento: (json['data_nascimento'] ?? json['DataNascimento'])?.toString(),
      status: (json['status'] ?? 'ATIVO').toString(),
    );
  }
}