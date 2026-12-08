import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/screens/transacao_form_screen.dart';
import 'package:meu_bolso/utils/formatadores.dart';
import 'package:meu_bolso/utils/validadores.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Formatadores.textoParaValor', () {
    test('aceita formatos brasileiro e simples', () {
      expect(Formatadores.textoParaValor('50'), 50);
      expect(Formatadores.textoParaValor('50,5'), 50.5);
      expect(Formatadores.textoParaValor('1.234,56'), 1234.56);
      expect(Formatadores.textoParaValor('1234.56'), 1234.56);
      expect(Formatadores.textoParaValor('R\$ 10,00'), 10);
    });

    test('retorna null para texto inválido', () {
      expect(Formatadores.textoParaValor('abc'), isNull);
      expect(Formatadores.textoParaValor(''), isNull);
    });
  });

  test('validador de valor rejeita zero e texto', () {
    expect(Validadores.valor('0'), isNotNull);
    expect(Validadores.valor('abc'), isNotNull);
    expect(Validadores.valor('10,50'), isNull);
  });

  testWidgets('formulário mostra erros ao salvar vazio', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TransacaoFormScreen()));
    await tester.pumpAndSettle(); // espera carregar as categorias

    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe uma descrição.'), findsOneWidget);
    expect(find.text('Informe o valor.'), findsOneWidget);
    expect(find.text('Selecione uma categoria.'), findsOneWidget);
  });
}
