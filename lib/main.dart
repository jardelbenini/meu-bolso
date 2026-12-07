import 'package:flutter/material.dart';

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
      // Tela provisória: será substituída pelo dashboard nas próximas etapas.
      home: const Scaffold(
        body: Center(child: Text('Meu Bolso')),
      ),
    );
  }
}
