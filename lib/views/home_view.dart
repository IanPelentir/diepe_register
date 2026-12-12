import 'package:flutter/material.dart';
import '../controllers/home_controller.dart';
import 'widgets/home_menu_card.dart';

/// Camada View: exibe o menu principal do aplicativo.
/// Não contém regras de negócio; apenas aciona o HomeController ao clicar.
class HomeView extends StatelessWidget {
  final HomeController _controller = HomeController();

  HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ==========================================================
      // BLOCO 1: BARRA SUPERIOR
      // ==========================================================
      appBar: AppBar(
        title: const Text('Gestão Pecuária'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),

      // ==========================================================
      // BLOCO 2: GRADE DE MÓDULOS DO APLICATIVO
      // ==========================================================
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            HomeMenuCard(
              title: 'Rebanho',
              subtitle: 'Vacas, bois e bezerros',
              icon: Icons.pets,
              color: Colors.green[700]!,
              onTap: () => _controller.abrirRebanho(context),
            ),
            HomeMenuCard(
              title: 'Produção de Leite',
              subtitle: 'Ordenha diária',
              icon: Icons.water_drop,
              color: Colors.blue[700]!,
              onTap: () => _controller.abrirProducaoLeite(context),
            ),
            HomeMenuCard(
              title: 'Reprodução',
              subtitle: 'Inseminação e prenhez',
              icon: Icons.favorite,
              color: Colors.pink[700]!,
              onTap: () => _controller.abrirReproducao(context),
            ),
            HomeMenuCard(
              title: 'Estoque & Saúde',
              subtitle: 'Medicamentos e insumos',
              icon: Icons.medical_services,
              color: Colors.orange[800]!,
              onTap: () => _controller.abrirEstoque(context),
            ),
          ],
        ),
      ),
    );
  }
}