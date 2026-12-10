import 'armazenamento_exception.dart';
import 'categoria_service.dart';
import 'database_service.dart';
import 'transacao_service.dart';

/// Recupera o app quando os dados salvos no navegador ficam corrompidos
/// (ex.: alterados à mão no localStorage). Sem isso, toda tela mostraria
/// erro para sempre, porque tentar de novo lê os mesmos dados ruins.
class RecuperacaoService {
  final DatabaseService _db;

  RecuperacaoService({DatabaseService? db})
    : _db = db ?? DatabaseService.instance;

  /// Tenta ler cada coleção e descarta apenas a que estiver corrompida
  /// (o conteúdo vai para uma chave de backup). Se as categorias forem
  /// descartadas, as categorias padrão são recriadas na próxima leitura.
  /// Retorna os nomes das coleções descartadas.
  Future<List<String>> descartarCorrompidos() async {
    final descartadas = <String>[];

    Future<void> verificar(
      String chave,
      String nome,
      Future<void> Function() ler,
    ) async {
      try {
        await ler();
      } on ArmazenamentoException catch (e) {
        if (!e.dadosCorrompidos) rethrow;
        await _db.descartar(chave);
        descartadas.add(nome);
      }
    }

    await verificar(
      DatabaseService.chaveCategorias,
      'categorias',
      () => CategoriaService(db: _db).listar(),
    );
    await verificar(
      DatabaseService.chaveTransacoes,
      'transações',
      () => TransacaoService(db: _db).listar(),
    );
    return descartadas;
  }
}
