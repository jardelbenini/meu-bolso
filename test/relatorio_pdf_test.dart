import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/models/transacao.dart';
import 'package:meu_bolso/services/categoria_service.dart';
import 'package:meu_bolso/services/relatorio_pdf_service.dart';
import 'package:meu_bolso/utils/formatadores.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  final servico = RelatorioPdfService();
  final categorias = {
    for (final c in CategoriaService.categoriasPadrao) c.id: c,
  };

  /// Todo PDF começa com o cabeçalho "%PDF-".
  void expectPdfValido(List<int> bytes) {
    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
  }

  test('gera o PDF de um mês com receitas e despesas', () async {
    final transacoes = [
      Transacao(
        id: '1',
        descricao: 'Salário de dezembro',
        valor: 5000,
        data: DateTime(2026, 12, 5),
        tipo: TipoTransacao.receita,
        categoriaId: 'salario',
      ),
      Transacao(
        id: '2',
        descricao: 'Pão, açúcar e café',
        valor: 87.35,
        data: DateTime(2026, 12, 7),
        tipo: TipoTransacao.despesa,
        categoriaId: 'mercado',
      ),
      Transacao(
        id: '3',
        descricao: 'Categoria excluída',
        valor: 20,
        data: DateTime(2026, 12, 8),
        tipo: TipoTransacao.despesa,
        categoriaId: 'nao-existe',
      ),
    ];

    final bytes = await servico.gerar(
      mes: DateTime(2026, 12),
      transacoes: transacoes,
      categoriasPorId: categorias,
      geradoEm: DateTime(2026, 12, 9, 10, 30),
    );

    expectPdfValido(bytes);
  });

  test('gera o PDF de um mês sem lançamentos', () async {
    final bytes = await servico.gerar(
      mes: DateTime(2026, 1),
      transacoes: const [],
      categoriasPorId: categorias,
    );
    expectPdfValido(bytes);
  });

  test('relatório com muitos lançamentos ocupa mais de uma página', () async {
    final transacoes = [
      for (var i = 0; i < 120; i++)
        Transacao(
          id: '$i',
          descricao: 'Compra $i',
          valor: 10.0 + i,
          data: DateTime(2026, 12, 1 + i % 28),
          tipo: TipoTransacao.despesa,
          categoriaId: 'alimentacao',
        ),
    ];

    final bytes = await servico.gerar(
      mes: DateTime(2026, 12),
      transacoes: transacoes,
      categoriasPorId: categorias,
    );

    expectPdfValido(bytes);
    // Cada página do PDF tem um objeto "/Type /Page".
    final paginas = RegExp(
      r'/Type\s*/Page\b',
    ).allMatches(latin1.decode(bytes)).length;
    expect(paginas, greaterThan(1));
  });

  test('nome do arquivo usa ano e mês', () {
    expect(
      RelatorioPdfService.nomeArquivo(DateTime(2026, 3)),
      'meu-bolso-2026-03.pdf',
    );
  });

  test('despesas saem com sinal negativo (usado para pintar de vermelho)', () {
    expect(Formatadores.moeda(-10).startsWith('-'), isTrue);
    expect(Formatadores.moeda(10).startsWith('-'), isFalse);
  });
}
