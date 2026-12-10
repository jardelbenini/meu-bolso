import 'package:flutter/material.dart';

import '../services/recuperacao_service.dart';
import '../utils/erros.dart';
import 'confirmacao_dialog.dart';

/// Tela de erro ao carregar dados, com "Tentar novamente".
///
/// Se o erro for de dados corrompidos, tentar de novo não adianta; por
/// isso aparece também a opção de apagar os dados corrompidos (com
/// confirmação), que faz o app voltar a funcionar.
class ErroCarregamento extends StatefulWidget {
  final Object erro;

  /// Mensagem usada quando o erro não tem um texto próprio para o usuário.
  final String mensagemPadrao;
  final VoidCallback onTentarNovamente;

  const ErroCarregamento({
    super.key,
    required this.erro,
    required this.mensagemPadrao,
    required this.onTentarNovamente,
  });

  @override
  State<ErroCarregamento> createState() => _ErroCarregamentoState();
}

class _ErroCarregamentoState extends State<ErroCarregamento> {
  bool _recuperando = false;

  Future<void> _apagarCorrompidos() async {
    final confirmou = await confirmar(
      context,
      titulo: 'Apagar dados corrompidos',
      mensagem:
          'Os dados que não puderam ser lidos serão apagados e o app '
          'voltará a funcionar. Uma cópia fica guardada no navegador. '
          'Deseja continuar?',
      textoConfirmar: 'Apagar',
    );
    if (!confirmou || !mounted) return;

    setState(() => _recuperando = true);
    try {
      final descartadas = await RecuperacaoService().descartarCorrompidos();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            descartadas.isEmpty
                ? 'Nenhum dado corrompido encontrado.'
                : 'Dados apagados: ${descartadas.join(' e ')}.',
          ),
        ),
      );
      widget.onTentarNovamente();
    } catch (e) {
      if (!mounted) return;
      setState(() => _recuperando = false);
      Erros.mostrar(context, e, 'Não foi possível apagar os dados.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.outline;
    final corrompidos = Erros.dadosCorrompidos(widget.erro);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 56, color: cor),
            const SizedBox(height: 12),
            Text(
              Erros.mensagem(widget.erro, widget.mensagemPadrao),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _recuperando ? null : widget.onTentarNovamente,
              child: const Text('Tentar novamente'),
            ),
            if (corrompidos) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _recuperando ? null : _apagarCorrompidos,
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Apagar dados corrompidos'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
