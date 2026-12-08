import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meu_bolso/models/tipo_transacao.dart';
import 'package:meu_bolso/models/transacao.dart';
import 'package:meu_bolso/services/armazenamento_exception.dart';
import 'package:meu_bolso/services/transacao_service.dart';

void main() {
  late TransacaoService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = TransacaoService();
  });

  Transacao nova({
    String descricao = 'Compra',
    double valor = 100,
    TipoTransacao tipo = TipoTransacao.despesa,
    String categoriaId = 'mercado',
    DateTime? data,
  }) {
    return Transacao(
      id: '',
      descricao: descricao,
      valor: valor,
      data: data ?? DateTime(2026, 12, 7),
      tipo: tipo,
      categoriaId: categoriaId,
    );
  }

  test('cria, consulta, edita e exclui uma transação', () async {
    final criada = await service.salvar(nova());
    expect(criada.id, isNotEmpty);

    await service.salvar(criada.copyWith(valor: 150));
    expect((await service.buscarPorId(criada.id))?.valor, 150);

    await service.excluir(criada.id);
    expect(await service.listar(), isEmpty);
  });

  test('lista da mais recente para a mais antiga', () async {
    await service.salvar(nova(descricao: 'Antiga', data: DateTime(2026, 1, 1)));
    await service.salvar(nova(descricao: 'Recente', data: DateTime(2026, 12, 1)));

    final lista = await service.listar();
    expect(lista.first.descricao, 'Recente');
  });

  test('rejeita valor zero', () {
    expect(() => service.salvar(nova(valor: 0)), throwsA(isA<ArmazenamentoException>()));
  });

  test('rejeita categoria de tipo diferente', () {
    expect(
      () => service.salvar(nova(tipo: TipoTransacao.receita, categoriaId: 'mercado')),
      throwsA(isA<ArmazenamentoException>()),
    );
  });

  test('resumo do mês soma receitas e despesas', () async {
    await service.salvar(nova(tipo: TipoTransacao.receita, categoriaId: 'salario', valor: 3000));
    await service.salvar(nova(valor: 400));

    final resumo = await service.resumoDoMes(2026, 12);
    expect(resumo.saldo, 2600);
  });
}
