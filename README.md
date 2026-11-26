# Zorba's — Receitas da casa

Aplicativo Flutter que reúne num só lugar as receitas de **lanches, sanduíches e
carnes criadas pelo Zorba**. Dá para explorar a lista, pesquisar pelo nome, ver
ingredientes e modo de preparo, e salvar favoritas.

Os dados vêm de uma **API REST própria** (pasta `api/`), feita com
[json-server](https://github.com/typicode/json-server). Ela segue os mesmos campos
da API DummyJSON Recipes (`id`, `name`, `ingredients`, `instructions`, `image`,
`prepTimeMinutes`, `cookTimeMinutes`, `servings`, `rating`, `mealType`...).

## Funcionalidades

| Requisito | Como foi feito |
|---|---|
| RF01 Tela principal | Logo, banner, campo de busca e listagem. As receitas carregam uma vez no `initState`. |
| RF02 Listagem | Cards com nome, categoria, tempo, dificuldade e nota. Se a imagem não existir ou falhar, aparece um placeholder com o ícone da categoria. Filtro por categoria. |
| RF03 Pesquisa | `GET /recipes?name_like=termo`. Espaços externos são removidos (`trim`), termo vazio é recusado com mensagem, e há os botões "Limpar pesquisa" e "Ver todas as receitas". |
| RF04 Detalhes | Imagem, tempos, porções, tipos de refeição, ingredientes e passos numerados, tudo em `CustomScrollView` para textos longos. |
| RF05 Favoritos | `FavoritosController` (um `ChangeNotifier`) guarda um `Map<id, Receita>`, então não há duplicatas. É compartilhado por `InheritedNotifier` e é a fonte única de verdade. Badge com a contagem na barra inferior. |
| RF06 Carregamento | Lista "esqueleto" animada. O botão "Pesquisar" fica desabilitado durante a busca e respostas antigas são descartadas por um contador de requisições. |
| RF07 Erros | `ApiException` diferencia falta de conexão, timeout, status HTTP de erro e JSON incompatível, com mensagem em português e botão "Tentar novamente". |
| RF08 Sem resultados | Telas distintas para "Nenhum resultado", "Não foi possível carregar" e "Nenhum favorito". |
| RF09 Navegação | A aba Explorar tem um `Navigator` próprio e as abas ficam num `IndexedStack`: abrir detalhes, voltar ou trocar de aba preserva a pesquisa. |

**Decisão sobre o detalhe:** o objeto da listagem já vem completo (ingredientes,
passos, tempos), então ele é reaproveitado na tela de detalhes e não há uma
segunda requisição. O endpoint `/recipes/{id}` existe e está implementado em
`ReceitaApi.buscarPorId`.

## Estrutura

```
api/                     API REST (json-server)
  db.json                receitas (edite aqui para adicionar as do Zorba)
  public/images/         fotos das receitas, servidas pela própria API
lib/
  main.dart              app + FavoritosScope
  core/                  tema, config da API e widgets comuns (estados, logo)
  home/                  shell com barra inferior + tela Explorar
  list/                  card de receita + tela de pesquisa
  receita/               modelo, serviço da API, imagem e tela de detalhes
  favorites/             controller e tela de favoritos
test/                    testes do modelo, da API (MockClient) e dos favoritos
```

## SDK usado

| Ferramenta | Versão |
|---|---|
| Flutter | 3.47.7 (canal stable) |
| Dart | 3.13.5 (`environment: sdk: ^3.13.5`) |
| Android | compileSdk 36, targetSdk 36, minSdk 24 (Android 7.0+) |
| Android NDK | 28.2.13676358 (exigido pelo Flutter no build Android) |
| Node.js | 24.13 (qualquer versão 18+ serve, só para a API) |
| IDE | Android Studio |

## Dependências

**App (pubspec.yaml)**

| Pacote | Versão | Uso |
|---|---|---|
| [`http`](https://pub.dev/packages/http) | ^1.6.0 | Requisições GET para a API |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | 8.0.0 | Fontes Poppins (textos) e Lobster (logo) |
| `cupertino_icons` | ^1.0.8 | Ícones padrão do template |
| `flutter_test` / `flutter_lints` | SDK / ^6.0.0 | Testes e regras de análise (dev) |

**API (api/package.json)**

| Pacote | Versão | Uso |
|---|---|---|
| [`json-server`](https://github.com/typicode/json-server) | 0.17.4 | Transforma o `db.json` numa API REST e serve as fotos |

## Como executar

**Pré-requisitos:** Flutter, Android Studio com um emulador e Node.js instalados.
No Android Studio, instale o NDK em *Settings → Languages & Frameworks → Android SDK →
SDK Tools → Show Package Details → NDK (Side by side) 28.2.13676358*. Sem ele, o
build Android falha com "did not install NDK".

**1. Suba a API** (deixe esse terminal aberto):

```bash
cd api
npm install      # só na primeira vez
npm start        # API em http://localhost:3000/recipes (+ fotos em /images)
```

**2. Rode o app** em outro terminal, na raiz do projeto:

```bash
flutter pub get
flutter run
```

- **Emulador Android:** funciona direto (o app usa `10.0.2.2:3000`, que é o PC visto pelo emulador).
- **Chrome / Windows:** funciona direto (`localhost:3000`).
- **Celular físico** (na mesma rede Wi-Fi do PC):
  `flutter run --dart-define=API_URL=http://IP_DO_PC:3000`

Para ver a tela de erro, basta desligar a API (Ctrl+C) e tocar em "Tentar novamente".

## Endpoints da API

| Método | Rota | Descrição |
|---|---|---|
| GET | `/recipes` | Todas as receitas |
| GET | `/recipes?name_like=burger` | Pesquisa por parte do nome (sem diferenciar maiúsculas) |
| GET | `/recipes/1` | Uma receita (404 se não existir) |
| GET | `/images/x-tudo.jpg` | Foto de uma receita (arquivos de `api/public/images/`) |

## Fotos

As fotos ficam em `api/public/images/` e a própria API as serve. No `db.json`, o
campo `image` guarda um caminho relativo (`"/images/x-tudo.jpg"`) e o app o completa
com o endereço da API. Assim a mesma foto funciona no emulador, no Chrome e no
celular. Um link completo (`"https://..."`) também é aceito. Se a foto não existir
ou falhar, o card mostra o ícone da categoria. Os nomes esperados estão em
`api/public/images/LEIA-ME.md`.

**Créditos:** as fotos atuais são do [Pexels](https://www.pexels.com/license/)
(licença gratuita). O link de cada uma está em `api/public/images/LEIA-ME.md`.

## Testes

```bash
flutter test
```
