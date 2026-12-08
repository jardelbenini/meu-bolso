import 'formatadores.dart';

/// Validadores dos campos de formulário. Retornam a mensagem de erro ou
/// `null` quando o valor é válido (padrão esperado pelo `validator`).
class Validadores {
  Validadores._();

  static String? descricao(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe uma descrição.';
    if (texto.length < 3) {
      return 'A descrição deve ter pelo menos 3 caracteres.';
    }
    if (texto.length > 60) {
      return 'A descrição deve ter no máximo 60 caracteres.';
    }
    return null;
  }

  static String? valor(String? texto) {
    if (texto == null || texto.trim().isEmpty) return 'Informe o valor.';
    final numero = Formatadores.textoParaValor(texto);
    if (numero == null) return 'Valor inválido. Use o formato 1234,56.';
    if (numero <= 0) return 'O valor deve ser maior que zero.';
    // Limite para evitar erros de digitação (ex.: zeros a mais).
    if (numero > 10000000) {
      return 'Valor muito alto. Confira o que foi digitado.';
    }
    return null;
  }

  static String? obrigatorio(Object? valor, String mensagem) {
    if (valor == null) return mensagem;
    if (valor is String && valor.trim().isEmpty) return mensagem;
    return null;
  }
}
