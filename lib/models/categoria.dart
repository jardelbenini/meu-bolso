import 'tipo_transacao.dart';

/// Categoria usada para agrupar transações (ex.: Alimentação, Salário).
class Categoria {
  final String id;
  final String nome;
  final TipoTransacao tipo;

  /// Chave do ícone (ex.: 'restaurante'). Guardamos uma chave em vez do
  /// código do ícone para que o Flutter Web consiga otimizar a fonte de
  /// ícones no build (ícones criados dinamicamente impedem essa otimização).
  final String icone;

  /// Cor no formato ARGB (ex.: 0xFF4CAF50).
  final int cor;

  const Categoria({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.icone,
    required this.cor,
  });

  Categoria copyWith({
    String? id,
    String? nome,
    TipoTransacao? tipo,
    String? icone,
    int? cor,
  }) {
    return Categoria(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      icone: icone ?? this.icone,
      cor: cor ?? this.cor,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'tipo': tipo.name,
      'icone': icone,
      'cor': cor,
    };
  }

  /// Cria a categoria a partir do mapa salvo. Campos ausentes recebem
  /// valores padrão para tolerar dados incompletos.
  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] as String,
      nome: map['nome'] as String? ?? 'Sem nome',
      tipo: TipoTransacao.fromName(map['tipo'] as String?),
      icone: map['icone'] as String? ?? 'outros',
      cor: map['cor'] as int? ?? 0xFF9E9E9E,
    );
  }

  @override
  bool operator ==(Object other) => other is Categoria && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Categoria($nome, ${tipo.name})';
}
