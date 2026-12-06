class ProducaoLeite {
  final String id;
  final String brincoVaca;
  final DateTime dataOrdenha;
  final String turno; // 'Manha' ou 'Tarde'
  final double quantidadeLitros;

  ProducaoLeite({
    required this.id,
    required this.brincoVaca,
    required this.dataOrdenha,
    required this.turno,
    required this.quantidadeLitros,
  });
}
