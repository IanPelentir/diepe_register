import 'package:flutter/material.dart';
import 'views/home_view.dart';

// ==========================================================
// PONTO DE ENTRADA DA APLICAÇÃO
// ==========================================================
void main() {
  runApp(const DiepeRegisterApp());
}

/// Widget raiz do aplicativo: configura o MaterialApp, tema e tela inicial.
class DiepeRegisterApp extends StatelessWidget {
  const DiepeRegisterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diepe Register',
      debugShowCheckedModeBanner: false,
      home: HomeView(),
    );
  }
}