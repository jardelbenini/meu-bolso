import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/main.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('abas funcionam em largura de celular sem overflow', (
    tester,
  ) async {
    // 360x740: tamanho comum de celular. Um overflow faria o teste falhar.
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();

    expect(find.text('Saldo do mês'), findsOneWidget);
    expect(
      find.text(
        'Nenhum lançamento neste mês.\nToque em "Lançar" para registrar.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Transações'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma transação cadastrada.'), findsOneWidget);

    await tester.tap(find.text('Categorias').last);
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);
  });
  testWidgets('dashboard e lista com dados, sem overflow', (tester) async {
    final hoje = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'transacoes': jsonEncode([
        {
          'id': '1',
          'descricao': 'Salário do mês com uma descrição bem comprida',
          'valor': 1234567.89,
          'data': hoje.toIso8601String(),
          'tipo': 'receita',
          'categoriaId': 'salario',
        },
        {
          'id': '2',
          'descricao': 'Mercado',
          'valor': 250.5,
          'data': hoje.toIso8601String(),
          'tipo': 'despesa',
          'categoriaId': 'mercado',
        },
      ]),
    });
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();
    expect(find.text('Mercado'), findsOneWidget);

    await tester.tap(find.text('Transações'));
    await tester.pumpAndSettle();
    expect(find.text('2 transação(ões)'), findsOneWidget);

    await tester.tap(find.text('Gráficos').last);
    await tester.pumpAndSettle();
    expect(find.text('Despesas por categoria'), findsOneWidget);
    // Legenda da pizza com a única categoria de despesa do mês.
    expect(find.text('Mercado'), findsOneWidget);
    expect(find.text('100,0%'), findsOneWidget);

    // Tocar na legenda destaca a categoria no centro da rosca.
    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();
    expect(find.text('Total'), findsNothing);
  });

  testWidgets('aba de gráficos sem lançamentos mostra mensagens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gráficos'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma despesa neste mês.'), findsOneWidget);
    expect(find.text('Nenhum lançamento neste período.'), findsOneWidget);
  });
}
