import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../favorites/favoritos_controller.dart';
import '../favorites/favoritos_page.dart';
import '../receita/receita_api.dart';
import 'explorar_page.dart';

/// Estrutura com a barra inferior (Explorar / Favoritos).
///
/// A aba Explorar tem o próprio Navigator: a pesquisa abre "dentro" dela,
/// então, ao trocar de aba e voltar, a consulta continua lá (RF09).
/// O IndexedStack mantém as duas abas vivas, preservando rolagem e estado.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = ReceitaApi();
  final _explorarNavigator = GlobalKey<NavigatorState>();
  int _aba = 0;

  void _selecionarAba(int indice) {
    if (indice == _aba && indice == 0) {
      // Tocar de novo em "Explorar" volta para o início da aba.
      _explorarNavigator.currentState?.popUntil((r) => r.isFirst);
    }
    setState(() => _aba = indice);
  }

  @override
  Widget build(BuildContext context) {
    final totalFavoritos = FavoritosScope.of(context).quantidade;

    // Botão "voltar" do Android: primeiro volta dentro da aba Explorar.
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (_) {
        if (_aba != 0) {
          setState(() => _aba = 0);
        } else {
          _explorarNavigator.currentState?.maybePop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _aba,
          children: [
            Navigator(
              key: _explorarNavigator,
              onGenerateRoute: (settings) => MaterialPageRoute(
                settings: settings,
                builder: (_) => ExplorarPage(api: _api),
              ),
            ),
            FavoritosPage(onExplorar: () => _selecionarAba(0)),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Cores.borda)),
          ),
          child: NavigationBar(
            selectedIndex: _aba,
            onDestinationSelected: _selecionarAba,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.search),
                selectedIcon: Icon(Icons.search, color: Cores.brasa),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: totalFavoritos > 0,
                  label: Text('$totalFavoritos'),
                  child: const Icon(Icons.favorite_border),
                ),
                selectedIcon: Badge(
                  isLabelVisible: totalFavoritos > 0,
                  label: Text('$totalFavoritos'),
                  child: const Icon(Icons.favorite, color: Cores.coracao),
                ),
                label: 'Favoritos',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
