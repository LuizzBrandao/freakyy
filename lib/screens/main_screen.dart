import 'package:flutter/material.dart';

import '../route_observer.dart';
import 'historico_screen.dart';
import 'home_screen.dart';

/// Tela principal com BottomNavigationBar (Treino / Histórico).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with RouteAware {
  int _indiceAtual = 0;

  final _historicoKey = GlobalKey<HistoricoScreenState>();

  late final List<Widget> _telas = [
    const HomeScreen(),
    HistoricoScreen(key: _historicoKey),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _historicoKey.currentState?.recarregar();
  }

  void _selecionarAba(int indice) {
    setState(() => _indiceAtual = indice);
    if (indice == 1) {
      _historicoKey.currentState?.recarregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indiceAtual, children: _telas),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: _selecionarAba,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Treino'),
          BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: 'Histórico'),
        ],
      ),
    );
  }
}
