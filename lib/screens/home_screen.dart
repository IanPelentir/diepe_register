import 'package:diepe_register/screens/estoque_screen.dart';
import 'package:diepe_register/screens/producao_leite_screen.dart';
import 'package:diepe_register/screens/reproducao_screen.dart';
import 'package:flutter/material.dart';
import 'package:diepe_register/screens/animais_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestão Pecuária'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildMenuCard(
              context,
              title: 'Rebanho',
              subtitle: 'Vacas, bois e bezerros',
              icon: Icons.pets,
              color: Colors.green[700]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnimaisScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              title: 'Produção de Leite',
              subtitle: 'Ordenha diária',
              icon: Icons.water_drop,
              color: Colors.blue[700]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProducaoLeiteScreen(),
                  ),
                );
              },
            ),
            _buildMenuCard(
              context,
              title: 'Reprodução',
              subtitle: 'Inseminação e prenhez',
              icon: Icons.favorite,
              color: Colors.pink[700]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReproducaoScreen()),
                );
              },
            ),
            _buildMenuCard(
              context,
              title: 'Estoque & Saúde',
              subtitle: 'Medicamentos e insumos',
              icon: Icons.medical_services,
              color: Colors.orange[800]!,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EstoqueScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarEmBreve(BuildContext context, String modulo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Módulo "$modulo" será construído na próxima etapa!'),
      ),
    );
  }
}
