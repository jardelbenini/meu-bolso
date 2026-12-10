/// Erro de acesso aos dados ou de regra de negócio, com uma mensagem
/// pronta para ser exibida ao usuário (ex.: em um SnackBar).
class ArmazenamentoException implements Exception {
  final String mensagem;

  /// `true` quando os dados gravados no navegador não puderam ser lidos.
  /// Nesse caso tentar de novo não resolve: a tela oferece apagar os dados
  /// corrompidos (ver `DatabaseService.descartarCorrompidos`).
  final bool dadosCorrompidos;

  const ArmazenamentoException(this.mensagem, {this.dadosCorrompidos = false});

  @override
  String toString() => mensagem;
}
