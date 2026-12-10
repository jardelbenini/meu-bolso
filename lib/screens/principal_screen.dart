import 'package:flutter/material.dart';

import 'categorias_screen.dart';
import 'graficos_screen.dart';
import 'inicio_screen.dart';
import 'transacoes_screen.dart';

/// Tela principal com a barra de navegação inferior entre as abas.
class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  int _abaAtual = 0;

  void _irParaAba(int indice) => setState(() => _abaAtual = indice);

  /// Cria a tela da aba. Não usamos IndexedStack de propósito: ao trocar
  /// de aba a tela é recriada e recarrega os dados, então uma alteração
  /// feita em uma aba (ex.: nova categoria) já aparece nas outras.
  Widget _telaDaAba(int indice) {
    switch (indice) {
      case 1:
        return const TransacoesScreen();
      case 2:
        return const GraficosScreen();
      case 3:
        return const CategoriasScreen();
      default:
        return InicioScreen(onVerTodas: () => _irParaAba(1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A key por aba garante que a tela seja realmente recriada.
      body: KeyedSubtree(
        key: ValueKey(_abaAtual),
        child: _telaDaAba(_abaAtual),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: _irParaAba,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transações',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Gráficos',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categorias',
          ),
        ],
      ),
    );
  }
}
