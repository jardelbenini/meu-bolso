import 'package:intl/intl.dart';

/// Funções de formatação e conversão usadas em várias telas.
class Formatadores {
  Formatadores._();

  static final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static final _data = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final _mesAno = DateFormat('MMMM yyyy', 'pt_BR');

  /// 1234.5 -> "R$ 1.234,50"
  static String moeda(double valor) => _moeda.format(valor);

  /// DateTime(2026, 12, 8) -> "08/12/2026"
  static String data(DateTime data) => _data.format(data);

  /// DateTime(2026, 12) -> "Dezembro 2026"
  static String mesAno(DateTime data) {
    final texto = _mesAno.format(data);
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// Converte o texto digitado pelo usuário em número.
  /// Aceita os formatos brasileiro e simples: "50", "50,5", "1.234,56",
  /// "1234.56" e "R$ 10,00". Retorna `null` se não for um número válido.
  static double? textoParaValor(String? texto) {
    if (texto == null) return null;
    var limpo = texto.replaceAll('R\$', '').replaceAll(' ', '').trim();
    if (limpo.isEmpty) return null;

    // Com vírgula, ela é o separador decimal e os pontos são de milhar.
    if (limpo.contains(',')) {
      limpo = limpo.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(limpo);
  }

  /// Formata o valor para preencher o campo de edição: 1234.5 -> "1234,50"
  static String valorParaTexto(double valor) =>
      valor.toStringAsFixed(2).replaceAll('.', ',');
}
