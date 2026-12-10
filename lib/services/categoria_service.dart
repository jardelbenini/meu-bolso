import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import 'armazenamento_exception.dart';
import 'database_service.dart';

/// Regras e operações de CRUD das categorias.
class CategoriaService {
  final DatabaseService _db;

  CategoriaService({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  /// Categorias criadas na primeira vez que o app é aberto, para o usuário
  /// já conseguir lançar transações sem configurar nada.
  static const List<Categoria> categoriasPadrao = [
    Categoria(id: 'salario', nome: 'Salário', tipo: TipoTransacao.receita, icone: 'salario', cor: 0xFF2E7D32),
    Categoria(id: 'freelance', nome: 'Freelance', tipo: TipoTransacao.receita, icone: 'trabalho', cor: 0xFF00897B),
    Categoria(id: 'investimentos', nome: 'Investimentos', tipo: TipoTransacao.receita, icone: 'investimento', cor: 0xFF1565C0),
    Categoria(id: 'alimentacao', nome: 'Alimentação', tipo: TipoTransacao.despesa, icone: 'restaurante', cor: 0xFFEF6C00),
    Categoria(id: 'mercado', nome: 'Mercado', tipo: TipoTransacao.despesa, icone: 'mercado', cor: 0xFFF9A825),
    Categoria(id: 'transporte', nome: 'Transporte', tipo: TipoTransacao.despesa, icone: 'transporte', cor: 0xFF6D4C41),
    Categoria(id: 'moradia', nome: 'Moradia', tipo: TipoTransacao.despesa, icone: 'casa', cor: 0xFF5E35B1),
    Categoria(id: 'saude', nome: 'Saúde', tipo: TipoTransacao.despesa, icone: 'saude', cor: 0xFFC62828),
    Categoria(id: 'lazer', nome: 'Lazer', tipo: TipoTransacao.despesa, icone: 'lazer', cor: 0xFFD81B60),
    Categoria(id: 'educacao', nome: 'Educação', tipo: TipoTransacao.despesa, icone: 'educacao', cor: 0xFF3949AB),
    Categoria(id: 'outros', nome: 'Outros', tipo: TipoTransacao.despesa, icone: 'outros', cor: 0xFF757575),
  ];

  /// Lista as categorias em ordem alfabética, opcionalmente só de um [tipo].
  Future<List<Categoria>> listar({TipoTransacao? tipo}) async {
    // Primeira execução: grava as categorias padrão.
    if (!await _db.existe(DatabaseService.chaveCategorias)) {
      await _salvarTodas(categoriasPadrao);
    }

    final todas = await _db.lerObjetos(
      DatabaseService.chaveCategorias,
      Categoria.fromMap,
    );
    final categorias = todas
        .where((c) => tipo == null || c.tipo == tipo)
        .toList();

    categorias.sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
    return categorias;
  }

  /// Busca uma categoria pelo id. Retorna `null` se não existir
  /// (ex.: foi excluída).
  Future<Categoria?> buscarPorId(String id) async {
    final categorias = await listar();
    for (final categoria in categorias) {
      if (categoria.id == id) return categoria;
    }
    return null;
  }

  /// Cria a categoria se ela ainda não tiver id, ou atualiza a existente.
  /// Retorna a categoria salva (com id preenchido).
  Future<Categoria> salvar(Categoria categoria) async {
    final categorias = await listar();
    final nome = categoria.nome.trim();

    // Regra: não pode haver duas categorias com o mesmo nome e tipo.
    final duplicada = categorias.any((c) =>
        c.id != categoria.id &&
        c.tipo == categoria.tipo &&
        c.nome.toLowerCase() == nome.toLowerCase());
    if (duplicada) {
      throw ArmazenamentoException(
        'Já existe uma categoria de ${categoria.tipo.rotulo.toLowerCase()} chamada "$nome".',
      );
    }

    final nova = categoria.id.isEmpty;
    final salva = categoria.copyWith(
      id: nova ? _db.gerarId() : categoria.id,
      nome: nome,
    );

    if (nova) {
      categorias.add(salva);
    } else {
      final indice = categorias.indexWhere((c) => c.id == salva.id);
      if (indice == -1) {
        throw const ArmazenamentoException('Categoria não encontrada.');
      }
      categorias[indice] = salva;
    }

    await _salvarTodas(categorias);
    return salva;
  }

  /// Exclui a categoria. Bloqueia a exclusão se houver transações usando
  /// ela, para não deixar lançamentos sem categoria.
  Future<void> excluir(String id) async {
    final transacoes = await _db.lerLista(DatabaseService.chaveTransacoes);
    final emUso = transacoes.where((t) => t['categoriaId'] == id).length;
    if (emUso > 0) {
      throw ArmazenamentoException(
        'Esta categoria está em uso por $emUso transação(ões). '
        'Altere ou exclua essas transações antes.',
      );
    }

    final categorias = await listar();
    final restantes = categorias.where((c) => c.id != id).toList();
    if (restantes.length == categorias.length) {
      throw const ArmazenamentoException('Categoria não encontrada.');
    }
    await _salvarTodas(restantes);
  }

  Future<void> _salvarTodas(List<Categoria> categorias) {
    return _db.salvarLista(
      DatabaseService.chaveCategorias,
      categorias.map((c) => c.toMap()).toList(),
    );
  }
}
