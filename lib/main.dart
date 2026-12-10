import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'screens/principal_screen.dart';
import 'utils/erros.dart';

Future<void> main() async {
  // Erros não tratados viram um aviso na tela em vez de travar o app.
  Erros.instalarTratadoresGlobais();
  // Carrega nomes de meses/dias em português antes de abrir o app,
  // usados pelo DateFormat (ex.: "Dezembro 2026").
  await initializeDateFormatting('pt_BR');
  Intl.defaultLocale = 'pt_BR';
  runApp(const MeuBolsoApp());
}

/// Raiz do aplicativo: define o tema, o idioma e a tela inicial.
class MeuBolsoApp extends StatelessWidget {
  const MeuBolsoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Bolso',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: Erros.mensageiro,
      // Português nos componentes prontos (calendário, botões "Cancelar").
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const PrincipalScreen(),
    );
  }
}
