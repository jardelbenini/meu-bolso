import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
import '../utils/formatadores.dart';
import '../widgets/categoria_avatar.dart';
import 'categorias_screen.dart';
import 'transacao_detalhes_screen.dart';
import 'transacao_form_screen.dart';
import 'transacoes_screen.dart';

/// Tela inicial. Por enquanto mostra os lançamentos e dá acesso ao cadastro
/// e às categorias; será transformada no dashboard (saldo, resumo do mês).
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();

  List<Transacao> _transacoes = [];

  /// Categorias indexadas por id para achar a de cada transação sem
  /// percorrer a lista toda a cada item.
  Map<String, Categoria> _categoriasPorId = {};
  bool _carregando = true;
  String? _erro;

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
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível carregar os lançamentos.');
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Bolso'),
        actions: [
          IconButton(
            tooltip: 'Buscar e filtrar',
            icon: const Icon(Icons.search),
            onPressed: () => _abrir(const TransacoesScreen()),
          ),
          IconButton(
            tooltip: 'Categorias',
            icon: const Icon(Icons.category_outlined),
            // Categorias podem ter sido renomeadas: recarrega ao voltar.
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoriasScreen()),
              );
              _carregar();
            },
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Nenhum lançamento ainda.\nToque em "Lançar" para registrar o primeiro.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: _transacoes.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final t = _transacoes[index];
          final categoria = _categoriasPorId[t.categoriaId];
          return ListTile(
            leading: CategoriaAvatar(categoria: categoria),
            title: Text(t.descricao, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${categoria?.nome ?? 'Sem categoria'} • ${Formatadores.data(t.data)}',
            ),
            trailing: Text(
              '${t.isReceita ? '+' : '-'} ${Formatadores.moeda(t.valor)}',
              style: TextStyle(
                color: t.isReceita
                    ? Colors.green.shade700
                    : Colors.red.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () => _abrir(TransacaoDetalhesScreen(transacaoId: t.id)),
          );
        },
      ),
    );
  }
}
