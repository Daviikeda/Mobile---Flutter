import 'package:flutter/material.dart';

import '../core/tema.dart';
import 'receita.dart';

/// Mostra a foto da receita ou, se ela não existir ou falhar,
/// um placeholder ilustrado com o ícone do tipo de refeição.
class ReceitaImagem extends StatelessWidget {
  const ReceitaImagem({
    super.key,
    required this.receita,
    this.tamanhoIcone = 44,
    this.raio = 16,
  });

  final Receita receita;
  final double tamanhoIcone;
  final double raio;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(icone: receita.icone, tamanho: tamanhoIcone);

    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: receita.imagem == null
          ? placeholder
          : Image.network(
              receita.imagem!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              // Enquanto carrega, mostra o placeholder por baixo.
              loadingBuilder: (context, child, progresso) =>
                  progresso == null ? child : placeholder,
              // Se a imagem falhar, a alternativa visual entra no lugar.
              errorBuilder: (context, erro, stack) => placeholder,
            ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icone, required this.tamanho});

  final IconData icone;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD9A8), Color(0xFFF2A93B), Color(0xFFD9622B)],
        ),
      ),
      child: Stack(
        children: [
          // Brilho decorativo no canto.
          Positioned(
            right: -tamanho * 0.4,
            top: -tamanho * 0.4,
            child: Container(
              width: tamanho * 1.6,
              height: tamanho * 1.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
          ),
          Center(
            child: Icon(icone, size: tamanho, color: Cores.brasaEscura),
          ),
        ],
      ),
    );
  }
}
