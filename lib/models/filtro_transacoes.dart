import 'categoria.dart';
import 'tipo_transacao.dart';
import 'transacao.dart';

/// Critérios de ordenação da lista de transações.
enum OrdenacaoTransacoes {
  maisRecentes('Mais recentes'),
  maisAntigas('Mais antigas'),
  maiorValor('Maior valor'),
  menorValor('Menor valor'),
  descricao('Descrição (A-Z)');

  const OrdenacaoTransacoes(this.rotulo);
  final String rotulo;
}

/// Agrupa os filtros escolhidos na tela de transações e aplica sobre a lista.
///
/// A lógica fica aqui (e não no widget) para a tela só guardar o estado e
/// exibir o resultado. Campos nulos significam "sem filtro".
class FiltroTransacoes {
  final String texto;
  final TipoTransacao? tipo;
  final String? categoriaId;

  /// Mês filtrado (apenas ano e mês são usados). `null` = todos os meses.
  final DateTime? mes;
  final OrdenacaoTransacoes ordenacao;

  const FiltroTransacoes({
    this.texto = '',
    this.tipo,
    this.categoriaId,
    this.mes,
    this.ordenacao = OrdenacaoTransacoes.maisRecentes,
  });

  /// Indica se algum filtro (além da ordenação) está ativo.
  bool get ativo =>
      texto.trim().isNotEmpty ||
      tipo != null ||
      categoriaId != null ||
      mes != null;

  // copyWith com funções para permitir limpar um campo (voltar a null),
  // o que não seria possível com parâmetros opcionais comuns.
  FiltroTransacoes copyWith({
    String? texto,
    TipoTransacao? Function()? tipo,
    String? Function()? categoriaId,
    DateTime? Function()? mes,
    OrdenacaoTransacoes? ordenacao,
  }) {
    return FiltroTransacoes(
      texto: texto ?? this.texto,
      tipo: tipo != null ? tipo() : this.tipo,
      categoriaId: categoriaId != null ? categoriaId() : this.categoriaId,
      mes: mes != null ? mes() : this.mes,
      ordenacao: ordenacao ?? this.ordenacao,
    );
  }

  /// Retorna uma nova lista com as transações que atendem aos filtros,
  /// já ordenada. A lista original não é alterada.
  List<Transacao> aplicar(
    List<Transacao> transacoes,
    Map<String, Categoria> categoriasPorId,
  ) {
    final busca = _normalizar(texto.trim());

    final resultado = transacoes.where((t) {
      if (tipo != null && t.tipo != tipo) return false;
      if (categoriaId != null && t.categoriaId != categoriaId) return false;
      if (mes != null && !t.pertenceAoMes(mes!.year, mes!.month)) return false;
      if (busca.isEmpty) return true;

      // A busca procura na descrição, na observação e no nome da categoria.
      final campos = [
        t.descricao,
        t.observacao ?? '',
        categoriasPorId[t.categoriaId]?.nome ?? '',
      ];
      return campos.any((campo) => _normalizar(campo).contains(busca));
    }).toList();

    resultado.sort(_comparador);
    return resultado;
  }

  int _comparador(Transacao a, Transacao b) {
    switch (ordenacao) {
      case OrdenacaoTransacoes.maisRecentes:
        return b.data.compareTo(a.data);
      case OrdenacaoTransacoes.maisAntigas:
        return a.data.compareTo(b.data);
      case OrdenacaoTransacoes.maiorValor:
        return b.valor.compareTo(a.valor);
      case OrdenacaoTransacoes.menorValor:
        return a.valor.compareTo(b.valor);
      case OrdenacaoTransacoes.descricao:
        return _normalizar(a.descricao).compareTo(_normalizar(b.descricao));
    }
  }

  static const _acentos = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  /// Minúsculas e sem acentos, para "alimentacao" encontrar "Alimentação".
  static String _normalizar(String texto) {
    final minusculo = texto.toLowerCase();
    final buffer = StringBuffer();
    for (final letra in minusculo.split('')) {
      buffer.write(_acentos[letra] ?? letra);
    }
    return buffer.toString();
  }
}
