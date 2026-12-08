import 'package:flutter/material.dart';

import 'screens/categorias_screen.dart';

void main() {
  runApp(const MeuBolsoApp());
}

/// Raiz do aplicativo: define o tema e a tela inicial.
class MeuBolsoApp extends StatelessWidget {
  const MeuBolsoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Bolso',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      // Provisório: abre direto em Categorias até o dashboard e a
      // navegação principal serem criados.
      home: const CategoriasScreen(),
    );
  }
}
