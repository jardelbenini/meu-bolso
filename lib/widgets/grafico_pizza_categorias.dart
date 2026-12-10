import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../utils/dados_graficos.dart';
import '../utils/formatadores.dart';
import 'categoria_avatar.dart';

/// Gráfico de pizza (rosca) das despesas por categoria, com legenda.
/// Interativo: tocar em uma fatia ou em um item da legenda destaca a
/// categoria e mostra o valor dela no centro do gráfico.
class GraficoPizzaCategorias extends StatefulWidget {
  final List<FatiaCategoria> fatias;

  const GraficoPizzaCategorias({super.key, required this.fatias});

  @override
  State<GraficoPizzaCategorias> createState() => _GraficoPizzaCategoriasState();
}

class _GraficoPizzaCategoriasState extends State<GraficoPizzaCategorias> {
  /// Índice da fatia destacada; `null` mostra o total no centro.
  int? _selecionada;

  void _alternar(int indice) {
    setState(() => _selecionada = _selecionada == indice ? null : indice);
  }

  @override
  Widget build(BuildContext context) {
    final fatias = widget.fatias;
    final total = fatias.fold<double>(0, (soma, f) => soma + f.valor);
    final destaque = _selecionada == null ? null : fatias[_selecionada!];

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 60,
                  sections: [
                    for (var i = 0; i < fatias.length; i++)
                      _secao(fatias[i], i),
                  ],
                  pieTouchData: PieTouchData(
                    touchCallback: (evento, resposta) {
                      // Reage só ao toque/clique final, não ao passar o mouse.
                      if (evento is! FlTapUpEvent) return;
                      final indice =
                          resposta?.touchedSection?.touchedSectionIndex ?? -1;
                      if (indice >= 0) _alternar(indice);
                    },
                  ),
                ),
              ),
              // Texto no meio da rosca: total ou a categoria destacada.
              SizedBox(
                width: 110,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      destaque?.nome ?? 'Total',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Formatadores.moeda(destaque?.valor ?? total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < fatias.length; i++) _itemLegenda(fatias[i], i),
      ],
    );
  }

  PieChartSectionData _secao(FatiaCategoria fatia, int indice) {
    final selecionada = indice == _selecionada;
    return PieChartSectionData(
      value: fatia.valor,
      color: Color(fatia.cor),
      // A fatia destacada fica mais grossa.
      radius: selecionada ? 42 : 32,
      // Percentual só nas fatias grandes, para não amontoar texto.
      showTitle: fatia.percentual >= 0.08,
      title: _percentual(fatia.percentual),
      titleStyle: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _itemLegenda(FatiaCategoria fatia, int indice) {
    final selecionada = indice == _selecionada;
    return ListTile(
      dense: true,
      selected: selecionada,
      contentPadding: EdgeInsets.zero,
      onTap: () => _alternar(indice),
      leading: fatia.categoria != null
          ? CategoriaAvatar(categoria: fatia.categoria, tamanho: 32)
          : CircleAvatar(radius: 16, backgroundColor: Color(fatia.cor)),
      title: Text(fatia.nome, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Formatadores.moeda(fatia.valor),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            _percentual(fatia.percentual),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  /// 0.256 -> "25,6%"
  static String _percentual(double fracao) =>
      '${(fracao * 100).toStringAsFixed(1).replaceAll('.', ',')}%';
}
