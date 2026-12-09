import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/filtro_transacoes.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
import '../utils/formatadores.dart';
import '../widgets/transacao_tile.dart';
import 'transacao_detalhes_screen.dart';
import 'transacao_form_screen.dart';

/// Lista completa de transações com busca, filtros e ordenação.
class TransacoesScreen extends StatefulWidget {
  const TransacoesScreen({super.key});

  @override
  State<TransacoesScreen> createState() => _TransacoesScreenState();
}

class _TransacoesScreenState extends State<TransacoesScreen> {
  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();
  final _buscaController = TextEditingController();

  List<Transacao> _transacoes = [];
  List<Categoria> _categorias = [];
  Map<String, Categoria> _categoriasPorId = {};
  FiltroTransacoes _filtro = const FiltroTransacoes();

  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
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
        _categorias = categorias;
        _categoriasPorId = {for (final c in categorias) c.id: c};
        _transacoes = transacoes;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível carregar as transações.');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  /// Meses que possuem lançamentos, do mais recente para o mais antigo.
  /// Usados como opções do filtro de mês (evita meses sem dados).
  List<DateTime> get _mesesDisponiveis {
    final meses = _transacoes
        .map((t) => DateTime(t.data.year, t.data.month))
        .toSet()
        .toList();
    meses.sort((a, b) => b.compareTo(a));
    return meses;
  }

  void _atualizarFiltro(FiltroTransacoes novo) {
    setState(() => _filtro = novo);
  }

  void _limparFiltros() {
    _buscaController.clear();
    // Mantém a ordenação escolhida; limpa só os filtros.
    _atualizarFiltro(FiltroTransacoes(ordenacao: _filtro.ordenacao));
  }

  Future<void> _abrir(Widget tela) async {
    final alterou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => tela),
    );
    if (alterou == true) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    // Esta tela é uma aba da tela principal (não é empilhada), por isso
    // não precisa devolver resultado ao voltar.
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        actions: [_buildMenuOrdenacao()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova transação',
        onPressed: () => _abrir(const TransacaoFormScreen()),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _buildBusca(),
          _buildFiltros(),
          const Divider(height: 1),
          Expanded(child: _buildLista()),
        ],
      ),
    );
  }

  Widget _buildMenuOrdenacao() {
    return PopupMenuButton<OrdenacaoTransacoes>(
      tooltip: 'Ordenar',
      icon: const Icon(Icons.sort),
      initialValue: _filtro.ordenacao,
      onSelected: (o) => _atualizarFiltro(_filtro.copyWith(ordenacao: o)),
      itemBuilder: (_) => OrdenacaoTransacoes.values
          .map((o) => PopupMenuItem(value: o, child: Text(o.rotulo)))
          .toList(),
    );
  }

  Widget _buildBusca() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _buscaController,
        decoration: InputDecoration(
          hintText: 'Buscar por descrição, observação ou categoria',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          suffixIcon: _filtro.texto.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _buscaController.clear();
                    _atualizarFiltro(_filtro.copyWith(texto: ''));
                  },
                ),
        ),
        // Filtra a cada letra digitada; a lista está em memória, então é rápido.
        onChanged: (texto) => _atualizarFiltro(_filtro.copyWith(texto: texto)),
      ),
    );
  }

  Widget _buildFiltros() {
    // Só as categorias do tipo escolhido (ou todas, se nenhum tipo).
    final categorias = _categorias
        .where((c) => _filtro.tipo == null || c.tipo == _filtro.tipo)
        .toList();

    return SingleChildScrollView(
      // Rolagem horizontal para os filtros não estourarem em telas estreitas.
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final tipo in [null, ...TipoTransacao.values])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(tipo == null ? 'Todas' : '${tipo.rotulo}s'),
                selected: _filtro.tipo == tipo,
                onSelected: (_) => _atualizarFiltro(
                  _filtro.copyWith(
                    tipo: () => tipo,
                    // Categoria de outro tipo deixaria a lista sempre vazia.
                    categoriaId: () {
                      final atual = _categoriasPorId[_filtro.categoriaId];
                      final compativel = tipo == null || atual?.tipo == tipo;
                      return compativel ? _filtro.categoriaId : null;
                    },
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          _buildDropdown<String>(
            icone: Icons.label_outline,
            valor: _filtro.categoriaId,
            rotuloTodos: 'Todas as categorias',
            opcoes: {for (final c in categorias) c.id: c.nome},
            onChanged: (id) =>
                _atualizarFiltro(_filtro.copyWith(categoriaId: () => id)),
          ),
          const SizedBox(width: 8),
          _buildDropdown<DateTime>(
            icone: Icons.calendar_month,
            valor: _filtro.mes,
            rotuloTodos: 'Todos os meses',
            opcoes: {
              for (final m in _mesesDisponiveis) m: Formatadores.mesAno(m),
            },
            onChanged: (mes) =>
                _atualizarFiltro(_filtro.copyWith(mes: () => mes)),
          ),
          if (_filtro.ativo)
            TextButton.icon(
              onPressed: _limparFiltros,
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpar'),
            ),
        ],
      ),
    );
  }

  /// Dropdown compacto usado nos filtros de categoria e de mês.
  /// A opção `null` representa "todos".
  Widget _buildDropdown<T>({
    required IconData icone,
    required T? valor,
    required String rotuloTodos,
    required Map<T, String> opcoes,
    required ValueChanged<T?> onChanged,
  }) {
    // Se o valor escolhido sumiu das opções (ex.: categoria excluída),
    // volta para "todos" em vez de quebrar o dropdown.
    final valorValido = opcoes.containsKey(valor) ? valor : null;

    // Borda desenhada com DecoratedBox e não com InputDecorator: este
    // widget fica numa linha com rolagem horizontal (largura infinita) e o
    // InputDecorator exige largura limitada, o que quebrava a tela.
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 20),
            const SizedBox(width: 6),
            DropdownButtonHideUnderline(
              child: DropdownButton<T?>(
                value: valorValido,
                isDense: true,
                items: [
                  DropdownMenuItem<T?>(value: null, child: Text(rotuloTodos)),
                  ...opcoes.entries.map(
                    (e) => DropdownMenuItem<T?>(
                      value: e.key,
                      child: Text(e.value),
                    ),
                  ),
                ],
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLista() {
    if (_carregando) return const Center(child: CircularProgressIndicator());

    if (_erro != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_erro!),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    if (_transacoes.isEmpty) {
      return const Center(child: Text('Nenhuma transação cadastrada.'));
    }

    final filtradas = _filtro.aplicar(_transacoes, _categoriasPorId);
    if (filtradas.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Nenhuma transação encontrada com esses filtros.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _limparFiltros,
              child: const Text('Limpar filtros'),
            ),
          ],
        ),
      );
    }

    // Saldo apenas do que está sendo exibido.
    final total = filtradas.fold<double>(
      0,
      (soma, t) => soma + t.valorComSinal,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Text('${filtradas.length} transação(ões)'),
              const SizedBox(width: 12),
              // Expanded + FittedBox: valores grandes diminuem a fonte em
              // vez de estourar a largura da tela.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Saldo: ${Formatadores.moeda(total)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: total >= 0
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _carregar,
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: filtradas.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final t = filtradas[index];
                return TransacaoTile(
                  transacao: t,
                  categoria: _categoriasPorId[t.categoriaId],
                  onTap: () =>
                      _abrir(TransacaoDetalhesScreen(transacaoId: t.id)),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
