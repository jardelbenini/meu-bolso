import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/main.dart';
import 'package:meu_bolso/models/resumo_mensal.dart';
import 'package:meu_bolso/services/categoria_service.dart';
import 'package:meu_bolso/services/dados_exemplo_service.dart';
import 'package:meu_bolso/services/transacao_service.dart';
import 'package:meu_bolso/utils/validadores.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final hoje = DateTime(2026, 12, 10);

  test('exemplos são válidos e cobrem 6 meses sem datas futuras', () {
    final exemplos = DadosExemploService.gerar(hoje);
    final categorias = {
      for (final c in CategoriaService.categoriasPadrao) c.id: c,
    };

    expect(exemplos.length, greaterThan(60));
    expect(exemplos.map((t) => t.id).toSet().length, exemplos.length);
    expect(exemplos.every((t) => !t.data.isAfter(hoje)), isTrue);
    expect(
      exemplos.map((t) => '${t.data.year}-${t.data.month}').toSet(),
      hasLength(6),
    );
    for (final t in exemplos) {
      // Passam nas mesmas regras do formulário e do serviço.
      expect(Validadores.descricao(t.descricao), isNull, reason: t.descricao);
      expect(t.valor, greaterThan(0));
      expect(categorias[t.categoriaId]?.tipo, t.tipo, reason: t.descricao);
    }
  });

  test('há um mês com saldo negativo e os demais positivos', () {
    final exemplos = DadosExemploService.gerar(hoje);
    final saldos = [
      for (var m = 7; m <= 11; m++)
        ResumoMensal.calcular(exemplos, ano: 2026, mes: m).saldo,
    ];
    expect(saldos.where((s) => s < 0).length, 1);
  });

  test(
    'carregar de novo não duplica e mantém os lançamentos do usuário',
    () async {
      SharedPreferences.setMockInitialValues({
        'transacoes': jsonEncode([
          {
            'id': '1',
            'descricao': 'Lançamento do usuário',
            'valor': 10,
            'data': hoje.toIso8601String(),
            'tipo': 'despesa',
            'categoriaId': 'mercado',
          },
        ]),
      });
      final servico = DadosExemploService();

      final inseridos = await servico.carregar(hoje: hoje);
      await servico.carregar(hoje: hoje);
      expect((await TransacaoService().listar()).length, inseridos + 1);

      final removidos = await servico.remover();
      expect(removidos, inseridos);
      final restantes = await TransacaoService().listar();
      expect(restantes.single.descricao, 'Lançamento do usuário');
    },
  );

  test('ignora exemplos de categorias que o usuário excluiu', () async {
    await CategoriaService().excluir('lazer');
    await DadosExemploService().carregar(hoje: hoje);
    final transacoes = await TransacaoService().listar();
    expect(transacoes.any((t) => t.categoriaId == 'lazer'), isFalse);
    expect(transacoes, isNotEmpty);
  });

  testWidgets('menu do início carrega e remove os exemplos', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mais opções'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Carregar dados de exemplo'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('lançamentos de exemplo inseridos'),
      findsOneWidget,
    );
    expect(find.textContaining('Ver todas'), findsOneWidget);

    // As outras abas com bastante dados, em largura de celular, sem
    // overflow (um overflow faria o teste falhar).
    for (final aba in ['Transações', 'Gráficos', 'Categorias', 'Início']) {
      await tester.tap(find.text(aba).last);
      await tester.pumpAndSettle();
    }
    // Gráficos de um mês anterior (com o gasto alto do notebook).
    await tester.tap(find.text('Gráficos').last);
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Mês anterior'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Início').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mais opções'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover dados de exemplo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nenhum lançamento neste mês.\nToque em "Lançar" para registrar.',
      ),
      findsOneWidget,
    );
  });
}
