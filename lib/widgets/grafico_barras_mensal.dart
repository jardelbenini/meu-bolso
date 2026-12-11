import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/resumo_mensal.dart';
import '../utils/formatadores.dart';

/// Gráfico de barras com receitas x despesas de vários meses.
/// Tocar (ou passar o mouse) em uma barra mostra o valor exato.
class GraficoBarrasMensal extends StatelessWidget {
  /// Resumos em ordem cronológica, um grupo de barras por mês.
  final List<ResumoMensal> meses;

  const GraficoBarrasMensal({super.key, required this.meses});

  static final _corReceita = Colors.green.shade600;
  static final _corDespesa = Colors.red.shade400;
  static final _mesCurto = DateFormat('MMM', 'pt_BR');

  @override
  Widget build(BuildContext context) {
    var maior = 0.0;
    for (final r in meses) {
      if (r.totalReceitas > maior) maior = r.totalReceitas;
      if (r.totalDespesas > maior) maior = r.totalDespesas;
    }
    // Folga de 20% acima da maior barra; mínimo 1 para o eixo existir
    // mesmo sem lançamentos.
    final maxY = maior == 0 ? 1.0 : maior * 1.2;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    // Largura suficiente para "10,5 mil" numa linha só.
                    reservedSize: 60,
                    interval: maxY / 4,
                    getTitlesWidget: (valor, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        _abreviado(valor),
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (valor, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        _rotuloMes(meses[valor.toInt()]),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) =>
                      Theme.of(context).colorScheme.inverseSurface,
                  getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) {
                    final tipo = indiceBarra == 0 ? 'Receitas' : 'Despesas';
                    return BarTooltipItem(
                      '$tipo\n${Formatadores.moeda(barra.toY)}',
                      TextStyle(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < meses.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      _barra(meses[i].totalReceitas, _corReceita),
                      _barra(meses[i].totalDespesas, _corDespesa),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legenda(cor: _corReceita, texto: 'Receitas'),
            const SizedBox(width: 24),
            _Legenda(cor: _corDespesa, texto: 'Despesas'),
          ],
        ),
      ],
    );
  }

  BarChartRodData _barra(double valor, Color cor) {
    return BarChartRodData(
      toY: valor,
      color: cor,
      width: 10,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    );
  }

  /// DateTime(2026, 12) -> "dez" (com o ano quando vira janeiro: "jan/27").
  static String _rotuloMes(ResumoMensal resumo) {
    final texto = _mesCurto.format(DateTime(resumo.ano, resumo.mes));
    final curto = texto.replaceAll('.', '');
    return resumo.mes == 1
        ? '$curto/${(resumo.ano % 100).toString().padLeft(2, '0')}'
        : curto;
  }

  /// Valores do eixo sem casas decimais: 1500 -> "1,5 mil", 250 -> "250".
  static String _abreviado(double valor) {
    if (valor >= 1000000) {
      return '${(valor / 1000000).toStringAsFixed(1).replaceAll('.', ',')} mi';
    }
    if (valor >= 1000) {
      return '${(valor / 1000).toStringAsFixed(1).replaceAll('.', ',')} mil';
    }
    return valor.toStringAsFixed(0);
  }
}

/// Quadradinho colorido com o nome da série.
class _Legenda extends StatelessWidget {
  final Color cor;
  final String texto;

  const _Legenda({required this.cor, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(texto, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
