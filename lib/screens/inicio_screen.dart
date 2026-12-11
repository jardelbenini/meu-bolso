import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/resumo_mensal.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../services/dados_exemplo_service.dart';
import '../services/relatorio_pdf_service.dart';
import '../services/transacao_service.dart';
import '../utils/erros.dart';
import '../widgets/confirmacao_dialog.dart';
import '../widgets/erro_carregamento.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/saldo_card.dart';
import '../widgets/seletor_mes.dart';
import '../widgets/transacao_tile.dart';
import 'transacao_detalhes_screen.dart';
import 'transacao_form_screen.dart';

/// Dashboard: resumo do mês escolhido (saldo, receitas, despesas) e os
/// últimos lançamentos desse mês.
class InicioScreen extends StatefulWidget {
  /// Chamado ao tocar em "Ver todas"; a tela principal troca para a aba
  /// de transações.
  final VoidCallback? onVerTodas;

  const InicioScreen({super.key, this.onVerTodas});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  /// Quantos lançamentos aparecem no dashboard; o restante fica na aba
  /// de transações.
  static const _limiteRecentes = 5;

  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();
  final _relatorioService = RelatorioPdfService();
  final _exemploService = DadosExemploService();

  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  List<Transacao> _transacoes = [];
  Map<String, Categoria> _categoriasPorId = {};
  bool _carregando = true;
  bool _exportando = false;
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

  /// Abre uma tela e recarrega os dados se ela retornar `true`.
  Future<void> _abrir(Widget tela) async {
    final alterou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => tela),
    );
    if (alterou == true) _carregar();
  }

  /// Gera o relatório em PDF do mês exibido e baixa o arquivo.
  Future<void> _exportarPdf() async {
    setState(() => _exportando = true);
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await _relatorioService.exportar(
        mes: _mes,
        transacoes: _transacoes,
        categoriasPorId: _categoriasPorId,
      );
    } catch (e, pilha) {
      Erros.registrar('exportar PDF', e, pilha);
      mensageiro.showSnackBar(
        SnackBar(
          content: Text(
            Erros.mensagem(e, 'Não foi possível gerar o relatório.'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  /// Insere (ou substitui) os lançamentos de exemplo para testar o app.
  Future<void> _carregarExemplos() async {
    try {
      final quantidade = await _exemploService.carregar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$quantidade lançamentos de exemplo inseridos.')),
      );
      _carregar();
    } catch (e) {
      if (mounted) {
        Erros.mostrar(context, e, 'Não foi possível inserir os exemplos.');
      }
    }
  }

  /// Remove apenas os lançamentos de exemplo (os do usuário ficam).
  Future<void> _removerExemplos() async {
    final confirmou = await confirmar(
      context,
      titulo: 'Remover dados de exemplo',
      mensagem:
          'Os lançamentos de exemplo serão removidos. '
          'Os lançamentos que você cadastrou continuam salvos.',
      textoConfirmar: 'Remover',
    );
    if (!confirmou) return;
    try {
      final quantidade = await _exemploService.remover();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$quantidade lançamentos de exemplo removidos.')),
      );
      _carregar();
    } catch (e) {
      if (mounted) {
        Erros.mostrar(context, e, 'Não foi possível remover os exemplos.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Só dá para exportar depois que os dados carregaram sem erro.
    final podeExportar = !_carregando && _erro == null && !_exportando;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Bolso'),
        actions: [
          IconButton(
            tooltip: 'Exportar relatório em PDF',
            onPressed: podeExportar ? _exportarPdf : null,
            icon: _exportando
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Mais opções',
            enabled: !_carregando && _erro == null,
            onSelected: (acao) => acao(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _carregarExemplos,
                child: const ListTile(
                  leading: Icon(Icons.dataset_outlined),
                  title: Text('Carregar dados de exemplo'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _removerExemplos,
                child: const ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Remover dados de exemplo'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const TransacaoFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Lançar'),
      ),
      body: _buildCorpo(),
    );
  }

  Widget _buildCorpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return ErroCarregamento(
        erro: _erro!,
        mensagemPadrao: 'Não foi possível carregar os lançamentos.',
        onTentarNovamente: _carregar,
      );
    }

    // Os cálculos usam a lista já carregada: trocar de mês não acessa o
    // armazenamento de novo.
    final resumo = ResumoMensal.calcular(
      _transacoes,
      ano: _mes.year,
      mes: _mes.month,
    );
    final doMes = _transacoes
        .where((t) => t.pertenceAoMes(_mes.year, _mes.month))
        .toList();
    final recentes = doMes.take(_limiteRecentes).toList();

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          SeletorMes(mes: _mes, onChanged: (m) => setState(() => _mes = m)),
          const SizedBox(height: 8),
          SaldoCard(resumo: resumo),
          const SizedBox(height: 16),
          _buildAtalhos(),
          const SizedBox(height: 24),
          Row(
            children: [
              // Expanded + reticências: em telas estreitas o título encolhe
              // em vez de empurrar o botão "Ver todas" para fora da tela.
              Expanded(
                child: Text(
                  'Últimos lançamentos',
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (doMes.length > _limiteRecentes && widget.onVerTodas != null)
                TextButton(
                  onPressed: widget.onVerTodas,
                  child: Text('Ver todas (${doMes.length})'),
                ),
            ],
          ),
          if (recentes.isEmpty)
            const SizedBox(
              height: 200,
              child: EstadoVazio(
                icone: Icons.receipt_long,
                mensagem:
                    'Nenhum lançamento neste mês.\n'
                    'Toque em "Lançar" para registrar.',
              ),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final t in recentes)
                    TransacaoTile(
                      transacao: t,
                      categoria: _categoriasPorId[t.categoriaId],
                      onTap: () =>
                          _abrir(TransacaoDetalhesScreen(transacaoId: t.id)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Botões rápidos para lançar receita ou despesa já com o tipo escolhido.
  Widget _buildAtalhos() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _abrir(
              const TransacaoFormScreen(tipoInicial: TipoTransacao.receita),
            ),
            icon: Icon(Icons.arrow_upward, color: Colors.green.shade700),
            label: const Text('Receita'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _abrir(
              const TransacaoFormScreen(tipoInicial: TipoTransacao.despesa),
            ),
            icon: Icon(Icons.arrow_downward, color: Colors.red.shade700),
            label: const Text('Despesa'),
          ),
        ),
      ],
    );
  }
}
