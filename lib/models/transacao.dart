import 'tipo_transacao.dart';

/// Um lançamento financeiro: uma receita ou uma despesa.
class Transacao {
  final String id;
  final String descricao;

  /// Valor sempre positivo. O sinal vem de [tipo] (ver [valorComSinal]).
  final double valor;
  final DateTime data;
  final TipoTransacao tipo;
  final String categoriaId;

  /// Campo opcional: nem toda transação tem observação.
  final String? observacao;

  const Transacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.data,
    required this.tipo,
    required this.categoriaId,
    this.observacao,
  });

  bool get isReceita => tipo == TipoTransacao.receita;

  /// Valor positivo para receitas e negativo para despesas, útil para
  /// somar o saldo com um único `fold`.
  double get valorComSinal => isReceita ? valor : -valor;

  /// Verifica se a transação pertence ao mês/ano informado.
  bool pertenceAoMes(int ano, int mes) => data.year == ano && data.month == mes;

  Transacao copyWith({
    String? id,
    String? descricao,
    double? valor,
    DateTime? data,
    TipoTransacao? tipo,
    String? categoriaId,
    String? observacao,
  }) {
    return Transacao(
      id: id ?? this.id,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      tipo: tipo ?? this.tipo,
      categoriaId: categoriaId ?? this.categoriaId,
      observacao: observacao ?? this.observacao,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descricao': descricao,
      'valor': valor,
      // Data em ISO 8601 para salvar como texto no armazenamento local.
      'data': data.toIso8601String(),
      'tipo': tipo.name,
      'categoriaId': categoriaId,
      'observacao': observacao,
    };
  }

  factory Transacao.fromMap(Map<String, dynamic> map) {
    return Transacao(
      id: map['id'] as String,
      descricao: map['descricao'] as String? ?? '',
      // `num` porque o JSON pode trazer int (ex.: 50) ou double (ex.: 50.5).
      valor: (map['valor'] as num? ?? 0).toDouble(),
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      tipo: TipoTransacao.fromName(map['tipo'] as String?),
      categoriaId: map['categoriaId'] as String? ?? '',
      observacao: map['observacao'] as String?,
    );
  }

  @override
  String toString() => 'Transacao($descricao, $valor, ${tipo.name})';
}
