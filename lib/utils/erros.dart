import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/armazenamento_exception.dart';

/// Funções para transformar erros em mensagens para o usuário e para
/// tratar erros inesperados em um único lugar.
class Erros {
  Erros._();

  /// Chave do ScaffoldMessenger do app. Permite mostrar um SnackBar mesmo
  /// fora de uma tela (ex.: no tratador global de erros).
  static final mensageiro = GlobalKey<ScaffoldMessengerState>();

  /// Mensagem pronta para exibir: a da [ArmazenamentoException], que já é
  /// escrita para o usuário, ou [padrao] para qualquer outro erro (que pode
  /// ter um texto técnico, em inglês).
  static String mensagem(Object erro, String padrao) {
    return erro is ArmazenamentoException ? erro.mensagem : padrao;
  }

  /// Registra no console os detalhes técnicos de um erro tratado. O
  /// usuário vê só a mensagem amigável; o desenvolvedor vê a causa real.
  static void registrar(String operacao, Object erro, StackTrace pilha) {
    debugPrint('Erro ao $operacao: $erro\n$pilha');
  }

  /// Indica se o erro veio de dados corrompidos no navegador.
  static bool dadosCorrompidos(Object erro) =>
      erro is ArmazenamentoException && erro.dadosCorrompidos;

  /// SnackBar vermelho com a mensagem do erro.
  static void mostrar(BuildContext context, Object erro, String padrao) {
    final tema = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem(erro, padrao)),
        backgroundColor: tema.colorScheme.error,
      ),
    );
  }

  /// Instala os tratadores de erros não capturados. Chamado no `main`.
  ///
  /// - Erros do Flutter (ex.: ao desenhar um widget) continuam aparecendo
  ///   no console, como de costume.
  /// - Erros assíncronos sem `try` (ex.: um `Future` que falhou) são
  ///   registrados no console e o usuário vê um aviso em vez de nada.
  /// - Em produção, um widget que falhar ao desenhar mostra uma mensagem
  ///   amigável no lugar da tela cinza.
  static void instalarTratadoresGlobais() {
    FlutterError.onError = (detalhes) {
      FlutterError.presentError(detalhes);
      _avisarUsuario();
    };

    PlatformDispatcher.instance.onError = (erro, pilha) {
      debugPrint('Erro não tratado: $erro\n$pilha');
      _avisarUsuario();
      return true; // Erro tratado: o app continua rodando.
    };

    if (kReleaseMode) {
      ErrorWidget.builder = (_) => const _ErroAoDesenhar();
    }
  }

  static void _avisarUsuario() {
    final estado = mensageiro.currentState;
    if (estado == null) return;
    // Vários erros em sequência geram um único aviso.
    estado.clearSnackBars();
    estado.showSnackBar(
      const SnackBar(
        content: Text('Ocorreu um erro inesperado. Tente novamente.'),
      ),
    );
  }
}

/// Mostrado no lugar de um widget que falhou ao ser desenhado (produção).
class _ErroAoDesenhar extends StatelessWidget {
  const _ErroAoDesenhar();

  @override
  Widget build(BuildContext context) {
    return const Material(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Não foi possível exibir esta parte da tela.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
