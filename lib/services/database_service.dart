import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'armazenamento_exception.dart';

/// Acesso de baixo nível ao armazenamento local.
///
/// Usamos o shared_preferences porque o app roda no Flutter Web, onde ele
/// grava no localStorage do navegador (o sqflite não funciona na Web).
/// Cada coleção (categorias, transações) é salva como uma lista JSON em
/// uma chave própria. Os serviços de cada modelo usam esta classe e não
/// precisam saber como os dados são gravados.
class DatabaseService {
  static const chaveCategorias = 'categorias';
  static const chaveTransacoes = 'transacoes';

  // Uma única instância para todo o app (singleton simples).
  static final DatabaseService instance = DatabaseService._();
  DatabaseService._();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// Indica se a chave já foi gravada alguma vez. Serve para diferenciar
  /// "primeira execução" de "o usuário apagou tudo".
  Future<bool> existe(String chave) async {
    final prefs = await _prefs;
    return prefs.containsKey(chave);
  }

  /// Lê a lista salva na [chave]. Retorna lista vazia se nada foi salvo.
  Future<List<Map<String, dynamic>>> lerLista(String chave) async {
    final prefs = await _prefs;
    final texto = prefs.getString(chave);
    if (texto == null || texto.isEmpty) return [];

    try {
      final dados = jsonDecode(texto) as List<dynamic>;
      // Converte tudo aqui (e não de forma preguiçosa com `cast`) para que
      // um item inválido seja detectado dentro deste try.
      return [for (final item in dados) Map<String, dynamic>.from(item as Map)];
    } on FormatException {
      throw const ArmazenamentoException(
        'Os dados salvos estão corrompidos e não puderam ser lidos.',
        dadosCorrompidos: true,
      );
    } on TypeError {
      throw const ArmazenamentoException(
        'Os dados salvos estão em um formato inesperado.',
        dadosCorrompidos: true,
      );
    }
  }

  /// Lê a lista da [chave] e converte cada item com [fromMap]
  /// (ex.: `Transacao.fromMap`). Um registro sem os campos obrigatórios
  /// vira uma [ArmazenamentoException] em vez de um erro genérico.
  Future<List<T>> lerObjetos<T>(
    String chave,
    T Function(Map<String, dynamic>) fromMap,
  ) async {
    final mapas = await lerLista(chave);
    try {
      return mapas.map(fromMap).toList();
    } on TypeError {
      throw const ArmazenamentoException(
        'Há registros incompletos nos dados salvos.',
        dadosCorrompidos: true,
      );
    }
  }

  /// Apaga os dados da [chave] para o app voltar a funcionar quando eles
  /// estão corrompidos. O conteúdo original não é perdido: fica guardado em
  /// a chave de backup (ex.: "transacoes_backup") para uma eventual análise.
  Future<void> descartar(String chave) async {
    final prefs = await _prefs;
    final texto = prefs.getString(chave);
    if (texto != null) await prefs.setString('${chave}_backup', texto);
    await prefs.remove(chave);
  }

  /// Substitui a lista salva na [chave] pelos [itens] informados.
  Future<void> salvarLista(String chave, List<Map<String, dynamic>> itens) async {
    final prefs = await _prefs;
    final sucesso = await prefs.setString(chave, jsonEncode(itens));
    if (!sucesso) {
      throw const ArmazenamentoException('Não foi possível salvar os dados.');
    }
  }

  /// Gera um identificador único baseado no horário atual.
  String gerarId() => DateTime.now().microsecondsSinceEpoch.toString();
}
