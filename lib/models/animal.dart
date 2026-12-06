class Animal {
  final String id;
  final String brinco;
  final String? nome;
  final String sexo; // 'M' ou 'F'
  final String categoria; // 'BEZERRO', 'VACA_LACTACAO', 'BOI', etc.
  final String raca;
  final String status; // 'ativo', 'descarte'

  Animal({
    required this.id,
    required this.brinco,
    this.nome,
    required this.sexo,
    required this.categoria,
    required this.raca,
    this.status = 'ATIVO',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brinco': brinco,
      'nome': nome,
      'sexo': sexo,
      'categoria': categoria,
      'raca': raca,
      'status': status,
    };
  }

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'].toString(),
      brinco: json['brinco'],
      nome: json['nome'],
      sexo: json['sexo'],
      categoria: json['categoria'],
      raca: json['raca'],
      status: json['status'] ?? 'ATIVO',
    );
  }
}
