import 'package:flutter/material.dart';

import '../core/tema.dart';
import '../core/widgets/estados.dart';
import '../receita/detalhes_receita.dart';
import '../receita/receita.dart';
import '../receita/receita_api.dart';
import 'receita_card.dart';

enum _Status { inicial, carregando, sucesso, erro }

/// Pesquisa remota por nome (RF03), com estados de carregamento (RF06),
/// erro (RF07) e "nenhum resultado" (RF08).
class PesquisaPage extends StatefulWidget {
  const PesquisaPage({super.key, required this.api, this.termoInicial});

  final ReceitaApi api;
  final String? termoInicial;

  @override
  State<PesquisaPage> createState() => _PesquisaPageState();
}

class _PesquisaPageState extends State<PesquisaPage> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.termoInicial ?? '');
  final _foco = FocusNode();

  _Status _status = _Status.inicial;
  List<Receita> _resultados = [];
  ApiException? _erro;
  String? _erroValidacao;

  /// Termo da última pesquisa enviada (mostrado em "Resultados para ...").
  String _termoPesquisado = '';

  /// Cada pesquisa recebe um número. Se uma resposta antiga chegar depois
  /// de uma nova pesquisa, ela é ignorada (evita estado confuso).
  int _requisicaoAtual = 0;

  @override
  void initState() {
    super.initState();
    if ((widget.termoInicial ?? '').trim().isNotEmpty) {
      _pesquisar();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _foco.requestFocus());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _foco.dispose();
    super.dispose();
  }

  Future<void> _pesquisar() async {
    final termo = _controller.text.trim(); // remove espaços externos
    if (termo.isEmpty) {
      setState(() => _erroValidacao = 'Digite um nome para pesquisar.');
      return;
    }
    // Mesmo termo já sendo pesquisado: ignora o clique repetido.
    if (_status == _Status.carregando && termo == _termoPesquisado) return;

    _foco.unfocus();
    final minhaRequisicao = ++_requisicaoAtual;
    setState(() {
      _erroValidacao = null;
      _termoPesquisado = termo;
      _status = _Status.carregando;
      _erro = null;
    });

    try {
      final lista = await widget.api.pesquisar(termo);
      if (!mounted || minhaRequisicao != _requisicaoAtual) return;
      setState(() {
        _resultados = lista;
        _status = _Status.sucesso;
      });
    } on ApiException catch (e) {
      if (!mounted || minhaRequisicao != _requisicaoAtual) return;
      setState(() {
        _erro = e;
        _status = _Status.erro;
      });
    }
  }

  void _limpar() {
    _requisicaoAtual++; // descarta qualquer resposta pendente
    _controller.clear();
    setState(() {
      _status = _Status.inicial;
      _resultados = [];
      _termoPesquisado = '';
      _erroValidacao = null;
    });
    _foco.requestFocus();
  }

  void _alterarPesquisa() {
    _controller.selection =
        TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
    _foco.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final carregando = _status == _Status.carregando;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar receitas'),
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Cores.borda),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nome da receita',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  focusNode: _foco,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _pesquisar(),
                  onChanged: (_) {
                    // Atualiza o botão "x" e limpa o erro ao digitar.
                    setState(() => _erroValidacao = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar pelo nome',
                    prefixIcon: const Icon(Icons.search),
                    errorText: _erroValidacao,
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar',
                            icon: const Icon(Icons.close),
                            onPressed: _limpar,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  // Desabilitado durante a busca: evita cliques repetidos.
                  onPressed: carregando ? null : _pesquisar,
                  child: carregando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white),
                        )
                      : const Text('Pesquisar'),
                ),
              ],
            ),
          ),
          Expanded(child: _conteudo()),
        ],
      ),
    );
  }

  Widget _conteudo() {
    final texto = Theme.of(context).textTheme;

    switch (_status) {
      case _Status.inicial:
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline, color: Cores.mostarda),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Você pode buscar por parte do nome da receita, como "burger" ou "costela".',
                  style: texto.bodyMedium?.copyWith(color: Cores.textoSuave),
                ),
              ),
            ],
          ),
        );

      case _Status.carregando:
        return const SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: CarregandoLista(mensagem: 'Pesquisando…'),
        );

      case _Status.erro:
        return MensagemEstado(
          icone: Icons.wifi_off_rounded,
          titulo: 'A pesquisa falhou',
          mensagem: _erro?.mensagem ?? 'Tente novamente.',
          textoBotao: 'Tentar novamente',
          onBotao: _pesquisar,
        );

      case _Status.sucesso:
        if (_resultados.isEmpty) {
          return MensagemEstado(
            icone: Icons.search_off_rounded,
            titulo: 'Nenhum resultado',
            mensagem:
                'Não encontramos receitas para "$_termoPesquisado". Tente outro termo.',
            textoBotao: 'Alterar pesquisa',
            onBotao: _alterarPesquisa,
            textoLink: 'Ver todas as receitas',
            onLink: () => Navigator.pop(context),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'Resultados para "$_termoPesquisado"',
              style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              '${_resultados.length} ${_resultados.length == 1 ? 'receita encontrada' : 'receitas encontradas'} • toque para ver o preparo.',
              style: texto.bodySmall?.copyWith(color: Cores.textoSuave),
            ),
            const SizedBox(height: 14),
            for (final r in _resultados) ...[
              ReceitaCard(
                receita: r,
                onTap: () => DetalhesReceita.abrir(context, r),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _limpar,
              icon: const Icon(Icons.close),
              label: const Text('Limpar pesquisa'),
            ),
          ],
        );
    }
  }
}
