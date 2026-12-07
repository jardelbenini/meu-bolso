import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/models/categoria.dart';
import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/services/armazenamento_exception.dart';
import 'package:meu_bolso/services/categoria_service.dart';

void main() {
  late CategoriaService service;

  setUp(() {
    // Armazenamento falso em memória, zerado a cada teste.
    SharedPreferences.setMockInitialValues({});
    service = CategoriaService();
  });

  Categoria nova(String nome, TipoTransacao tipo) =>
      Categoria(id: '', nome: nome, tipo: tipo, icone: 'outros', cor: 0xFF000000);

  test('primeira execução cria as categorias padrão', () async {
    final lista = await service.listar();
    expect(lista.length, CategoriaService.categoriasPadrao.length);
  });

  test('filtra por tipo', () async {
    final receitas = await service.listar(tipo: TipoTransacao.receita);
    expect(receitas.every((c) => c.tipo == TipoTransacao.receita), isTrue);
  });

  test('cria, edita e exclui uma categoria', () async {
    final criada = await service.salvar(nova('Pets', TipoTransacao.despesa));
    expect(criada.id, isNotEmpty);

    await service.salvar(criada.copyWith(nome: 'Animais'));
    expect((await service.buscarPorId(criada.id))?.nome, 'Animais');

    await service.excluir(criada.id);
    expect(await service.buscarPorId(criada.id), isNull);
  });

  test('não permite nome duplicado no mesmo tipo', () async {
    expect(
      () => service.salvar(nova('mercado', TipoTransacao.despesa)),
      throwsA(isA<ArmazenamentoException>()),
    );
  });

  test('não exclui categoria em uso', () async {
    SharedPreferences.setMockInitialValues({
      'transacoes': jsonEncode([
        {'id': '1', 'categoriaId': 'mercado', 'valor': 10, 'tipo': 'despesa'},
      ]),
    });
    service = CategoriaService();

    expect(() => service.excluir('mercado'), throwsA(isA<ArmazenamentoException>()));
  });
}
