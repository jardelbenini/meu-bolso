import 'package:flutter_test/flutter_test.dart';

import 'package:meu_bolso/models/categoria.dart';
import 'package:meu_bolso/models/filtro_transacoes.dart';
import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/models/transacao.dart';

void main() {
  const alimentacao = Categoria(
    id: 'alimentacao',
    nome: 'Alimentação',
    tipo: TipoTransacao.despesa,
    icone: 'restaurante',
    cor: 0,
  );
  final categorias = {alimentacao.id: alimentacao};

  final transacoes = [
    Transacao(
      id: '1',
      descricao: 'Almoço',
      valor: 30,
      data: DateTime(2026, 12, 5),
      tipo: TipoTransacao.despesa,
      categoriaId: 'alimentacao',
    ),
    Transacao(
      id: '2',
      descricao: 'Salário',
      valor: 3000,
      data: DateTime(2026, 12, 1),
      tipo: TipoTransacao.receita,
      categoriaId: 'salario',
    ),
    Transacao(
      id: '3',
      descricao: 'Jantar',
      valor: 80,
      data: DateTime(2026, 11, 20),
      tipo: TipoTransacao.despesa,
      categoriaId: 'alimentacao',
      observacao: 'aniversário',
    ),
  ];

  List<String> ids(FiltroTransacoes f) =>
      f.aplicar(transacoes, categorias).map((t) => t.id).toList();

  test('sem filtros retorna tudo, mais recentes primeiro', () {
    expect(ids(const FiltroTransacoes()), ['1', '2', '3']);
  });

  test('busca ignora maiúsculas e acentos e procura na categoria', () {
    expect(ids(const FiltroTransacoes(texto: 'ALMOCO')), ['1']);
    expect(ids(const FiltroTransacoes(texto: 'alimentacao')), ['1', '3']);
    expect(ids(const FiltroTransacoes(texto: 'aniversario')), ['3']);
  });

  test('filtra por tipo e por mês', () {
    expect(ids(const FiltroTransacoes(tipo: TipoTransacao.receita)), ['2']);
    expect(ids(FiltroTransacoes(mes: DateTime(2026, 11))), ['3']);
  });

  test('ordena por maior valor', () {
    const filtro = FiltroTransacoes(ordenacao: OrdenacaoTransacoes.maiorValor);
    expect(ids(filtro), ['2', '3', '1']);
  });

  test('copyWith consegue limpar um filtro', () {
    const filtro = FiltroTransacoes(tipo: TipoTransacao.despesa);
    expect(filtro.copyWith(tipo: () => null).tipo, isNull);
    expect(filtro.copyWith(texto: 'x').tipo, TipoTransacao.despesa);
  });
}
