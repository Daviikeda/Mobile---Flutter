import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets/estados.dart';
import '../core/widgets/logo.dart';
import '../list/pesquisa_page.dart';
import '../list/receita_card.dart';
import '../receita/detalhes_receita.dart';
import '../receita/receita.dart';
import '../receita/receita_api.dart';

enum _Status { carregando, sucesso, erro }

/// Tela principal (RF01) com a listagem (RF02) e acesso à pesquisa (RF03).
class ExplorarPage extends StatefulWidget {
  const ExplorarPage({super.key, required this.api});

  final ReceitaApi api;

  @override
  State<ExplorarPage> createState() => _ExplorarPageState();
}

class _ExplorarPageState extends State<ExplorarPage> {
  final _buscaController = TextEditingController();
  String? _erroBusca;

  _Status _status = _Status.carregando;
  List<Receita> _receitas = [];
  ApiException? _erro;

  /// Tipo de refeição escolhido nos chips (null = todas).
  String? _tipo;

  @override
  void initState() {
    super.initState();
    // Carrega UMA vez ao abrir (e não a cada build).
    _carregar();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  bool _carregando = false;

  Future<void> _carregar() async {
    // Evita disparar duas cargas ao mesmo tempo (cliques repetidos).
    if (_carregando) return;
    _carregando = true;
    setState(() {
      _status = _Status.carregando;
      _erro = null;
    });

    try {
      final lista = await widget.api.listar();
      if (!mounted) return;
      setState(() {
        _receitas = lista;
        _status = _Status.sucesso;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e;
        _status = _Status.erro;
      });
    } finally {
      _carregando = false;
    }
  }

  /// Evita abrir a pesquisa duas vezes com toques repetidos (RF06).
  bool _pesquisaAberta = false;

  Future<void> _abrirPesquisa() async {
    if (_pesquisaAberta) return;
    final termo = _buscaController.text.trim();
    if (termo.isEmpty) {
      setState(() => _erroBusca = 'Digite um nome para pesquisar.');
      return;
    }
    setState(() => _erroBusca = null);
    FocusScope.of(context).unfocus();
    _pesquisaAberta = true;
    try {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PesquisaPage(api: widget.api, termoInicial: termo),
      ));
    } finally {
      _pesquisaAberta = false;
    }
  }

  /// Tipos de refeição presentes nas receitas, em ordem alfabética.
  List<String> get _tipos {
    final set = <String>{};
    for (final r in _receitas) {
      set.addAll(r.tiposRefeicao);
    }
    return set.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: Cores.brasa,
          onRefresh: _carregar,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ---------- Cabeçalho ----------
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LogoZorbas(),
                      const SizedBox(height: 20),
                      const _Banner(),
                      const SizedBox(height: 24),
                      Text('Receitas',
                          style: texto.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Pesquise uma receita pelo nome.',
                          style: texto.bodyMedium
                              ?.copyWith(color: Cores.textoSuave)),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _buscaController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _abrirPesquisa(),
                        onChanged: (_) {
                          if (_erroBusca != null) setState(() => _erroBusca = null);
                        },
                        decoration: InputDecoration(
                          hintText: 'Buscar pelo nome',
                          prefixIcon: const Icon(Icons.search),
                          errorText: _erroBusca,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _abrirPesquisa,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar receitas'),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),

              // ---------- Conteúdo conforme o estado ----------
              ..._conteudo(texto),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _conteudo(TextTheme texto) {
    switch (_status) {
      case _Status.carregando:
        return const [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: CarregandoLista()),
          ),
        ];

      case _Status.erro:
        return [
          SliverToBoxAdapter(
            child: MensagemEstado(
              icone: Icons.wifi_off_rounded,
              titulo: 'Não foi possível carregar as receitas.',
              mensagem: _erro?.mensagem ?? 'Tente novamente.',
              textoBotao: 'Tentar novamente',
              onBotao: _carregar,
            ),
          ),
        ];

      case _Status.sucesso:
        if (_receitas.isEmpty) {
          return const [
            SliverToBoxAdapter(
              child: MensagemEstado(
                icone: Icons.menu_book_outlined,
                titulo: 'Nenhuma receita cadastrada',
                mensagem: 'O caderno de receitas ainda está vazio.',
              ),
            ),
          ];
        }

        final lista = _tipo == null
            ? _receitas
            : _receitas.where((r) => r.tiposRefeicao.contains(_tipo)).toList();

        return [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Receitas disponíveis',
                      style: texto.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text('Selecione uma receita para ver o preparo.',
                      style: texto.bodySmall?.copyWith(color: Cores.textoSuave)),
                ],
              ),
            ),
          ),
          // Filtro por tipo de refeição
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('Todas (${_receitas.length})'),
                    selected: _tipo == null,
                    onSelected: (_) => setState(() => _tipo = null),
                  ),
                  for (final c in _tipos) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(c),
                      selected: _tipo == c,
                      onSelected: (_) => setState(() => _tipo = c),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: lista.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => ReceitaCard(
                receita: lista[i],
                onTap: () => DetalhesReceita.abrir(context, lista[i]),
              ),
            ),
          ),
        ];
    }
  }
}

/// Banner de boas-vindas com a ideia do app.
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Cores.brasaEscura, Cores.brasa, Color(0xFFD9622B)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Receitas do mundo',
                  style: texto.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pratos de várias cozinhas, com ingredientes e modo de preparo, num só lugar.',
                  style: texto.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.ramen_dining,
              size: 64, color: Colors.white.withValues(alpha: 0.9)),
        ],
      ),
    );
  }
}
