# Zorba's — Aplicativo de Receitas

Aplicativo Flutter para descobrir receitas, pesquisar pelo nome, ler ingredientes e
modo de preparo e salvar favoritas durante a sessão.

Os dados vêm da API pública **[DummyJSON Recipes](https://dummyjson.com/docs/recipes)**.
Como o enunciado permite, os textos das receitas aparecem em inglês, do jeito que a API envia.

## Funcionalidades

| Requisito | Como foi feito |
|---|---|
| RF01 Tela principal | Logo, banner, campo de busca e listagem. As receitas carregam uma vez no `initState`. |
| RF02 Listagem | Cards com foto, nome, cozinha, tempo, dificuldade e nota. Se a imagem não existir ou falhar, aparece um placeholder com ícone. Filtro por tipo de refeição e rolagem. |
| RF03 Pesquisa | `GET /recipes/search?q=termo`. Espaços externos são removidos (`trim`), termo vazio é recusado com mensagem, e há os botões "Limpar pesquisa" e "Ver todas as receitas". |
| RF04 Detalhes | Foto, cozinha, dificuldade, nota e nº de avaliações, tempos, porções, calorias, tipos de refeição, tags, ingredientes e passos numerados, tudo em `CustomScrollView` para textos longos. |
| RF05 Favoritos | `FavoritosController` (um `ChangeNotifier`) guarda um `Map<id, Receita>`, então não há duplicatas. É compartilhado por `InheritedNotifier` e é a fonte única de verdade entre as telas. Badge com a contagem na barra inferior. |
| RF06 Carregamento | Lista "esqueleto" animada. O botão "Pesquisar" fica desabilitado durante a busca, respostas antigas são descartadas por um contador de requisições, e toques duplos não abrem a mesma tela duas vezes. |
| RF07 Erros | `ApiException` diferencia falta de conexão, timeout, status HTTP de erro e JSON incompatível, com mensagem em português e botão "Tentar novamente". |
| RF08 Sem resultados | Telas distintas para "Nenhum resultado", "Não foi possível carregar" e "Nenhum favorito". |
| RF09 Navegação | A aba Explorar tem um `Navigator` próprio e as abas ficam num `IndexedStack`: abrir detalhes, voltar ou trocar de aba preserva a pesquisa. |

## Uso da API

| Endpoint | Uso no app |
|---|---|
| `GET https://dummyjson.com/recipes?limit=0` | Listagem (`limit=0` traz todas as receitas, sem paginação) |
| `GET https://dummyjson.com/recipes/search?q=termo` | Pesquisa por nome |
| `GET https://dummyjson.com/recipes/{id}` | Disponível em `ReceitaApi.buscarPorId` |

**Decisão sobre o detalhe:** a resposta da listagem e da pesquisa já traz o objeto
completo (ingredientes, instruções, tempos etc.). Por isso a tela de detalhes
reaproveita esse objeto e não faz uma segunda requisição a `/recipes/{id}`.

**Tratamento dos campos** (em `lib/receita/receita.dart`):

- `id` é obrigatório e é a chave dos favoritos. Uma receita sem `id` é recusada como corpo incompatível.
- `name` ausente vira "Receita sem nome". Nomes longos são cortados com reticências nos cards.
- `ingredients` e `instructions` ausentes mostram um aviso. A ordem dos passos é preservada.
- `image` ausente, inválida ou com falha de carregamento mostra a alternativa visual.
- `prepTimeMinutes` / `cookTimeMinutes`: o total só é calculado quando os dois existem. Ausência aparece como "não informado", nunca como zero.
- `servings` e `caloriesPerServing` só aparecem quando são maiores que zero.
- `rating` é lido como `num` (aceita `5` ou `4.6`).
- `mealType` é tratado como lista. Se vier um texto único, vira uma lista de 1 item.

## Estrutura

```
lib/
  main.dart              app + FavoritosScope
  core/                  tema, config da API e widgets comuns (estados, logo)
  home/                  shell com barra inferior + tela Explorar
  list/                  card de receita + tela de pesquisa
  receita/               modelo, serviço da API, imagem e tela de detalhes
  favorites/             controller e tela de favoritos
test/                    testes do modelo, da API (MockClient), dos favoritos e do toque duplo
```

## SDK usado

| Ferramenta | Versão |
|---|---|
| Flutter | 3.47.7 (canal stable) |
| Dart | 3.13.5 (`environment: sdk: ^3.13.5`) |
| Android | compileSdk 36, targetSdk 36, minSdk 24 (Android 7.0+) |
| Android NDK | 28.2.13676358 (exigido pelo Flutter no build Android) |
| IDE | Android Studio |

## Dependências

| Pacote | Versão | Uso |
|---|---|---|
| [`http`](https://pub.dev/packages/http) | ^1.6.0 | Requisições GET para a DummyJSON |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | 8.0.0 | Fontes Poppins (textos) e Lobster (logo) |
| `cupertino_icons` | ^1.0.8 | Ícones padrão do template |
| `flutter_test` / `flutter_lints` | SDK / ^6.0.0 | Testes e regras de análise (dev) |

## Como executar

**Pré-requisitos:** Flutter e Android Studio com um emulador, e acesso à internet.
No Android Studio, instale o NDK em *Settings → Languages & Frameworks → Android SDK →
SDK Tools → Show Package Details → NDK (Side by side) 28.2.13676358*. Sem ele, o
build Android falha com "did not install NDK".

```bash
flutter pub get
flutter run
```

No Android Studio: abra a pasta do projeto, escolha o emulador no seletor de
dispositivos e clique em ▶ Run.

Para ver a tela de erro, desligue a internet do emulador (modo avião) e toque em
"Tentar novamente".

## Testes

```bash
flutter test
```
