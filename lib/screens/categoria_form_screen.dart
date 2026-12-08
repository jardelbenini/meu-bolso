import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../services/armazenamento_exception.dart';
import '../services/categoria_service.dart';
import '../utils/icones_categoria.dart';
import '../widgets/categoria_avatar.dart';

/// Formulário para criar ou editar uma categoria.
/// Recebe [categoria] quando é edição; `null` quando é cadastro.
/// Ao salvar, retorna `true` para a tela anterior recarregar a lista.
class CategoriaFormScreen extends StatefulWidget {
  final Categoria? categoria;
  final TipoTransacao tipoInicial;

  const CategoriaFormScreen({
    super.key,
    this.categoria,
    this.tipoInicial = TipoTransacao.despesa,
  });

  @override
  State<CategoriaFormScreen> createState() => _CategoriaFormScreenState();
}

class _CategoriaFormScreenState extends State<CategoriaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = CategoriaService();
  late final TextEditingController _nomeController;

  late TipoTransacao _tipo;
  late String _icone;
  late int _cor;

  /// Impede envios duplicados enquanto o salvamento está em andamento.
  bool _salvando = false;

  bool get _editando => widget.categoria != null;

  @override
  void initState() {
    super.initState();
    final categoria = widget.categoria;
    _nomeController = TextEditingController(text: categoria?.nome ?? '');
    _tipo = categoria?.tipo ?? widget.tipoInicial;
    _icone = categoria?.icone ?? 'outros';
    _cor = categoria?.cor ?? coresCategoria.first;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  String? _validarNome(String? valor) {
    final nome = valor?.trim() ?? '';
    if (nome.isEmpty) return 'Informe o nome da categoria.';
    if (nome.length < 2) return 'O nome deve ter pelo menos 2 caracteres.';
    if (nome.length > 30) return 'O nome deve ter no máximo 30 caracteres.';
    return null;
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);
    try {
      final categoria = Categoria(
        id: widget.categoria?.id ?? '',
        nome: _nomeController.text,
        tipo: _tipo,
        icone: _icone,
        cor: _cor,
      );
      await _service.salvar(categoria);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _editando ? 'Categoria atualizada.' : 'Categoria criada.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on ArmazenamentoException catch (e) {
      _mostrarErro(e.mensagem);
    } catch (_) {
      _mostrarErro('Erro inesperado ao salvar a categoria.');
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
    // Prévia atualizada a cada escolha de ícone, cor ou nome.
    final previa = Categoria(
      id: '',
      nome: '',
      tipo: _tipo,
      icone: _icone,
      cor: _cor,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar categoria' : 'Nova categoria'),
      ),
      body: Form(
        key: _formKey,
        // SingleChildScrollView (e não ListView) para manter todos os campos
        // montados: o ListView descarta itens fora da tela e o Form deixaria
        // de validar o campo de nome em telas pequenas.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: CategoriaAvatar(categoria: previa, tamanho: 64)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  hintText: 'Ex.: Academia',
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLength: 30,
                validator: _validarNome,
                enabled: !_salvando,
              ),
              const SizedBox(height: 8),
              Text('Tipo', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<TipoTransacao>(
                segments: TipoTransacao.values
                    .map((t) => ButtonSegment(value: t, label: Text(t.rotulo)))
                    .toList(),
                selected: {_tipo},
                onSelectionChanged: _salvando
                    ? null
                    : (selecao) => setState(() => _tipo = selecao.first),
              ),
              const SizedBox(height: 24),
              Text('Ícone', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: iconesCategoria.entries.map((entrada) {
                  final selecionado = entrada.key == _icone;
                  return ChoiceChip(
                    label: Icon(entrada.value, size: 20),
                    selected: selecionado,
                    onSelected: (_) => setState(() => _icone = entrada.key),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text('Cor', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: coresCategoria.map((cor) {
                  final selecionada = cor == _cor;
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _cor = cor),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(cor),
                      child: selecionada
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _salvando ? null : _salvar,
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
}
