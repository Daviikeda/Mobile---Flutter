import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../favorites/favoritos_controller.dart';
import '../receita/receita.dart';
import '../receita/receita_imagem.dart';

/// Card de receita usado na listagem, na pesquisa e nos favoritos.
class ReceitaCard extends StatelessWidget {
  const ReceitaCard({super.key, required this.receita, required this.onTap});

  final Receita receita;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final favoritos = FavoritosScope.of(context);
    final favorita = favoritos.contem(receita.id);
    final texto = Theme.of(context).textTheme;

    final detalhes = [
      receita.tempoResumo,
      if (receita.dificuldade != null) receita.dificuldade!,
    ].join('  •  ');

    return Material(
      color: Cores.superficie,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Cores.borda),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: ReceitaImagem(receita: receita, tamanhoIcone: 40),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (receita.categoria != null)
                      Text(
                        receita.categoria!.toUpperCase(),
                        style: texto.labelSmall?.copyWith(
                          color: Cores.brasa,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      receita.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: texto.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detalhes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texto.bodySmall?.copyWith(color: Cores.textoSuave),
                    ),
                    if (receita.avaliacaoTexto != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 18, color: Cores.mostarda),
                          const SizedBox(width: 2),
                          Text(
                            receita.avaliacaoTexto!,
                            style: texto.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: favorita ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                onPressed: () => favoritos.alternar(receita),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    favorita ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(favorita),
                    color: favorita ? Cores.coracao : Cores.textoSuave,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
