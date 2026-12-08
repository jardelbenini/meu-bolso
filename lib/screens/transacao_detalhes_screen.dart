import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/transacao.dart';
import '../services/armazenamento_exception.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
import '../utils/formatadores.dart';
import '../widgets/categoria_avatar.dart';
import 'transacao_form_screen.dart';

/// Mostra os dados de uma transação e permite editá-la ou excluí-la.
///
/// Recebe apenas o [transacaoId] e busca os dados atualizados no serviço,
/// assim a tela sempre mostra o que está salvo (inclusive após edição).
/// Ao voltar, retorna `true` se algo foi alterado ou excluído.
class TransacaoDetalhesScreen extends StatefulWidget {
  final String transacaoId;

  const TransacaoDetalhesScreen({super.key, required this.transacaoId});

  @override
  State<TransacaoDetalhesScreen> createState() =>
      _TransacaoDetalhesScreenState();
}

class _TransacaoDetalhesScreenState extends State<TransacaoDetalhesScreen> {
  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();

  Transacao? _transacao;
  Categoria? _categoria;
  bool _carregando = true;
  bool _excluindo = false;
  String? _erro;

  /// Indica à tela anterior que ela precisa recarregar os dados.
  bool _alterou = false;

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
      final transacao = await _transacaoService.buscarPorId(widget.transacaoId);
      final categoria = transacao == null
          ? null
          : await _categoriaService.buscarPorId(transacao.categoriaId);
      if (!mounted) return;
      setState(() {
        _transacao = transacao;
        _categoria = categoria;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _erro = 'Não foi possível carregar a transação.');
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _editar() async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TransacaoFormScreen(transacao: _transacao),
      ),
    );
    if (salvou == true) {
      _alterou = true;
      _carregar();
    }
  }

  Future<void> _excluir() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir transação'),
        content: Text(
          'Deseja excluir "${_transacao!.descricao}"? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    setState(() => _excluindo = true);
    try {
      await _transacaoService.excluir(widget.transacaoId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transação excluída.')));
      Navigator.pop(context, true);
    } on ArmazenamentoException catch (e) {
      if (!mounted) return;
      setState(() => _excluindo = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensagem),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final podeAgir = _transacao != null && !_carregando && !_excluindo;

    // Intercepta o "voltar" para devolver se houve alteração.
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _alterou);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalhes'),
          actions: [
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: podeAgir ? _editar : null,
            ),
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline),
              onPressed: podeAgir ? _excluir : null,
            ),
          ],
        ),
        body: _buildCorpo(),
      ),
    );
  }

  Widget _buildCorpo() {
    if (_carregando || _excluindo) {
      return const Center(child: CircularProgressIndicator());
    }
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

    final transacao = _transacao;
    if (transacao == null) {
      // Ex.: a transação foi excluída em outra tela.
      return const Center(child: Text('Transação não encontrada.'));
    }

    final cor = transacao.isReceita
        ? Colors.green.shade700
        : Colors.red.shade700;
    final textos = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CategoriaAvatar(categoria: _categoria, tamanho: 72),
          const SizedBox(height: 16),
          Text(
            transacao.descricao,
            style: textos.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${transacao.isReceita ? '+' : '-'} ${Formatadores.moeda(transacao.valor)}',
            style: textos.headlineMedium?.copyWith(
              color: cor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                _linha(Icons.swap_vert, 'Tipo', transacao.tipo.rotulo),
                _linha(
                  Icons.label_outline,
                  'Categoria',
                  _categoria?.nome ?? 'Categoria removida',
                ),
                _linha(
                  Icons.calendar_today,
                  'Data',
                  Formatadores.data(transacao.data),
                ),
                _linha(
                  Icons.notes,
                  'Observação',
                  transacao.observacao ?? 'Sem observação',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _linha(IconData icone, String rotulo, String valor) {
    return ListTile(
      leading: Icon(icone),
      title: Text(rotulo),
      subtitle: Text(valor),
    );
  }
}
