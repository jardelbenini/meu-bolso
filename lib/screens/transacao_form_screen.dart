import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/armazenamento_exception.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
import '../utils/erros.dart';
import '../utils/formatadores.dart';
import '../utils/validadores.dart';
import '../widgets/categoria_avatar.dart';

/// Formulário para lançar ou editar uma receita/despesa.
/// Recebe [transacao] quando é edição; `null` quando é um novo lançamento.
/// Ao salvar, retorna `true` para a tela anterior recarregar os dados.
class TransacaoFormScreen extends StatefulWidget {
  final Transacao? transacao;
  final TipoTransacao tipoInicial;

  const TransacaoFormScreen({
    super.key,
    this.transacao,
    this.tipoInicial = TipoTransacao.despesa,
  });

  @override
  State<TransacaoFormScreen> createState() => _TransacaoFormScreenState();
}

class _TransacaoFormScreenState extends State<TransacaoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _transacaoService = TransacaoService();
  final _categoriaService = CategoriaService();

  late final TextEditingController _descricaoController;
  late final TextEditingController _valorController;
  late final TextEditingController _dataController;
  late final TextEditingController _observacaoController;

  late TipoTransacao _tipo;
  late DateTime _data;
  String? _categoriaId;

  List<Categoria> _categorias = [];
  bool _carregandoCategorias = true;
  String? _erroCategorias;
  bool _salvando = false;

  bool get _editando => widget.transacao != null;

  /// Só as categorias compatíveis com o tipo escolhido (receita/despesa).
  List<Categoria> get _categoriasDoTipo =>
      _categorias.where((c) => c.tipo == _tipo).toList();

  @override
  void initState() {
    super.initState();
    final t = widget.transacao;
    _tipo = t?.tipo ?? widget.tipoInicial;
    _data = t?.data ?? DateTime.now();
    _categoriaId = t?.categoriaId;

    _descricaoController = TextEditingController(text: t?.descricao ?? '');
    _valorController = TextEditingController(
      text: t == null ? '' : Formatadores.valorParaTexto(t.valor),
    );
    _dataController = TextEditingController(text: Formatadores.data(_data));
    _observacaoController = TextEditingController(text: t?.observacao ?? '');

    _carregarCategorias();
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    _dataController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  Future<void> _carregarCategorias() async {
    setState(() {
      _carregandoCategorias = true;
      _erroCategorias = null;
    });
    try {
      final categorias = await _categoriaService.listar();
      if (!mounted) return;
      setState(() => _categorias = categorias);
    } catch (e) {
      if (mounted) {
        setState(
          () => _erroCategorias = Erros.mensagem(
            e,
            'Não foi possível carregar as categorias.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _carregandoCategorias = false);
    }
  }

  void _alterarTipo(TipoTransacao tipo) {
    setState(() {
      _tipo = tipo;
      // A categoria escolhida pode não servir para o novo tipo.
      final aindaValida = _categoriasDoTipo.any((c) => c.id == _categoriaId);
      if (!aindaValida) _categoriaId = null;
    });
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (escolhida == null) return;
    setState(() {
      _data = escolhida;
      _dataController.text = Formatadores.data(escolhida);
    });
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);
    try {
      final observacao = _observacaoController.text.trim();
      final transacao = Transacao(
        id: widget.transacao?.id ?? '',
        descricao: _descricaoController.text,
        valor: Formatadores.textoParaValor(_valorController.text)!,
        data: _data,
        tipo: _tipo,
        categoriaId: _categoriaId!,
        // Campo opcional: texto vazio é gravado como ausente (null).
        observacao: observacao.isEmpty ? null : observacao,
      );
      await _transacaoService.salvar(transacao);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando ? 'Transação atualizada.' : '${_tipo.rotulo} registrada.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on ArmazenamentoException catch (e) {
      _mostrarErro(e.mensagem);
    } catch (_) {
      _mostrarErro('Erro inesperado ao salvar a transação.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar transação' : 'Nova transação'),
      ),
      body: Form(
        key: _formKey,
        // SingleChildScrollView mantém todos os campos montados para a
        // validação (ver comentário em categoria_form_screen.dart).
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<TipoTransacao>(
                segments: const [
                  ButtonSegment(
                    value: TipoTransacao.despesa,
                    label: Text('Despesa'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                  ButtonSegment(
                    value: TipoTransacao.receita,
                    label: Text('Receita'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                ],
                selected: {_tipo},
                onSelectionChanged: _salvando
                    ? null
                    : (s) => _alterarTipo(s.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Ex.: Almoço, Conta de luz',
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                validator: Validadores.descricao,
                enabled: !_salvando,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  prefixText: 'R\$ ',
                  hintText: '0,00',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validadores.valor,
                enabled: !_salvando,
              ),
              const SizedBox(height: 16),
              _buildCampoCategoria(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dataController,
                decoration: const InputDecoration(
                  labelText: 'Data',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: _salvando ? null : _escolherData,
                validator: (v) => Validadores.obrigatorio(v, 'Informe a data.'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacaoController,
                decoration: const InputDecoration(
                  labelText: 'Observação (opcional)',
                ),
                maxLines: 3,
                maxLength: 200,
                enabled: !_salvando,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _salvando || _carregandoCategorias ? null : _salvar,
                icon: _salvando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_salvando ? 'Salvando...' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCampoCategoria() {
    if (_carregandoCategorias) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_erroCategorias != null) {
      return Row(
        children: [
          Expanded(child: Text(_erroCategorias!)),
          TextButton(
            onPressed: _carregarCategorias,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    final opcoes = _categoriasDoTipo;
    return DropdownButtonFormField<String>(
      // A key muda com o tipo para o campo recriar e limpar a seleção.
      key: ValueKey(_tipo),
      initialValue: opcoes.any((c) => c.id == _categoriaId)
          ? _categoriaId
          : null,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Categoria'),
      hint: Text(
        opcoes.isEmpty
            ? 'Nenhuma categoria de ${_tipo.rotulo.toLowerCase()} cadastrada'
            : 'Selecione',
      ),
      items: opcoes
          .map(
            (c) => DropdownMenuItem(
              value: c.id,
              child: Row(
                children: [
                  CategoriaAvatar(categoria: c, tamanho: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(c.nome, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: _salvando ? null : (id) => setState(() => _categoriaId = id),
      validator: (id) =>
          Validadores.obrigatorio(id, 'Selecione uma categoria.'),
    );
  }
}
