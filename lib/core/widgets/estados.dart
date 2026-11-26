import 'package:flutter/material.dart';

import '../tema.dart';

/// Tela de mensagem centralizada: usada para erro, sem resultados
/// e favoritos vazios. Cada caso tem ícone e textos próprios (RF08).
class MensagemEstado extends StatelessWidget {
  const MensagemEstado({
    super.key,
    required this.icone,
    required this.titulo,
    required this.mensagem,
    this.textoBotao,
    this.onBotao,
    this.textoLink,
    this.onLink,
    this.corIcone = Cores.brasa,
  });

  final IconData icone;
  final String titulo;
  final String mensagem;
  final String? textoBotao;
  final VoidCallback? onBotao;
  final String? textoLink;
  final VoidCallback? onLink;
  final Color corIcone;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 108,
              height: 108,
              decoration: const BoxDecoration(
                color: Cores.suave,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, size: 48, color: corIcone),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            titulo,
            style: texto.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            mensagem,
            style: texto.bodyLarge?.copyWith(color: Cores.textoSuave),
          ),
          if (textoBotao != null) ...[
            const SizedBox(height: 32),
            FilledButton(onPressed: onBotao, child: Text(textoBotao!)),
          ],
          if (textoLink != null) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton(onPressed: onLink, child: Text(textoLink!)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lista "esqueleto" pulsando enquanto as receitas carregam (RF06).
class CarregandoLista extends StatefulWidget {
  const CarregandoLista({super.key, this.mensagem = 'Carregando receitas…'});

  final String mensagem;

  @override
  State<CarregandoLista> createState() => _CarregandoListaState();
}

class _CarregandoListaState extends State<CarregandoLista>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FadeTransition(
          opacity: Tween(begin: 0.45, end: 1.0).animate(_anim),
          child: Column(
            children: [
              for (var i = 0; i < 3; i++) ...[
                const _CardFantasma(),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              widget.mensagem,
              style: const TextStyle(color: Cores.textoSuave),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardFantasma extends StatelessWidget {
  const _CardFantasma();

  @override
  Widget build(BuildContext context) {
    Widget barra(double largura) => Container(
          width: largura,
          height: 12,
          decoration: BoxDecoration(
            color: Cores.suave,
            borderRadius: BorderRadius.circular(6),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Cores.suave,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                barra(70),
                const SizedBox(height: 10),
                barra(double.infinity),
                const SizedBox(height: 10),
                barra(120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
