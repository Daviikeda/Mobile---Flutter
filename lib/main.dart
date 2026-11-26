import 'package:flutter/material.dart';

import 'core/tema.dart';
import 'favorites/favoritos_controller.dart';
import 'home/home_page.dart';

void main() => runApp(const Zorbas());

class Zorbas extends StatefulWidget {
  const Zorbas({super.key});

  @override
  State<Zorbas> createState() => _ZorbasState();
}

class _ZorbasState extends State<Zorbas> {
  final _favoritos = FavoritosController();

  @override
  void dispose() {
    _favoritos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FavoritosScope(
      controller: _favoritos,
      child: MaterialApp(
        title: "Zorba's",
        debugShowCheckedModeBanner: false,
        theme: TemaZorbas.claro,
        home: const HomePage(),
      ),
    );
  }
}
