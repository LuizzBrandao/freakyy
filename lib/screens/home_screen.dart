import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/widgets.dart';
import 'exercicios_screen.dart';

/// Tela inicial: mostra os nichos (grupos musculares) em uma grade.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Freak')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: nichos.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (context, indice) {
            final nicho = nichos[indice];
            return NichoCard(
              nome: nicho.nome,
              icone: nicho.icone,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciciosScreen(nicho: nicho.nome),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
