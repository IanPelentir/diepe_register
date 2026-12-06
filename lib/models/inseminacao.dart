class Inseminacao {
  final String id;
  final String brincoVaca;
  final DateTime dataInseminacao;
  final String identificacaoSemen;
  final String statusGestacao;

  Inseminacao({
   required this.id,
   required this.brincoVaca,
   required this.dataInseminacao,
   required this.identificacaoSemen,
   this.statusGestacao = 'Aguardando',
});
}