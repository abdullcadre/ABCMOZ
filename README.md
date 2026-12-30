<p align="center">
  <a href="https://abdullcadre.github.io/"><img src="docs/images/banner.png" alt="ABCMOZ: learn and play, from Mozambique. Android app made with B4A. By Abdul Cadre." width="100%"></a>
</p>

<p align="center">
  Created by <a href="https://abdullcadre.github.io/"><strong>Abdul Cadre</strong></a>, software developer, lecturer and ICT trainer in Mozambique<br>
  <a href="https://abdullcadre.github.io/">Portfolio</a> &middot; <a href="https://www.linkedin.com/in/abdullcadre">LinkedIn</a> &middot; <a href="mailto:abdullcadre@gmail.com">Email</a>
</p>

# ABCMOZ

ABCMOZ is an Android app for young children to learn by playing: letters, numbers, animals, fruits, and the culture and provinces of Mozambique. It has 42 activities, works offline, has no ads, and speaks Portuguese, English and French, with item names in Changana.

**[ABCMOZ on Google Play](https://play.google.com/store/apps/details?id=com.abdullcadre.abcmoz)**

It is written in [B4A](https://www.b4x.com/b4a.html) and uses only the libraries that come with it.

![Home, letters, animals and dark theme](docs/images/app.png)

![Puzzle, maze, talking parrot and timbila](docs/images/games.png)

## Contents

- [Activities](#activities)
- [Levels, stars and trophies](#levels-stars-and-trophies)
- [For parents](#for-parents)
- [Colours](#colours)
- [Building](#building)
- [Repository structure](#repository-structure)
- [Adding content](#adding-content)
- [Updating from 2.3.0](#updating-from-230)
- [Roadmap](#roadmap)
- [Privacy](#privacy)
- [Author and credits](#author-and-credits)

## Activities

| Learn | Play | Challenges | Have fun |
|---|---|---|---|
| Letters (26 to trace) | Memory | Who is not jumping? | Pop the balloons |
| Numbers (0 to 20 to trace) | Puzzle | Which ball is still? | Talking parrot |
| First letter | Maze | Which spins left? | Bubbles |
| Make words | Catch the fruit | Who is not flying? | Timbila |
| Counting | Letter balloons | Who goes the other way? | Drums |
| Sums | Catch the mouse | Which is different? | Paint |
| Animals | Shadows | Who vanished? | Fireworks |
| Fruits | Odd one out | Where is the ball? | Piano |
| Shapes | What comes next? | Optical illusion | |
| Colours | More or less | Which number is missing? | |
| Clock | Repeat the music | | |
| Culture | | | |
| Provinces | | | |

The challenges are games of attention. In six of them, 42 to 54 things move, and only one is different. The others are two pictures to compare, a ball hidden in one of up to five boxes, optical illusions and number patterns. The movement depends only on a number, the seed, and on the time, and repeats every 12 seconds.

A challenge can be shared as a video, made on the phone and without internet (MP4, 1080 x 1920, or 720 x 1280 in weaker phones, 30 frames per second, 12 seconds). The video of the answer only opens after the child finds it. The name of the child is never in the video.

## Levels, stars and trophies

- Letters and numbers have one level for each sign, always open. The other 32 games have ten levels, and each one opens when the level before has a star.
- Each level gives one to three stars. A mistake never ends the game. In the challenges, the help costs one star, and the next level starts after a few seconds, so that the answer is seen.
- Stars earn five medals: bronze (15), silver (60), gold (150), platinum (350) and diamond (700).
- Finishing every level of a game gives a certificate with the name of the child, ready to share.

## For parents

- A multiplication question protects the sharing of certificates and the deleting of the progress. The videos of the challenges are shared without it, because they have nothing about the child. The links in About open directly.
- The app asks for the name of the child on the first start and, while it is empty, once each time the app is used. It is optional and only used in the certificates.
- After some levels, the app asks for a review on Google Play, at most twice. It can be refused.
- The voice, the sounds, the language and the theme are changed in Settings.
- The talking parrot asks for the microphone only when its button is tapped. The voice is repeated from memory and is never saved or sent.

## Colours

The app uses the palette of [LoteDoc](https://github.com/abdullcadre/LoteDoc).

| Use | Light | Dark |
|---|---|---|
| Primary | `#DE3A1F` | `#DE3A1F` |
| Accent text | `#CF3318` | `#FF7A45` |
| Background | `#F5F5FA` | `#16191D` |
| Cards | `#FFFFFF` | `#282D33` |
| Text | `#26262B` | `#F5F6F7` |
| Right answer | `#1FA855` | `#1FA855` |
| Stars | `#F4B400` | `#F4B400` |

## Building

You need B4A 13.7 or later. The app runs on Android 7 (API 24) or later and targets Android 16 (API 36).

1. Clone the repository.
2. Open `B4A/ABCMOZ.b4a`.
3. Connect a phone with B4A-Bridge or USB, and press **F5**.

Libraries, all included with B4A: Core, XUI, B4XPages, JavaObject, Phone, RuntimePermissions, FileProvider, SQL and KeyValueStore2. The last two are only used to read the progress of version 2.3.0. There are no layout files: the screens are built in code.

## Repository structure

```
ABCMOZ/
├── B4A/
│   ├── ABCMOZ.b4a             Project, manifest and main activity
│   ├── B4XMainPage.bas        Home, tabs and side menu
│   ├── LevelsPage.bas         Levels and stars of a game
│   ├── GameShell.bas          Frame of every game: title, progress, question and result
│   ├── Games.bas              List of the activities
│   ├── QuizPage.bas, QuizMaker.bas    The twelve question games
│   ├── TracePage.bas          Letters and numbers
│   ├── WordPage.bas           Make words
│   ├── MapPage.bas            Provinces
│   ├── MemoryPage.bas, PuzzlePage.bas, MazePage.bas
│   ├── ArcadePage.bas         Balloons, bubbles, fruit and mouse
│   ├── ChallengePage.bas, ChallengeScene.bas    The challenges, and the drawing of them
│   ├── SharePage.bas, ChallengeVideo.bas        Sharing of a challenge, and the making of its video
│   ├── MusicPage.bas          Timbila, piano, drums and repeat the music
│   ├── TalkPage.bas, PaintPage.bas, FireworksPage.bas
│   ├── TrophiesPage.bas       Medals and certificates
│   ├── SettingsPage.bas, AboutPage.bas
│   ├── LearnItems.bas         Names and riddles
│   ├── Progress.bas           Stars, and the import from 2.3.0
│   ├── Sounds.bas             Short sounds and voice
│   ├── UIKit.bas, Theme.bas, Lang.bas, Prefs.bas
│   ├── icon/                  Layers of the launcher icon
│   └── Files/                 Pictures, sounds, fonts and texts
├── docs/                      Pictures of this page, texts and images for Google Play
├── licenses/                  Licences of the fonts and icons
└── PRIVACY.md
```

## Adding content

- **A challenge**: add a line in `Games.bas`, its picture `g_id.png`, and its pictures, texts and movement in `ChallengeScene.bas`.
- **An item** (animal, fruit, thing...): add a line to `Files/content.txt` and its picture, `id.png`, 288 x 288. For the shadows game, add `sh_id.png` too.
- **A question game**: add a line in `Games.bas`, its picture `g_id.png`, and its questions in `QuizMaker.bas`.
- **A language**: copy `lang_pt.txt`, translate the right side of each line, add the names to `content.txt`, and the language to `LearnItems.bas` and `SettingsPage.bas`.

`content.txt` has one item in each line: `id|category|extra|name pt|en|fr|ch|riddle pt|en|fr|ch`. An empty text falls back to Portuguese.

## Updating from 2.3.0

The package name is the same, so the app updates the one already installed. In the first start, `Progress.bas` reads the old database: letters and numbers that were complete get three stars, and the other games open the same share of levels. The name and the language are kept.

## Roadmap

- [x] Rebuilt from the start, with 31 activities (3.0.0)
- [x] Realistic pictures, piano, timbila like the real one, the 11 provinces (3.1.0)
- [x] Challenges, ten games of attention that can be shared as a video (3.2.0)
- [ ] Interface in Changana, reviewed by a native speaker
- [ ] Recorded voices, starting with Changana
- [ ] More than one child on the same phone

## Privacy

ABCMOZ has no account, no ads and no internet permission. The full text is in the [privacy policy](PRIVACY.md).

## Author and credits

Developed by **Abdul Cadre Hassamo**: [abdullcadre.github.io](https://abdullcadre.github.io/).

- Pictures: made for this app with [FLUX.2 klein 4B](https://huggingface.co/black-forest-labs/FLUX.2-klein-4B) (Apache 2.0). The pictures of the culture game (except the timbila), mafura and malambe come from the earlier versions of the app
- Map: [Natural Earth](https://www.naturalearthdata.com/) (public domain). City of Maputo: INE and OCHA, by [geoBoundaries](https://www.geoboundaries.org/) (CC BY 3.0 IGO)
- Icons: [Lucide](https://lucide.dev), [ISC License](licenses/Lucide-ISC.txt)
- Fredoka: [SIL Open Font License 1.1](licenses/Fredoka-OFL.txt)
- Map: [Natural Earth](https://www.naturalearthdata.com), public domain
- Sounds: made for this app
