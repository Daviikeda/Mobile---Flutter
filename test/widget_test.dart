import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:projeto_final/favorites/favoritos_controller.dart';
import 'package:projeto_final/receita/detalhes_receita.dart';
import 'package:projeto_final/receita/receita.dart';
import 'package:projeto_final/receita/receita_api.dart';

void main() {
  group('Receita.fromJson', () {
    test('lê campos completos e calcula o tempo total', () {
      final r = Receita.fromJson({
        'id': 1,
        'name': 'Smash Burger',
        'ingredients': ['pão', 'carne'],
        'instructions': ['grelhar', 'montar'],
        'prepTimeMinutes': 10,
        'cookTimeMinutes': 65,
        'servings': 2,
        'rating': 5, // int, não double
        'mealType': ['Jantar'],
      });
      expect(r.nome, 'Smash Burger');
      expect(r.avaliacao, 5.0);
      expect(r.tempoTotal, 75);
      expect(r.tempoResumo, '1h 15min');
      expect(r.avaliacaoTexto, '5,0 / 5');
    });

    test('trata ausências sem inventar zero', () {
      final r = Receita.fromJson({'id': 2, 'prepTimeMinutes': 15, 'servings': 0});
      expect(r.nome, 'Receita sem nome');
      expect(r.ingredientes, isEmpty);
      expect(r.tempoTotal, isNull);
      expect(r.tempoResumo, '15 min (preparo)');
      expect(r.porcoes, isNull);
      expect(r.imagem, isNull);
    });

    test('aceita mealType como texto único', () {
      final r = Receita.fromJson({'id': 3, 'mealType': 'Lanche'});
      expect(r.tiposRefeicao, ['Lanche']);
    });

    test('lê campos extras da DummyJSON e valida a imagem', () {
      final r = Receita.fromJson({
        'id': 1,
        'cuisine': 'Brazilian',
        'caloriesPerServing': 300,
        'reviewCount': 98,
        'image': 'https://cdn.dummyjson.com/recipe-images/1.webp',
      });
      final invalida = Receita.fromJson({'id': 2, 'image': 'ftp://x/y.jpg'});
      expect(r.cozinha, 'Brazilian');
      expect(r.calorias, 300);
      expect(r.numeroAvaliacoes, 98);
      expect(r.imagem, 'https://cdn.dummyjson.com/recipe-images/1.webp');
      expect(invalida.imagem, isNull);
    });

    test('recusa objeto sem id', () {
      expect(() => Receita.fromJson({'name': 'x'}), throwsFormatException);
    });
  });

  group('ReceitaApi', () {
    ReceitaApi apiCom(http.Response Function(http.Request) resposta) =>
        ReceitaApi(
          baseUrl: 'http://teste',
          client: MockClient((req) async => resposta(req)),
        );

    test('lista receitas no formato da DummyJSON', () async {
      late Uri chamada;
      final api = apiCom((req) {
        chamada = req.url;
        return http.Response(
            jsonEncode({'recipes': [{'id': 1, 'name': 'A'}], 'total': 1}), 200);
      });
      expect((await api.listar()).single.nome, 'A');
      expect(chamada.path, '/recipes');
      expect(chamada.queryParameters['limit'], '0');
    });

    test('pesquisa usa /recipes/search e remove espaços externos', () async {
      late Uri chamada;
      final api = apiCom((req) {
        chamada = req.url;
        return http.Response('{"recipes": [], "total": 0}', 200);
      });
      final resultado = await api.pesquisar('  pizza  ');
      expect(chamada.path, '/recipes/search');
      expect(chamada.queryParameters['q'], 'pizza');
      expect(resultado, isEmpty);
    });

    test('recusa pesquisa vazia', () {
      final api = apiCom((_) => http.Response('[]', 200));
      expect(() => api.pesquisar('   '), throwsArgumentError);
    });

    test('status de erro vira ApiException(status)', () async {
      final api = apiCom((_) => http.Response('erro', 500));
      expect(
        api.listar(),
        throwsA(isA<ApiException>().having((e) => e.tipo, 'tipo', TipoErroApi.status)),
      );
    });

    test('corpo incompatível vira ApiException(formato)', () async {
      final api = apiCom((_) => http.Response('<html>', 200));
      expect(
        api.listar(),
        throwsA(isA<ApiException>().having((e) => e.tipo, 'tipo', TipoErroApi.formato)),
      );
    });

    test('falha de rede vira ApiException(semConexao)', () async {
      final api = ReceitaApi(
        baseUrl: 'http://teste',
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(
        api.listar(),
        throwsA(isA<ApiException>().having((e) => e.tipo, 'tipo', TipoErroApi.semConexao)),
      );
    });
  });

  testWidgets('toque duplo abre o detalhe só uma vez (RF06)', (tester) async {
    const receita = Receita(id: 1, nome: 'X-Tudo');
    await tester.pumpWidget(FavoritosScope(
      controller: FavoritosController(),
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => DetalhesReceita.abrir(context, receita),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('abrir'));
    await tester.tap(find.text('abrir'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(DetalhesReceita, skipOffstage: false), findsOneWidget);

    // Depois de voltar, dá para abrir de novo normalmente.
    Navigator.of(tester.element(find.byType(DetalhesReceita))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(DetalhesReceita), findsOneWidget);
  });

  test('favoritos não duplicam e podem ser removidos', () {
    final fav = FavoritosController();
    const r = Receita(id: 1, nome: 'A');
    fav.alternar(r);
    fav.alternar(const Receita(id: 1, nome: 'A (cópia)'));
    expect(fav.quantidade, 0); // segundo toque no mesmo id remove
    fav.alternar(r);
    expect(fav.contem(1), isTrue);
    fav.remover(1);
    expect(fav.itens, isEmpty);
  });
}
