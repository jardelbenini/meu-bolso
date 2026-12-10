import 'package:flutter_test/flutter_test.dart';

import 'package:meu_bolso/models/categoria.dart';
import 'package:meu_bolso/models/resumo_mensal.dart';
import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/models/transacao.dart';
import 'package:meu_bolso/utils/dados_graficos.dart';

Transacao _t(
  String id,
  double valor,
  DateTime data, {
  TipoTransacao tipo = TipoTransacao.despesa,
  String categoriaId = 'mercado',
}) {
  return Transacao(
    id: id,
    descricao: id,
    valor: valor,
    data: data,
    tipo: tipo,
    categoriaId: categoriaId,
  );
}

Categoria _c(String id, int cor) => Categoria(
  id: id,
  nome: 'Cat $id',
  tipo: TipoTransacao.despesa,
  icone: 'outros',
  cor: cor,
);

void main() {
  group('ultimosMeses', () {
    test('retorna os meses em ordem e atravessa a virada de ano', () {
      final transacoes = [
        _t('a', 100, DateTime(2026, 11, 5)),
        _t('b', 300, DateTime(2027, 1, 10), tipo: TipoTransacao.receita),
        _t('fora', 999, DateTime(2026, 6, 1)),
      ];

      final meses = DadosGraficos.ultimosMeses(
        transacoes,
        mesFinal: DateTime(2027, 2),
        quantidade: 4,
      );

      expect(meses.map((r) => '${r.mes}/${r.ano}'), [
        '11/2026',
        '12/2026',
        '1/2027',
        '2/2027',
      ]);
      expect(meses[0].totalDespesas, 100);
      expect(meses[2].totalReceitas, 300);
      expect(meses[3].vazio, isTrue);
    });
  });

  group('fatiasDespesas', () {
    test('sem despesas não gera fatias', () {
      final resumo = ResumoMensal.calcular(
        [_t('r', 50, DateTime(2026, 12, 1), tipo: TipoTransacao.receita)],
        ano: 2026,
        mes: 12,
      );
      expect(DadosGraficos.fatiasDespesas(resumo, {}), isEmpty);
    });

    test('ordena da maior para a menor e calcula o percentual', () {
      final data = DateTime(2026, 12, 1);
      final resumo = ResumoMensal.calcular(
        [
          _t('1', 25, data, categoriaId: 'a'),
          _t('2', 75, data, categoriaId: 'b'),
        ],
        ano: 2026,
        mes: 12,
      );

      final fatias = DadosGraficos.fatiasDespesas(resumo, {
        'a': _c('a', 0xFF111111),
        'b': _c('b', 0xFF222222),
      });

      expect(fatias.map((f) => f.nome), ['Cat b', 'Cat a']);
      expect(fatias.first.percentual, closeTo(0.75, 0.0001));
      expect(fatias.first.cor, 0xFF222222);
    });

    test('agrupa as menores em "Demais" quando passa do máximo', () {
      final data = DateTime(2026, 12, 1);
      final resumo = ResumoMensal.calcular(
        [
          for (var i = 1; i <= 5; i++)
            _t('$i', i * 10.0, data, categoriaId: 'c$i'),
        ],
        ano: 2026,
        mes: 12,
      );

      final fatias = DadosGraficos.fatiasDespesas(resumo, {}, maximoFatias: 3);

      expect(fatias.length, 3);
      expect(fatias.map((f) => f.valor), [50, 40, 60]);
      expect(fatias.last.nome, 'Demais');
      expect(fatias.last.cor, DadosGraficos.corNeutra);
      // Categoria inexistente aparece como "Sem categoria".
      expect(fatias.first.nome, 'Sem categoria');
    });
  });
}
