import 'transacao.dart';

/// Totais de um mês, calculados a partir da lista de transações.
/// Usado pelo dashboard, pelos gráficos e pelo relatório em PDF.
class ResumoMensal {
  final int ano;
  final int mes;
  final double totalReceitas;
  final double totalDespesas;

  /// Total de despesas por categoria (chave = id da categoria).
  final Map<String, double> despesasPorCategoria;

  const ResumoMensal({
    required this.ano,
    required this.mes,
    required this.totalReceitas,
    required this.totalDespesas,
    required this.despesasPorCategoria,
  });

  double get saldo => totalReceitas - totalDespesas;

  bool get vazio => totalReceitas == 0 && totalDespesas == 0;

  /// Filtra as transações do mês e soma receitas, despesas e despesas por
  /// categoria.
  factory ResumoMensal.calcular(
    List<Transacao> transacoes, {
    required int ano,
    required int mes,
  }) {
    final doMes = transacoes.where((t) => t.pertenceAoMes(ano, mes)).toList();

    final receitas = doMes
        .where((t) => t.isReceita)
        .fold<double>(0, (soma, t) => soma + t.valor);

    final despesas = doMes.where((t) => !t.isReceita);
    final totalDespesas = despesas.fold<double>(0, (soma, t) => soma + t.valor);

    final porCategoria = <String, double>{};
    for (final t in despesas) {
      porCategoria.update(
        t.categoriaId,
        (atual) => atual + t.valor,
        ifAbsent: () => t.valor,
      );
    }

    return ResumoMensal(
      ano: ano,
      mes: mes,
      totalReceitas: receitas,
      totalDespesas: totalDespesas,
      despesasPorCategoria: porCategoria,
    );
  }
}
