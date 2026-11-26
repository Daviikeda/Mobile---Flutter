# Fotos das receitas

As fotos atuais são do [Pexels](https://www.pexels.com/license/), que permite uso gratuito,
inclusive em apps, sem exigir crédito. Mesmo assim, os créditos estão abaixo.
Para trocar por uma foto real do prato, basta salvar por cima com **o mesmo nome**.

| id | Receita | Arquivo | Origem |
|---|---|---|---|
| 1 | Smash Burger Clássico | `smash-burger.jpg` | [Pexels 4253700](https://www.pexels.com/photo/4253700/) |
| 2 | Cheddar Bacon Burger | `cheddar-bacon-burger.jpg` | [Pexels 9397242](https://www.pexels.com/photo/9397242/) |
| 3 | Burger de Costela | `burger-de-costela.jpg` | [Pexels 18136125](https://www.pexels.com/photo/18136125/) |
| 4 | Picanha na Brasa | `picanha-na-brasa.jpg` | [Pexels 28893439](https://www.pexels.com/photo/28893439/) |
| 5 | Costela Fogo de Chão | `costela-fogo-de-chao.jpg` | [Pexels 36669802](https://www.pexels.com/photo/36669802/) |
| 6 | Linguiça Toscana com Vinagrete | `linguica-toscana.jpg` | [Pexels 34329857](https://www.pexels.com/photo/34329857/) |
| 7 | Coração de Frango no Espeto | `coracao-de-frango.jpg` | [Pexels 36912025](https://www.pexels.com/photo/36912025/) (espetinhos genéricos) |
| 8 | X-Tudo | `x-tudo.jpg` | [Pexels 28736403](https://www.pexels.com/photo/28736403/) |
| 9 | Cachorro-Quente Prensado | `cachorro-quente-prensado.jpg` | [Pexels 29476591](https://www.pexels.com/photo/29476591/) |
| 10 | Bauru | `bauru.jpg` | [Pexels 25048970](https://www.pexels.com/photo/25048970/) |
| 11 | Sanduíche de Pernil | `sanduiche-de-pernil.jpg` | [Pexels 5981144](https://www.pexels.com/photo/5981144/) |

Dicas:
- Formato `.jpg`, de preferência na horizontal ou quadrada, com uns 1000 px de largura e menos de 400 KB.
- A API serve cada foto em `http://localhost:3000/images/NOME.jpg`. Abra esse endereço no navegador para conferir.
- Se faltar alguma foto, o app mostra o ícone da categoria no lugar. Não quebra nada.
- Receita nova: adicione a foto aqui e use `"image": "/images/nome-da-foto.jpg"` no `db.json`.
  Também dá para usar um link completo (`"image": "https://..."`).
