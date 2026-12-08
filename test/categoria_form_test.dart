import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/screens/categoria_form_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('formulário não salva com nome vazio', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CategoriaFormScreen()));

    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe o nome da categoria.'), findsOneWidget);
  });

  testWidgets('formulário exige pelo menos 2 caracteres', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CategoriaFormScreen()));

    await tester.enterText(find.byType(TextFormField), 'A');
    await tester.ensureVisible(find.text('Salvar'));
    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('O nome deve ter pelo menos 2 caracteres.'), findsOneWidget);
  });
}
