import 'package:flutter/material.dart';

import '../utils/formatadores.dart';

/// Barra "< Dezembro 2026 >" para navegar entre os meses.
/// O mês fica no estado da tela que usa o widget; ele só avisa a mudança
/// pelo callback [onChanged].
class SeletorMes extends StatelessWidget {
  final DateTime mes;
  final ValueChanged<DateTime> onChanged;

  const SeletorMes({super.key, required this.mes, required this.onChanged});

  void _mudar(int deslocamento) {
    // DateTime ajusta sozinho a virada de ano (mês 13 -> janeiro do ano seguinte).
    onChanged(DateTime(mes.year, mes.month + deslocamento));
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();
    final ehMesAtual = mes.year == agora.year && mes.month == agora.month;

    return Row(
      children: [
        IconButton(
          tooltip: 'Mês anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: () => _mudar(-1),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                Formatadores.mesAno(mes),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (!ehMesAtual)
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => onChanged(DateTime(agora.year, agora.month)),
                  child: const Text('Voltar para o mês atual'),
                ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Próximo mês',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => _mudar(1),
        ),
      ],
    );
  }
}
