import 'package:flutter/material.dart';

/// Mensagem centralizada com ícone e, opcionalmente, um botão de ação.
/// Usada para listas vazias, buscas sem resultado e erros de carregamento.
class EstadoVazio extends StatelessWidget {
  final IconData icone;
  final String mensagem;
  final String? textoAcao;
  final VoidCallback? onAcao;

  const EstadoVazio({
    super.key,
    required this.icone,
    required this.mensagem,
    this.textoAcao,
    this.onAcao,
  });

  /// Atalho para o estado de erro com botão "Tentar novamente".
  const EstadoVazio.erro({
    super.key,
    required this.mensagem,
    required VoidCallback onTentarNovamente,
  }) : icone = Icons.error_outline,
       textoAcao = 'Tentar novamente',
       onAcao = onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.outline;

    return Center(
      // Rolável para não estourar em telas baixas ou com teclado aberto.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: cor),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            if (textoAcao != null && onAcao != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAcao, child: Text(textoAcao!)),
            ],
          ],
        ),
      ),
    );
  }
}
