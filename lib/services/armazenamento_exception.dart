/// Erro de acesso aos dados ou de regra de negócio, com uma mensagem
/// pronta para ser exibida ao usuário (ex.: em um SnackBar).
class ArmazenamentoException implements Exception {
  final String mensagem;

  const ArmazenamentoException(this.mensagem);

  @override
  String toString() => mensagem;
}
