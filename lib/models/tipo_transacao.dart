/// Define se um lançamento (ou uma categoria) representa entrada ou saída
/// de dinheiro.
enum TipoTransacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoTransacao(this.rotulo);

  /// Texto exibido na interface.
  final String rotulo;

  /// Converte o valor salvo no armazenamento de volta para o enum.
  /// Valores desconhecidos viram [despesa] para não quebrar dados antigos.
  static TipoTransacao fromName(String? nome) {
    return TipoTransacao.values.firstWhere(
      (tipo) => tipo.name == nome,
      orElse: () => TipoTransacao.despesa,
    );
  }
}
