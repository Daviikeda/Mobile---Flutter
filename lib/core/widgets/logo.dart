import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tema.dart';

/// Identidade do app: selo com chama + nome "Zorba's".
class LogoZorbas extends StatelessWidget {
  const LogoZorbas({super.key, this.tamanho = 30});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: tamanho * 1.25,
          height: tamanho * 1.25,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Cores.mostarda, Cores.brasa],
            ),
            borderRadius: BorderRadius.circular(tamanho * 0.4),
          ),
          child: Icon(
            Icons.local_fire_department,
            color: Colors.white,
            size: tamanho * 0.85,
          ),
        ),
        SizedBox(width: tamanho * 0.35),
        Text(
          "Zorba's",
          style: GoogleFonts.lobster(
            fontSize: tamanho,
            color: Cores.brasaEscura,
            height: 1,
          ),
        ),
      ],
    );
  }
}
