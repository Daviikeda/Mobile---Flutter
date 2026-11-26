import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../favorites/favoritos_controller.dart';
import 'receita.dart';
import 'receita_imagem.dart';

/// Tela de detalhes (RF04).
///
/// Decisão: reaproveitamos o objeto completo que já veio na listagem/pesquisa
/// (ele já contém ingredientes, instruções e tempos), evitando uma segunda
/// requisição a /recipes/{id}. O endpoint continua disponível em
/// ReceitaApi.buscarPorId caso seja necessário no futuro.
class DetalhesReceita extends StatelessWidget {
  const DetalhesReceita({super.key, required this.receita});

  final Receita receita;

  /// Indica se já há um detalhe aberto (ou abrindo).
  static bool _aberta = false;

  /// Abre a tela por cima de tudo (sem a barra inferior).
  /// Toques repetidos enquanto ela está aberta são ignorados (RF06),
  /// evitando empilhar o mesmo detalhe duas vezes.
  static Future<void> abrir(BuildContext context, Receita receita) async {
    if (_aberta) return;
    _aberta = true;
    try {
      await Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(builder: (_) => DetalhesReceita(receita: receita)),
      );
    } finally {
      _aberta = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = FavoritosScope.of(context);
    final favorita = favoritos.contem(receita.id);
    final texto = Theme.of(context).textTheme;

    final subtitulo = [
      if (receita.cozinha != null) receita.cozinha!,
      if (receita.dificuldade != null) receita.dificuldade!,
      if (receita.avaliacaoTexto != null)
        'Nota ${receita.avaliacaoTexto!}'
            '${receita.numeroAvaliacoes != null ? ' (${receita.numeroAvaliacoes} avaliações)' : ''}',
    ].join('  •  ');

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: Cores.fundo,
            leading: _BotaoRedondo(
              icone: Icons.arrow_back,
              tooltip: 'Voltar',
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              _BotaoRedondo(
                icone: favorita ? Icons.favorite : Icons.favorite_border,
                cor: favorita ? Cores.coracao : Cores.carvao,
                tooltip: favorita ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                onPressed: () {
                  favoritos.alternar(receita);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text(favorita
                          ? 'Removida dos favoritos'
                          : 'Salva nos favoritos'),
                      duration: const Duration(seconds: 2),
                    ));
                },
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: ReceitaImagem(receita: receita, tamanhoIcone: 110, raio: 0),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receita.nome,
                    style: texto.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  if (subtitulo.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(subtitulo,
                        style: texto.bodyMedium?.copyWith(color: Cores.textoSuave)),
                  ],
                  const SizedBox(height: 20),

                  // Cartões de informação
                  Row(
                    children: [
                      _Info(valor: receita.tempoResumo, rotulo: 'tempo total'),
                      if (receita.porcoes != null) ...[
                        const SizedBox(width: 10),
                        _Info(
                          valor: '${receita.porcoes}',
                          rotulo: receita.porcoes == 1 ? 'porção' : 'porções',
                        ),
                      ],
                      const SizedBox(width: 10),
                      _Info(
                        valor: favorita ? 'Salva' : 'Não salva',
                        rotulo: 'nos favoritos',
                      ),
                    ],
                  ),
                  if (receita.tempoPreparo != null || receita.tempoCozimento != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Preparo: ${receita.tempoPreparo != null ? formatarMinutos(receita.tempoPreparo!) : 'não informado'}'
                      '   •   Cozimento: ${receita.tempoCozimento != null ? formatarMinutos(receita.tempoCozimento!) : 'não informado'}'
                      '${receita.calorias != null ? '   •   ${receita.calorias} kcal/porção' : ''}',
                      style: texto.bodySmall?.copyWith(color: Cores.textoSuave),
                    ),
                  ],

                  if (receita.tiposRefeicao.isNotEmpty || receita.tags.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in receita.tiposRefeicao)
                          _Etiqueta(texto: t, icone: Icons.schedule),
                        for (final t in receita.tags)
                          _Etiqueta(texto: '#$t'),
                      ],
                    ),
                  ],

                  // Ingredientes
                  const SizedBox(height: 28),
                  _TituloSecao(
                    titulo: 'Ingredientes',
                    contador: receita.ingredientes.length,
                  ),
                  const SizedBox(height: 12),
                  if (receita.ingredientes.isEmpty)
                    const _TextoAusente('Ingredientes não informados.')
                  else
                    for (final item in receita.ingredientes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 7),
                              child: Icon(Icons.circle, size: 8, color: Cores.brasa),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(item, style: texto.bodyLarge)),
                          ],
                        ),
                      ),

                  // Modo de preparo (ordem preservada)
                  const SizedBox(height: 28),
                  _TituloSecao(
                    titulo: 'Modo de preparo',
                    contador: receita.instrucoes.length,
                  ),
                  const SizedBox(height: 12),
                  if (receita.instrucoes.isEmpty)
                    const _TextoAusente('Modo de preparo não informado.')
                  else
                    for (var i = 0; i < receita.instrucoes.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: Cores.brasa,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(receita.instrucoes[i],
                                    style: texto.bodyLarge?.copyWith(height: 1.4)),
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Bom apetite!',
                        style: texto.titleMedium?.copyWith(
                          color: Cores.brasa,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.local_fire_department, color: Cores.brasa),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoRedondo extends StatelessWidget {
  const _BotaoRedondo({
    required this.icone,
    required this.onPressed,
    required this.tooltip,
    this.cor = Cores.carvao,
  });

  final IconData icone;
  final VoidCallback onPressed;
  final String tooltip;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.92),
          foregroundColor: cor,
        ),
        onPressed: onPressed,
        icon: Icon(icone),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.valor, required this.rotulo});

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Cores.suave,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              valor,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: texto.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Cores.brasaEscura,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(rotulo,
                style: texto.labelSmall?.copyWith(color: Cores.textoSuave)),
          ],
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.texto, this.icone});

  final String texto;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Cores.borda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icone != null) ...[
            Icon(icone, size: 14, color: Cores.brasa),
            const SizedBox(width: 4),
          ],
          Text(texto, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  const _TituloSecao({required this.titulo, required this.contador});

  final String titulo;
  final int contador;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(titulo,
            style: texto.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(width: 8),
        if (contador > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Cores.suave,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$contador',
                style: texto.labelMedium?.copyWith(
                    color: Cores.brasa, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

class _TextoAusente extends StatelessWidget {
  const _TextoAusente(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(texto,
        style: const TextStyle(color: Cores.textoSuave, fontStyle: FontStyle.italic));
  }
}
