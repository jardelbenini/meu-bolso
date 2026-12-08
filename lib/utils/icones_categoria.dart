import 'package:flutter/material.dart';

/// Ícones disponíveis para as categorias. A categoria guarda apenas a chave
/// (texto) e a interface converte para o ícone com [iconeDaCategoria].
/// Usar um mapa constante permite ao Flutter Web otimizar a fonte de ícones.
const Map<String, IconData> iconesCategoria = {
  'salario': Icons.payments,
  'trabalho': Icons.work,
  'investimento': Icons.trending_up,
  'presente': Icons.card_giftcard,
  'restaurante': Icons.restaurant,
  'mercado': Icons.shopping_cart,
  'transporte': Icons.directions_car,
  'casa': Icons.home,
  'saude': Icons.local_hospital,
  'lazer': Icons.sports_esports,
  'educacao': Icons.school,
  'roupas': Icons.checkroom,
  'pets': Icons.pets,
  'contas': Icons.receipt_long,
  'viagem': Icons.flight,
  'outros': Icons.category,
};

/// Cores que o usuário pode escolher para uma categoria (ARGB).
const List<int> coresCategoria = [
  0xFF2E7D32,
  0xFF00897B,
  0xFF1565C0,
  0xFF3949AB,
  0xFF5E35B1,
  0xFFD81B60,
  0xFFC62828,
  0xFFEF6C00,
  0xFFF9A825,
  0xFF6D4C41,
  0xFF757575,
];

/// Retorna o ícone da chave informada, ou um ícone genérico se a chave
/// não existir (ex.: dado antigo ou corrompido).
IconData iconeDaCategoria(String chave) => iconesCategoria[chave] ?? Icons.category;
