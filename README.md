# Dyondza u Tlanga (Learn and Play)

![Status](https://img.shields.io/badge/Status-In--Development-orange?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Android-green?style=for-the-badge)
![Languages](https://img.shields.io/badge/Languages-PT%20%7C%20EN%20%7C%20FR%20%7C%20Changana-blue?style=for-the-badge)

**Dyondza u Tlanga** ("Learn and Play" in Changana) is an educational Android app for early childhood learning in the Mozambican context. Built with **B4X (B4A)**, it combines short games with local cultural content to support literacy, numeracy and national identity.

## 🌟 Features

| Module | Game type | What the child does |
| :--- | :--- | :--- |
| **Letters** (A–Z) | Trace | Traces each letter on screen; letters unlock one by one. |
| **Numbers** (1–20) | Trace | Traces each number; same unlock grid as letters. |
| **Shapes** | Multiple choice | Recognises circle, square, triangle, hexagon, pentagon, trapezoid… |
| **Fruits** | Multiple choice | Recognises common and local fruits (mafura, malambe…). |
| **Animals** | Spelling | Spells the animal's name with an on-screen keyboard. |
| **Culture** | Multiple choice | Flag, emblem, capulana and traditional instruments (timbila, chigovia…). |
| **Provinces** | Map | Finds each province of Mozambique on the map. |
| **Math** | Number keyboard | Solves addition, subtraction, multiplication and division (new random sums every time). |
| **Colors** | Multiple choice | Names the colour shown in a big swatch. |
| **Counting** | Number cards | Counts 1–9 fruits (tapping each fruit says the running count) and picks the number. |
| **Memory** | Pairs | Finds matching animal pairs across 4 levels (2, 3, 4 and 6 pairs). |

Also included:

* **4 languages:** Portuguese (pt-PT), English, French and Changana, switched from the flag button.
* **Voice:** the app reads letters, words and hints aloud (Android Text-to-Speech; Changana falls back to Portuguese).
* **Hints and riddles** for every item.
* **Certificates:** generated automatically when a category is completed, and can be shared.
* **Grown-ups check:** a simple maths question before anything leaves the app (sharing), as required for family apps on Google Play.
* Child profile (name and gender), music/effects/volume settings.

## 🛠 Tech Stack

* **Language:** B4X (B4A), using **B4XPages**.
* **Data:** SQLite. Content and progress in `oaaaa.db` (versioned with `PRAGMA user_version`), settings in `settings.db` (KeyValueStore), translations in `Files/loca1.db`.
* **Audio:** `SoundPool` for short effects, one `MediaPlayer` for music, `TTS` for voice.
* **Target:** Android 5.0+ (minSdk 21), targetSdk 35.

## 📁 Project Structure

```text
ABCMOZ/
├── B4XMainPage.bas      # Splash + first-run profile
├── Utils.bas            # UI helpers, system bars, audio, certificate, generators
├── Localizator.bas      # Translations (loca1.db) with Portuguese fallback
├── ASDraw.bas           # Drawing canvas (trace games)
├── mTextRecognizer.bas  # Compares the child's drawing with the model
├── RippleButton.bas
└── B4A/
    ├── ABCMOZ.b4a       # B4A project
    ├── Starter.bas      # Database, migrations, settings, audio, voice
    ├── AC_Home.bas      # Home (games, profile, about)
    ├── AC_LetterGrid.bas# Letters/numbers unlock grid
    ├── GameEngine.bas   # Universal engine: TRACE, CHOICE, MAP, SPELLING, MATH
    ├── GameShell.bas    # Shared frame for code-built games (header, progress, feedback, completion)
    ├── ColorGame.bas, CountingGame.bas, MemoryGame.bas  # Games built entirely in code
    ├── AC_ChoiceInput.bas, AC_WordGameView.bas, AC_ImageProcessor.bas, AC_VisualEffects.bas, as_drag.bas
    └── Files/           # Layouts (.bal), images, sounds, fonts, loca1.db
```

## 🎮 Adding a code-built game

1. Create a class with `B4XPage_Created`, `B4XPage_Appear` and a public `StartSession`, and draw the game inside `Shell.Content` (see `ColorGame.bas`).
2. Seed its items in a new `Starter.MigrateDatabase` step (one item = one point of progress).
3. Register the page in `B4XMainPage.InitializeNavigationPages` as `"<category>_game"`, add the card in `Utils.FillGameList` and the category to `AC_Home.HandleGameSelection`.
4. Add the `game_`, `title_`, `quest_` and `achieve_` translation keys to `loca1.db`.

## ➕ Adding content

1. Add the item in `Starter.MigrateDatabase` inside a new `If v < N` step, and raise `DB_VERSION`.
2. Add the translations to `Files/loca1.db` (table `data`: `key`, `lang`, `value`): the item name (lower-case key) and `hint_<name>`.
3. Put the image in `Files/` named after the item without accents (e.g. `hexagono.png`).

## 👨‍💻 Author

**Abdul Cadre**
* B4X Forum: [@Abdullcadre](https://www.b4x.com/android/forum/members/abdull-cadre.115614/)
* GitHub: [abdullcadre](https://github.com/abdullcadre)

---
*Developed with ❤️ for the children of Mozambique.*
