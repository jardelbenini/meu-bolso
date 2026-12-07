import 'package:flutter_test/flutter_test.dart';

import 'package:meu_bolso/models/categoria.dart';
import 'package:meu_bolso/models/resumo_mensal.dart';
import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/models/transacao.dart';

void main() {
  Transacao criar(String id, double valor, TipoTransacao tipo, DateTime data,
      {String categoriaId = 'cat1'}) {
    return Transacao(
      id: id,
      descricao: 'Teste $id',
      valor: valor,
      data: data,
      tipo: tipo,
      categoriaId: categoriaId,
    );
  }

  test('Transacao converte para mapa e volta sem perder dados', () {
    final original = criar('1', 50.5, TipoTransacao.despesa, DateTime(2026, 12, 6));
    final copia = Transacao.fromMap(original.toMap());

    expect(copia.id, original.id);
    expect(copia.valor, 50.5);
    expect(copia.data, original.data);
    expect(copia.tipo, TipoTransacao.despesa);
    expect(copia.observacao, isNull);
  });

  test('Categoria tolera campos ausentes', () {
    final categoria = Categoria.fromMap({'id': 'x'});
    expect(categoria.nome, 'Sem nome');
    expect(categoria.tipo, TipoTransacao.despesa);
  });

  test('ResumoMensal soma apenas o mês pedido', () {
    final lista = [
      criar('1', 3000, TipoTransacao.receita, DateTime(2026, 12, 1)),
      criar('2', 200, TipoTransacao.despesa, DateTime(2026, 12, 2), categoriaId: 'mercado'),
      criar('3', 100, TipoTransacao.despesa, DateTime(2026, 12, 3), categoriaId: 'mercado'),
      criar('4', 999, TipoTransacao.despesa, DateTime(2026, 11, 30)),
    ];

    final resumo = ResumoMensal.calcular(lista, ano: 2026, mes: 12);

    expect(resumo.totalReceitas, 3000);
    expect(resumo.totalDespesas, 300);
    expect(resumo.saldo, 2700);
    expect(resumo.despesasPorCategoria['mercado'], 300);
  });
}
