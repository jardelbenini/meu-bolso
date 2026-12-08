import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../utils/icones_categoria.dart';

/// Círculo colorido com o ícone da categoria. Reutilizado nas listas de
/// categorias, de transações, nos detalhes e nos gráficos.
class CategoriaAvatar extends StatelessWidget {
  final Categoria? categoria;
  final double tamanho;

  const CategoriaAvatar({super.key, required this.categoria, this.tamanho = 40});

  @override
  Widget build(BuildContext context) {
    // Categoria nula = foi excluída ou não encontrada: mostra um ícone neutro.
    final cor = Color(categoria?.cor ?? 0xFF9E9E9E);
    final icone = categoria == null ? Icons.help_outline : iconeDaCategoria(categoria!.icone);

    return CircleAvatar(
      radius: tamanho / 2,
      backgroundColor: cor.withValues(alpha: 0.15),
      child: Icon(icone, color: cor, size: tamanho * 0.55),
    );
  }
}
