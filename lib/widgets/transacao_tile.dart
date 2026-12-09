import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';
import 'categoria_avatar.dart';

/// Item de lista de uma transação: ícone da categoria, descrição,
/// categoria/data e valor colorido (verde = receita, vermelho = despesa).
class TransacaoTile extends StatelessWidget {
  final Transacao transacao;
  final Categoria? categoria;
  final VoidCallback? onTap;

  const TransacaoTile({
    super.key,
    required this.transacao,
    required this.categoria,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = transacao;
    final cor = t.isReceita ? Colors.green.shade700 : Colors.red.shade700;

    return ListTile(
      leading: CategoriaAvatar(categoria: categoria),
      title: Text(t.descricao, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${categoria?.nome ?? 'Sem categoria'} • ${Formatadores.data(t.data)}',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        '${t.isReceita ? '+' : '-'} ${Formatadores.moeda(t.valor)}',
        style: TextStyle(color: cor, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}
