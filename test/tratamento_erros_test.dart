import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/main.dart';
import 'package:meu_bolso/services/armazenamento_exception.dart';
import 'package:meu_bolso/services/categoria_service.dart';
import 'package:meu_bolso/services/database_service.dart';
import 'package:meu_bolso/services/recuperacao_service.dart';
import 'package:meu_bolso/services/transacao_service.dart';
import 'package:meu_bolso/utils/erros.dart';

/// Verifica que [acao] falha com erro de dados corrompidos.
Future<void> expectCorrompido(Future<Object?> Function() acao) async {
  await expectLater(
    acao(),
    throwsA(
      isA<ArmazenamentoException>().having(
        (e) => e.dadosCorrompidos,
        'dadosCorrompidos',
        isTrue,
      ),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('leitura de dados corrompidos', () {
    test('texto que não é JSON', () async {
      SharedPreferences.setMockInitialValues({'transacoes': '{isso não é'});
      await expectCorrompido(() => TransacaoService().listar());
    });

    test('lista com um item que não é objeto', () async {
      SharedPreferences.setMockInitialValues({'transacoes': '[1, 2, 3]'});
      await expectCorrompido(() => TransacaoService().listar());
    });

    test('transação sem o campo obrigatório id', () async {
      SharedPreferences.setMockInitialValues({
        'transacoes': jsonEncode([
          {'descricao': 'Sem id', 'valor': 10},
        ]),
      });
      await expectCorrompido(() => TransacaoService().listar());
    });

    test('erro de regra de negócio não é marcado como corrompido', () async {
      SharedPreferences.setMockInitialValues({});
      try {
        await CategoriaService().excluir('nao-existe');
        fail('deveria lançar exceção');
      } on ArmazenamentoException catch (e) {
        expect(e.dadosCorrompidos, isFalse);
      }
    });
  });

  group('RecuperacaoService', () {
    test('descarta só a coleção corrompida e guarda um backup', () async {
      SharedPreferences.setMockInitialValues({'transacoes': '{corrompido'});
      // Grava as categorias padrão (coleção válida).
      await CategoriaService().listar();

      final descartadas = await RecuperacaoService().descartarCorrompidos();

      expect(descartadas, ['transações']);
      expect(await TransacaoService().listar(), isEmpty);
      expect(
        (await CategoriaService().listar()).length,
        CategoriaService.categoriasPadrao.length,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('transacoes_backup'), '{corrompido');
      expect(prefs.containsKey(DatabaseService.chaveTransacoes), isFalse);
    });

    test('categorias corrompidas voltam para as padrão', () async {
      SharedPreferences.setMockInitialValues({'categorias': '[null]'});

      final descartadas = await RecuperacaoService().descartarCorrompidos();

      expect(descartadas, ['categorias']);
      expect(
        (await CategoriaService().listar()).length,
        CategoriaService.categoriasPadrao.length,
      );
    });

    test('sem dados corrompidos não apaga nada', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await RecuperacaoService().descartarCorrompidos(), isEmpty);
    });
  });

  group('Erros.mensagem', () {
    test('usa a mensagem da ArmazenamentoException', () {
      expect(
        Erros.mensagem(const ArmazenamentoException('Explicação'), 'Padrão'),
        'Explicação',
      );
    });

    test('esconde o texto técnico de outros erros', () {
      expect(Erros.mensagem(StateError('Bad state'), 'Padrão'), 'Padrão');
    });
  });

  testWidgets('app com dados corrompidos oferece apagar e volta a funcionar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'transacoes': '{corrompido'});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();

    expect(
      find.text('Os dados salvos estão corrompidos e não puderam ser lidos.'),
      findsOneWidget,
    );

    // "Tentar novamente" sozinho não resolve: o erro continua.
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Apagar dados corrompidos'), findsOneWidget);

    // Cancelar a confirmação não apaga nada.
    await tester.tap(find.text('Apagar dados corrompidos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Apagar dados corrompidos'), findsOneWidget);

    await tester.tap(find.text('Apagar dados corrompidos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();

    expect(find.text('Saldo do mês'), findsOneWidget);
    expect(find.text('Dados apagados: transações.'), findsOneWidget);
  });

  testWidgets('outras abas também mostram o erro de dados corrompidos', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'transacoes': '[1]'});
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MeuBolsoApp());
    await tester.pumpAndSettle();

    for (final aba in ['Transações', 'Gráficos']) {
      await tester.tap(find.text(aba).last);
      await tester.pumpAndSettle();
      expect(
        find.text('Os dados salvos estão em um formato inesperado.'),
        findsOneWidget,
        reason: 'aba $aba',
      );
      expect(find.text('Apagar dados corrompidos'), findsOneWidget);
    }
  });
}
