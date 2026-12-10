import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/resumo_mensal.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
import '../utils/dados_graficos.dart';
import '../widgets/erro_carregamento.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/grafico_barras_mensal.dart';
import '../widgets/grafico_pizza_categorias.dart';
import '../widgets/seletor_mes.dart';

/// Aba de gráficos: despesas por categoria no mês escolhido e a evolução
/// de receitas x despesas nos últimos meses.
class GraficosScreen extends StatefulWidget {
  const GraficosScreen({super.key});

  @override
  State<GraficosScreen> createState() => _GraficosScreenState();
}

class _GraficosScreenState extends State<GraficosScreen> {
  /// Quantos meses aparecem no gráfico de barras.
  static const _mesesNoHistorico = 6;

  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();

  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  List<Transacao> _transacoes = [];
  Map<String, Categoria> _categoriasPorId = {};
  bool _carregando = true;
  /// Erro do último carregamento; `null` quando deu certo.
  Object? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final categorias = await _categoriaService.listar();
      final transacoes = await _transacaoService.listar();
      if (!mounted) return;
      setState(() {
        _transacoes = transacoes;
        _categoriasPorId = {for (final c in categorias) c.id: c};
      });
    } catch (e) {
      if (mounted) setState(() => _erro = e);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gráficos')),
      body: _buildCorpo(),
    );
  }

  Widget _buildCorpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return ErroCarregamento(
        erro: _erro!,
        mensagemPadrao: 'Não foi possível carregar os gráficos.',
        onTentarNovamente: _carregar,
      );
    }

    final resumo = ResumoMensal.calcular(
      _transacoes,
      ano: _mes.year,
      mes: _mes.month,
    );
    final fatias = DadosGraficos.fatiasDespesas(resumo, _categoriasPorId);
    final historico = DadosGraficos.ultimosMeses(
      _transacoes,
      mesFinal: _mes,
      quantidade: _mesesNoHistorico,
    );
    final historicoVazio = historico.every((r) => r.vazio);

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SeletorMes(mes: _mes, onChanged: (m) => setState(() => _mes = m)),
          const SizedBox(height: 8),
          _Secao(
            titulo: 'Despesas por categoria',
            child: fatias.isEmpty
                ? const _SemDados('Nenhuma despesa neste mês.')
                // A key pelo mês zera o destaque ao trocar de mês.
                : GraficoPizzaCategorias(key: ValueKey(_mes), fatias: fatias),
          ),
          const SizedBox(height: 16),
          _Secao(
            titulo: 'Receitas x despesas (últimos $_mesesNoHistorico meses)',
            child: historicoVazio
                ? const _SemDados('Nenhum lançamento neste período.')
                : GraficoBarrasMensal(meses: historico),
          ),
        ],
      ),
    );
  }
}

/// Cartão com título usado para cada gráfico.
class _Secao extends StatelessWidget {
  final String titulo;
  final Widget child;

  const _Secao({required this.titulo, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Mensagem exibida no lugar do gráfico quando não há dados.
class _SemDados extends StatelessWidget {
  final String mensagem;

  const _SemDados(this.mensagem);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: EstadoVazio(icone: Icons.bar_chart, mensagem: mensagem),
    );
  }
}
