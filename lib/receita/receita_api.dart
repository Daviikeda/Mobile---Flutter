import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import 'receita.dart';

/// Tipos de falha que a interface sabe explicar ao usuário.
enum TipoErroApi { semConexao, tempoEsgotado, status, formato, naoEncontrado }

class ApiException implements Exception {
  const ApiException(this.tipo, [this.detalhe]);

  final TipoErroApi tipo;
  final String? detalhe;

  /// Mensagem em linguagem simples para mostrar na tela.
  String get mensagem => switch (tipo) {
        TipoErroApi.semConexao =>
          'Não foi possível conectar ao servidor. Verifique sua conexão com a internet e tente novamente.',
        TipoErroApi.tempoEsgotado =>
          'O servidor demorou demais para responder. Tente novamente.',
        TipoErroApi.status =>
          'O servidor respondeu com um erro${detalhe != null ? ' ($detalhe)' : ''}. Tente novamente em instantes.',
        TipoErroApi.formato =>
          'Recebemos dados num formato inesperado. Tente novamente mais tarde.',
        TipoErroApi.naoEncontrado => 'Essa receita não foi encontrada.',
      };

  @override
  String toString() => 'ApiException($tipo, $detalhe)';
}

/// Serviço que conversa com a API DummyJSON Recipes.
///
/// Endpoints usados:
///   GET /recipes?limit=0         -> todas as receitas (limit=0 = sem paginação)
///   GET /recipes/search?q=termo  -> pesquisa por nome
///   GET /recipes/{id}            -> uma receita
///
/// As respostas de lista vêm no formato { "recipes": [...], "total": n, ... }.
class ReceitaApi {
  ReceitaApi({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<List<Receita>> listar() async {
    final uri = Uri.parse('$_baseUrl/recipes')
        .replace(queryParameters: {'limit': '0'});
    final corpo = await _get(uri);
    return _converterLista(corpo);
  }

  /// Pesquisa pelo nome. Espaços externos são removidos e termo vazio é recusado.
  Future<List<Receita>> pesquisar(String termo) async {
    final limpo = termo.trim();
    if (limpo.isEmpty) {
      throw ArgumentError('O termo de pesquisa não pode ser vazio.');
    }
    // queryParameters codifica o termo (espaços, acentos, &...) na URL.
    final uri = Uri.parse('$_baseUrl/recipes/search')
        .replace(queryParameters: {'q': limpo, 'limit': '0'});
    final corpo = await _get(uri);
    return _converterLista(corpo);
  }

  Future<Receita> buscarPorId(int id) async {
    final corpo = await _get(Uri.parse('$_baseUrl/recipes/$id'));
    if (corpo is! Map<String, dynamic>) {
      throw const ApiException(TipoErroApi.formato);
    }
    return _converterReceita(corpo);
  }

  // ---------- Internos ----------

  /// Faz o GET, confere o status e decodifica o JSON.
  Future<dynamic> _get(Uri uri) async {
    final http.Response resposta;
    try {
      resposta = await _client.get(uri).timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(TipoErroApi.tempoEsgotado);
    } on http.ClientException catch (e) {
      throw ApiException(TipoErroApi.semConexao, e.message);
    } catch (e) {
      // Qualquer outra falha de rede (ex.: SocketException no Android).
      throw ApiException(TipoErroApi.semConexao, e.toString());
    }

    if (resposta.statusCode == 404) {
      throw const ApiException(TipoErroApi.naoEncontrado);
    }
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      throw ApiException(TipoErroApi.status, 'código ${resposta.statusCode}');
    }

    try {
      // utf8.decode garante acentos corretos (ç, ã, é...).
      return jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      throw const ApiException(TipoErroApi.formato, 'JSON inválido');
    }
  }

  /// Aceita uma lista pura (json-server) ou { "recipes": [...] } (DummyJSON).
  List<Receita> _converterLista(dynamic corpo) {
    final dynamic lista =
        corpo is Map<String, dynamic> ? corpo['recipes'] : corpo;
    if (lista is! List) {
      throw const ApiException(TipoErroApi.formato, 'lista esperada');
    }
    return lista
        .whereType<Map<String, dynamic>>()
        .map(_converterReceita)
        .toList();
  }

  Receita _converterReceita(Map<String, dynamic> json) {
    try {
      return Receita.fromJson(json);
    } on FormatException catch (e) {
      throw ApiException(TipoErroApi.formato, e.message);
    }
  }
}
