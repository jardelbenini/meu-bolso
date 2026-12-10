import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import 'categoria_service.dart';
import 'database_service.dart';
import 'transacao_service.dart';

/// Lançamentos de exemplo para demonstrar e testar o app sem precisar
/// digitar tudo: cerca de 6 meses de receitas e despesas variadas, com
/// dados suficientes para os gráficos, filtros e o relatório em PDF.
///
/// Os exemplos têm id começando com "exemplo-", então podem ser removidos
/// depois sem afetar os lançamentos do usuário.
class DadosExemploService {
  static const prefixoId = 'exemplo-';

  final DatabaseService _db;
  final TransacaoService _transacoes;
  final CategoriaService _categorias;

  DadosExemploService({DatabaseService? db})
    : _db = db ?? DatabaseService.instance,
      _transacoes = TransacaoService(db: db),
      _categorias = CategoriaService(db: db);

  /// Insere os exemplos dos [meses] últimos meses até [hoje] (inclusive).
  /// Carregar de novo substitui os exemplos anteriores em vez de duplicar.
  /// Retorna quantos lançamentos foram inseridos.
  Future<int> carregar({DateTime? hoje, int meses = 6}) async {
    final referencia = hoje ?? DateTime.now();
    final categorias = await _categorias.listar();
    final tipoPorCategoria = {for (final c in categorias) c.id: c.tipo};

    final exemplos = gerar(referencia, meses: meses)
        // Ignora exemplos cuja categoria padrão o usuário excluiu ou cujo
        // tipo foi alterado, para não gravar lançamentos inválidos.
        .where((t) => tipoPorCategoria[t.categoriaId] == t.tipo)
        .toList();

    final atuais = await _transacoes.listar();
    final doUsuario = atuais.where((t) => !t.id.startsWith(prefixoId));
    await _gravar([...doUsuario, ...exemplos]);
    return exemplos.length;
  }

  /// Remove só os lançamentos de exemplo. Retorna quantos foram removidos.
  Future<int> remover() async {
    final atuais = await _transacoes.listar();
    final doUsuario = atuais.where((t) => !t.id.startsWith(prefixoId)).toList();
    await _gravar(doUsuario);
    return atuais.length - doUsuario.length;
  }

  Future<void> _gravar(List<Transacao> transacoes) {
    // Gravação direta, em lote: salvar um por um faria uma leitura e uma
    // escrita completas para cada lançamento.
    return _db.salvarLista(
      DatabaseService.chaveTransacoes,
      transacoes.map((t) => t.toMap()).toList(),
    );
  }

  /// Monta a lista de exemplos (sem gravar). Os valores variam de um mês
  /// para outro, mas são sempre os mesmos para a mesma data, o que deixa
  /// os testes previsíveis. Datas depois de [hoje] não entram.
  static List<Transacao> gerar(DateTime hoje, {int meses = 6}) {
    final lista = <Transacao>[];

    for (var i = meses - 1; i >= 0; i--) {
      final mes = DateTime(hoje.year, hoje.month - i);
      // Fator entre 0,9 e 1,1 que muda conforme o mês.
      double variar(double valor, int semente) {
        final passo = (mes.month * 7 + semente * 3) % 5 - 2;
        final resultado = valor * (1 + passo * 0.05);
        return (resultado * 100).roundToDouble() / 100;
      }

      void add(
        int dia,
        String descricao,
        double valor,
        String categoriaId,
        TipoTransacao tipo, {
        String? observacao,
      }) {
        final data = DateTime(mes.year, mes.month, dia);
        if (data.isAfter(hoje)) return;
        final aaaamm = '${mes.year}${mes.month.toString().padLeft(2, '0')}';
        lista.add(
          Transacao(
            id: '$prefixoId$aaaamm-${lista.length}',
            descricao: descricao,
            valor: valor,
            data: data,
            tipo: tipo,
            categoriaId: categoriaId,
            observacao: observacao,
          ),
        );
      }

      const r = TipoTransacao.receita;
      const d = TipoTransacao.despesa;

      // Receitas
      add(5, 'Salário', 4500, 'salario', r);
      if (mes.month.isOdd) {
        add(
          15,
          'Projeto de site',
          variar(1200, 1),
          'freelance',
          r,
          observacao: 'Cliente: padaria do bairro',
        );
      }
      add(28, 'Rendimento da poupança', variar(85, 2), 'investimentos', r);

      // Moradia
      add(10, 'Aluguel', 1350, 'moradia', d);
      add(12, 'Conta de luz', variar(180, 3), 'moradia', d);
      add(8, 'Internet', 99.90, 'moradia', d);

      // Mercado e alimentação
      add(3, 'Compra do mês', variar(620, 4), 'mercado', d);
      add(14, 'Hortifrúti', variar(95, 5), 'mercado', d);
      add(24, 'Reposição', variar(210, 6), 'mercado', d);
      add(9, 'Almoço no restaurante', variar(48, 7), 'alimentacao', d);
      add(21, 'Pizza delivery', variar(72, 8), 'alimentacao', d);

      // Transporte
      add(6, 'Combustível', variar(260, 9), 'transporte', d);
      add(18, 'Corrida de aplicativo', variar(32, 10), 'transporte', d);

      // Saúde, educação e lazer
      add(7, 'Curso de inglês', 199, 'educacao', d);
      add(20, 'Streaming', 39.90, 'lazer', d);
      if (mes.month % 3 == 0) {
        add(
          16,
          'Farmácia',
          variar(85, 11),
          'saude',
          d,
          observacao: 'Remédios e vitaminas',
        );
      }
      if (mes.month % 2 == 0) {
        add(26, 'Cinema', variar(70, 12), 'lazer', d);
      }

      // Um mês com gasto alto, para mostrar o saldo negativo.
      if (i == 2) {
        add(
          17,
          'Notebook novo',
          3899,
          'educacao',
          d,
          observacao: 'Para os estudos da faculdade',
        );
        add(19, 'Presente de aniversário', 180, 'outros', d);
      }
    }

    return lista;
  }
}
