import '../models/categoria.dart';
import '../models/resumo_mensal.dart';
import '../models/transacao.dart';

/// Uma fatia do gráfico de pizza: quanto foi gasto em uma categoria.
class FatiaCategoria {
  /// `null` quando a fatia agrupa várias categorias pequenas ("Demais")
  /// ou quando a categoria foi excluída.
  final Categoria? categoria;
  final String nome;
  final double valor;

  /// Fração do total de despesas, de 0 a 1.
  final double percentual;

  /// Cor no formato ARGB, igual à da categoria.
  final int cor;

  const FatiaCategoria({
    required this.categoria,
    required this.nome,
    required this.valor,
    required this.percentual,
    required this.cor,
  });
}

/// Prepara os dados dos gráficos a partir das transações. Fica separado
/// dos widgets para poder ser testado sem desenhar nada na tela.
class DadosGraficos {
  DadosGraficos._();

  /// Cor neutra usada para "Demais" e para categorias excluídas.
  static const corNeutra = 0xFF9E9E9E;

  /// Resumos de [quantidade] meses seguidos, terminando em [mesFinal]
  /// (inclusive), do mais antigo para o mais recente.
  static List<ResumoMensal> ultimosMeses(
    List<Transacao> transacoes, {
    required DateTime mesFinal,
    int quantidade = 6,
  }) {
    return List.generate(quantidade, (i) {
      // DateTime ajusta meses negativos (ex.: mês 0 = dezembro anterior).
      final mes = DateTime(
        mesFinal.year,
        mesFinal.month - (quantidade - 1 - i),
      );
      return ResumoMensal.calcular(transacoes, ano: mes.year, mes: mes.month);
    });
  }

  /// Fatias de despesas por categoria, da maior para a menor. Se houver
  /// mais que [maximoFatias] categorias, as menores são somadas em uma
  /// fatia "Demais" para o gráfico continuar legível.
  static List<FatiaCategoria> fatiasDespesas(
    ResumoMensal resumo,
    Map<String, Categoria> categoriasPorId, {
    int maximoFatias = 6,
  }) {
    final total = resumo.totalDespesas;
    if (total <= 0) return [];

    final itens = resumo.despesasPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    FatiaCategoria criar(Categoria? categoria, String nome, double valor) {
      return FatiaCategoria(
        categoria: categoria,
        nome: nome,
        valor: valor,
        percentual: valor / total,
        cor: categoria?.cor ?? corNeutra,
      );
    }

    final fatias = <FatiaCategoria>[];
    final precisaAgrupar = itens.length > maximoFatias;
    // Ao agrupar, uma das posições fica para a fatia "Demais".
    final visiveis = precisaAgrupar ? maximoFatias - 1 : itens.length;

    for (final item in itens.take(visiveis)) {
      final categoria = categoriasPorId[item.key];
      fatias.add(
        criar(categoria, categoria?.nome ?? 'Sem categoria', item.value),
      );
    }

    if (precisaAgrupar) {
      final resto = itens
          .skip(visiveis)
          .fold<double>(0, (soma, item) => soma + item.value);
      fatias.add(criar(null, 'Demais', resto));
    }

    return fatias;
  }
}
