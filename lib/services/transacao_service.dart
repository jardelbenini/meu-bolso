import '../models/resumo_mensal.dart';
import '../models/transacao.dart';
import 'armazenamento_exception.dart';
import 'categoria_service.dart';
import 'database_service.dart';

/// Regras e operações de CRUD das transações (receitas e despesas).
class TransacaoService {
  final DatabaseService _db;
  final CategoriaService _categorias;

  TransacaoService({DatabaseService? db, CategoriaService? categorias})
      : _db = db ?? DatabaseService.instance,
        _categorias = categorias ?? CategoriaService(db: db);

  /// Lista todas as transações, da mais recente para a mais antiga.
  Future<List<Transacao>> listar() async {
    final mapas = await _db.lerLista(DatabaseService.chaveTransacoes);
    final transacoes = mapas.map(Transacao.fromMap).toList();
    transacoes.sort((a, b) => b.data.compareTo(a.data));
    return transacoes;
  }

  /// Busca uma transação pelo id. Retorna `null` se ela não existir mais.
  Future<Transacao?> buscarPorId(String id) async {
    final transacoes = await listar();
    for (final transacao in transacoes) {
      if (transacao.id == id) return transacao;
    }
    return null;
  }

  /// Cria a transação se ela ainda não tiver id, ou atualiza a existente.
  /// Retorna a transação salva (com id preenchido).
  Future<Transacao> salvar(Transacao transacao) async {
    await _validar(transacao);

    final transacoes = await listar();
    final nova = transacao.id.isEmpty;
    final salva = transacao.copyWith(
      id: nova ? _db.gerarId() : transacao.id,
      descricao: transacao.descricao.trim(),
    );

    if (nova) {
      transacoes.add(salva);
    } else {
      final indice = transacoes.indexWhere((t) => t.id == salva.id);
      if (indice == -1) {
        throw const ArmazenamentoException('Transação não encontrada.');
      }
      transacoes[indice] = salva;
    }

    await _salvarTodas(transacoes);
    return salva;
  }

  /// Exclui a transação com o [id] informado.
  Future<void> excluir(String id) async {
    final transacoes = await listar();
    final restantes = transacoes.where((t) => t.id != id).toList();
    if (restantes.length == transacoes.length) {
      throw const ArmazenamentoException('Transação não encontrada.');
    }
    await _salvarTodas(restantes);
  }

  /// Totais do mês informado, usados no dashboard, gráficos e PDF.
  Future<ResumoMensal> resumoDoMes(int ano, int mes) async {
    final transacoes = await listar();
    return ResumoMensal.calcular(transacoes, ano: ano, mes: mes);
  }

  /// Validação no serviço, além da do formulário: garante que nenhum dado
  /// inválido seja gravado, mesmo que a tela deixe passar.
  Future<void> _validar(Transacao transacao) async {
    if (transacao.descricao.trim().isEmpty) {
      throw const ArmazenamentoException('Informe uma descrição.');
    }
    if (transacao.valor <= 0) {
      throw const ArmazenamentoException('O valor deve ser maior que zero.');
    }

    final categoria = await _categorias.buscarPorId(transacao.categoriaId);
    if (categoria == null) {
      throw const ArmazenamentoException('Selecione uma categoria válida.');
    }
    // Uma receita não pode usar categoria de despesa e vice-versa.
    if (categoria.tipo != transacao.tipo) {
      throw ArmazenamentoException(
        'A categoria "${categoria.nome}" é de ${categoria.tipo.rotulo.toLowerCase()}.',
      );
    }
  }

  Future<void> _salvarTodas(List<Transacao> transacoes) {
    return _db.salvarLista(
      DatabaseService.chaveTransacoes,
      transacoes.map((t) => t.toMap()).toList(),
    );
  }
}
