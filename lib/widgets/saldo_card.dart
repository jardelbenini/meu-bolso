import 'package:flutter/material.dart';

import '../models/resumo_mensal.dart';
import '../utils/formatadores.dart';

/// Cartão de destaque com o saldo do mês e os totais de receitas e despesas.
class SaldoCard extends StatelessWidget {
  final ResumoMensal resumo;

  const SaldoCard({super.key, required this.resumo});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    final negativo = resumo.saldo < 0;

    return Card(
      color: negativo ? esquema.errorContainer : esquema.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saldo do mês', style: textos.titleSmall),
            const SizedBox(height: 4),
            // FittedBox reduz a fonte em vez de cortar valores muito grandes.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                Formatadores.moeda(resumo.saldo),
                style: textos.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _Total(
                    rotulo: 'Receitas',
                    valor: resumo.totalReceitas,
                    icone: Icons.arrow_upward,
                    cor: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Total(
                    rotulo: 'Despesas',
                    valor: resumo.totalDespesas,
                    icone: Icons.arrow_downward,
                    cor: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloco de um total (receitas ou despesas) dentro do [SaldoCard].
class _Total extends StatelessWidget {
  final String rotulo;
  final double valor;
  final IconData icone;
  final Color cor;

  const _Total({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: cor.withValues(alpha: 0.15),
          child: Icon(icone, color: cor, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Formatadores.moeda(valor),
                  style: TextStyle(color: cor, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
