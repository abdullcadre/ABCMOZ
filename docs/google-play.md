# ABCMOZ on Google Play

Texts, images and answers for Play Console. Package: `com.abdullcadre.abcmoz`.

## Images

They are in [`docs/play-store`](play-store).

| Image | File | Size |
|---|---|---|
| App icon | `icon-512.png` | 512 × 512 |
| Feature graphic | `feature-graphic-1024x500.png` | 1024 × 500 |
| Phone screenshots | `phone-1.png` to `phone-8.png` | 1080 × 1920 |

The screens in these images were drawn by a simulator that runs the code of the app. Compare them with the phone before publishing. If something is different, take new ones with [`capture-store.ps1`](../B4A/capture-store.ps1).

## Portuguese (Portugal), pt-PT

**App name**

```text
ABCMOZ: Aprender a Brincar
```

**Short description**

```text
Letras, números, jogos e a cultura de Moçambique. Sem internet e sem anúncios.
```

**Full description**

```text
O ABCMOZ ajuda as crianças a aprender a brincar. Tem 42 actividades com letras, números, animais, frutas, música e as províncias de Moçambique. Funciona sem internet e não tem publicidade.

APRENDER
• Letras e números para traçar com o dedo.
• Primeira letra, formar palavras, contar, contas e horas.
• Animais, frutas, formas e cores, com adivinhas.
• Cultura de Moçambique: timbila, chigovia, capulana, batuque e outros.
• O mapa das onze províncias, com os nomes e as capitais.

JOGAR
• Memória, puzzle, labirinto, sombras, o intruso, sequências e mais ou menos.
• Apanha a fruta, balões de letras, apanha o rato e repete a música.
• Dez fases em cada jogo, que ficam mais difíceis aos poucos.

DESAFIOS
• Todos os sapos saltam, menos um. Consegues encontrar? São dez jogos de atenção.
• Quem sumiu entre o antes e o depois? Em que caixa ficou a bola?
• Ilusões ópticas e padrões de números: 2, 4, 6, ?, 10.
• Partilha o desafio em vídeo e vê quem encontra primeiro.

DIVERTIR
• Um papagaio que repete a tua voz.
• Balões para rebentar, bolhas de sabão e fogo-de-artifício.
• Timbila, piano, batuque e uma folha para pintar.

ESTRELAS, MEDALHAS E CERTIFICADOS
Cada fase dá até três estrelas. As estrelas dão medalhas, do bronze ao diamante, e quem termina um jogo recebe um certificado com o seu nome.

PARA OS PAIS
• Sem conta, sem anúncios e sem compras.
• Partilhar um certificado ou apagar o progresso pede a resposta de um adulto.
• Os vídeos dos desafios são criados no telemóvel e nunca mostram o nome da criança.
• O microfone só é usado pelo papagaio. A voz não é guardada nem enviada.

Em português, inglês e francês, com nomes em changana. Tema claro e escuro.

Dúvidas ou problemas: abdullcadre@gmail.com
```

## English (United States), en-US

**App name**

```text
ABCMOZ: Learn and Play
```

**Short description**

```text
Letters, numbers, games and the culture of Mozambique. Offline, with no ads.
```

**Full description**

```text
ABCMOZ helps children learn by playing. It has 42 activities with letters, numbers, animals, fruits, music and the provinces of Mozambique. It works offline and has no ads.

LEARN
• Letters and numbers to trace with a finger.
• First letter, make words, counting, sums and the clock.
• Animals, fruits, shapes and colours, with riddles.
• Culture of Mozambique: timbila, chigovia, capulana, batuque and more.
• The map of the eleven provinces, with their names and capitals.

PLAY
• Memory, puzzle, maze, shadows, odd one out, sequences, and more or less.
• Catch the fruit, letter balloons, catch the mouse and repeat the music.
• Ten levels in each game, harder little by little.

CHALLENGES
• Every frog jumps, except one. Can you find it? Ten games of attention.
• Who vanished between before and after? Which box has the ball?
• Optical illusions and number patterns: 2, 4, 6, ?, 10.
• Share the challenge as a video and see who finds it first.

HAVE FUN
• A parrot that repeats your voice.
• Balloons to pop, soap bubbles and fireworks.
• Timbila, piano, drums and a page to paint.

STARS, MEDALS AND CERTIFICATES
Each level gives up to three stars. Stars earn medals, from bronze to diamond, and finishing a game gives a certificate with the name of the child.

FOR PARENTS
• No account, no ads and no purchases.
• Sharing a certificate or deleting the progress asks for the answer of a grown-up.
• The videos of the challenges are made on the phone and never show the name of the child.
• Only the parrot uses the microphone. The voice is not saved or sent.

In Portuguese, English and French, with names in Changana. Light and dark theme.

Questions or problems: abdullcadre@gmail.com
```

## Release notes

```text
<pt-PT>
Nova aba Desafios, com 10 jogos de atenção: encontra o sapo que não salta, a bola que não gira, quem sumiu, a caixa com a bola, ilusões ópticas e padrões de números. Partilha o desafio em vídeo e vê quem encontra primeiro. Sem internet e sem anúncios.
</pt-PT>
<en-US>
New Challenges tab, with 10 games of attention: find the frog that does not jump, the ball that does not spin, who vanished, the box with the ball, optical illusions and number patterns. Share the challenge as a video and see who finds it first. Offline, with no ads.
</en-US>
```

## Store settings

| Field | Answer |
|---|---|
| Category | Education |
| Email | abdullcadre@gmail.com |
| Website | https://abdullcadre.github.io/abcmoz/ |
| Privacy policy | https://abdullcadre.github.io/abcmoz/privacidade.html |

Publish the site first: the privacy link must work when Google reviews the app.

## App content

These answers describe the code of version 3.2.0. Check them again if the app changes.

| Form | Answer |
|---|---|
| App access | All functionality is available without special access |
| Ads | No ads |
| Target audience | Children: 5 and under, 6 to 8 |
| Data safety: collects or shares user data | No. The app has no internet permission and the voice is only processed on the phone. **The current listing says that data is collected and shared, so this form has to be changed** |
| Advertising ID | Not used |
| Microphone | Used by the talking parrot, after a tap and the permission of Android. Not recorded, not sent |
| Content rating | Educational game. No violence, chat, purchases or shared location |

**Before publishing the version with the challenges:** the videos are shared without the question for grown-ups. Read again the Families policy of Google Play about sharing and social features in apps for children, and answer the content rating again.

## App bundle

1. In B4A, use *Tools > Private Sign Key* and load the **same upload key** of version 2.3.0.
2. Select *Release* and use *Project > Build App Bundle*. The file is `B4A/Objects/ABCMOZ.aab`.
3. The project has `VersionCode` 10. If Play Console already has 10 or higher, use the next number.
4. Before sending it, install it over version 2.3.0 on a phone and confirm that the stars appear.
