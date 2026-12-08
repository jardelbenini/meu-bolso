import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../services/armazenamento_exception.dart';
import '../services/categoria_service.dart';
import '../widgets/categoria_avatar.dart';
import 'categoria_form_screen.dart';

/// Lista as categorias separadas por tipo e permite criar, editar e excluir.
class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final _service = CategoriaService();

  List<Categoria> _categorias = [];
  TipoTransacao _tipoSelecionado = TipoTransacao.despesa;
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
      final categorias = await _service.listar();
      if (!mounted) return;
      setState(() => _categorias = categorias);
    } on ArmazenamentoException catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } catch (_) {
      if (mounted) setState(() => _erro = 'Não foi possível carregar as categorias.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  /// Abre o formulário (novo ou edição) e recarrega a lista se algo foi salvo.
  Future<void> _abrirFormulario([Categoria? categoria]) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CategoriaFormScreen(
          categoria: categoria,
          tipoInicial: _tipoSelecionado,
        ),
      ),
    );
    if (salvou == true) _carregar();
  }

  Future<void> _confirmarExclusao(Categoria categoria) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text('Deseja excluir a categoria "${categoria.nome}"?'),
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

    try {
      await _service.excluir(categoria.id);
      _mostrarMensagem('Categoria excluída.');
      _carregar();
    } on ArmazenamentoException catch (e) {
      // Ex.: categoria em uso por transações.
      _mostrarMensagem(e.mensagem, erro: true);
    }
  }

  void _mostrarMensagem(String texto, {bool erro = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: erro ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _carregando ? null : () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<TipoTransacao>(
                segments: TipoTransacao.values
                    .map((t) => ButtonSegment(value: t, label: Text('${t.rotulo}s')))
                    .toList(),
                selected: {_tipoSelecionado},
                onSelectionChanged: (selecao) =>
                    setState(() => _tipoSelecionado = selecao.first),
              ),
            ),
          ),
          Expanded(child: _buildConteudo()),
        ],
      ),
    );
  }

  Widget _buildConteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _carregar, child: const Text('Tentar novamente')),
            ],
          ),
        ),
      );
    }

    final filtradas = _categorias.where((c) => c.tipo == _tipoSelecionado).toList();
    if (filtradas.isEmpty) {
      return Center(
        child: Text('Nenhuma categoria de ${_tipoSelecionado.rotulo.toLowerCase()}.'),
      );
    }

    return ListView.separated(
      // Espaço extra no fim para o botão flutuante não cobrir o último item.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: filtradas.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final categoria = filtradas[index];
        return ListTile(
          leading: CategoriaAvatar(categoria: categoria),
          title: Text(categoria.nome),
          onTap: () => _abrirFormulario(categoria),
          trailing: IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmarExclusao(categoria),
          ),
        );
      },
    );
  }
}
