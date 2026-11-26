import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets/estados.dart';
import '../core/widgets/logo.dart';
import '../list/receita_card.dart';
import '../receita/detalhes_receita.dart';
import 'favoritos_controller.dart';

/// Lista das receitas favoritadas nesta sessão (RF05).
class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key, required this.onExplorar});

  /// Volta para a aba Explorar (usado quando não há favoritos).
  final VoidCallback onExplorar;

  @override
  Widget build(BuildContext context) {
    final favoritos = FavoritosScope.of(context);
    final itens = favoritos.itens;
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: LogoZorbas(),
            ),
            Expanded(
              child: itens.isEmpty
                  ? MensagemEstado(
                      icone: Icons.favorite_border,
                      corIcone: Cores.coracao,
                      titulo: 'Nenhum favorito',
                      mensagem:
                          'Toque no coração de uma receita para encontrá-la aqui.',
                      textoBotao: 'Explorar receitas',
                      onBotao: onExplorar,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      children: [
                        Text('Favoritos',
                            style: texto.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          '${itens.length} ${itens.length == 1 ? 'receita salva' : 'receitas salvas'} nesta sessão.',
                          style: texto.bodyMedium?.copyWith(color: Cores.textoSuave),
                        ),
                        const SizedBox(height: 16),
                        for (final r in itens) ...[
                          ReceitaCard(
                            receita: r,
                            onTap: () => DetalhesReceita.abrir(context, r),
                          ),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          'Toque no coração para remover.',
                          textAlign: TextAlign.center,
                          style: texto.bodySmall?.copyWith(color: Cores.textoSuave),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
