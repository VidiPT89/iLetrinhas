<p align="center"><img src="docs/icon.png" width="160" alt="iLetrinhas app icon"></p>

# 🐱 iLetrinhas

> Letters, syllables, stories and sums, one small step a day. A friendly Iberian lynx cub teaches children aged 4 to 8 to read, write and count in European Portuguese, on iPhone and iPad.

[![Report Bug](https://img.shields.io/badge/Report-Bug-red)](https://github.com/VidiPT89/iLetrinhas/issues) [![Request Feature](https://img.shields.io/badge/Request-Feature-blue)](https://github.com/VidiPT89/iLetrinhas/issues)

<p align="center">
  <img src="docs/screenshots/opening.png" width="190" alt="Opening presentation">
  <img src="docs/screenshots/map.png" width="190" alt="The four islands">
  <img src="docs/screenshots/exercise.png" width="190" alt="An exercise">
  <img src="docs/screenshots/reward.png" width="190" alt="End of a session">
</p>

## ✨ Features

- ✅ Four islands that follow the Portuguese curriculum for years 1 and 2: **Letras e sons**, **Sílabas e palavras**, **Frases e histórias** and **Números e contas**, with 98 steps in all
- ✅ 55 kinds of exercise: listen and find, match upper and lower case, clap the syllables, build words, fill the gap, order a sentence, count, compare, add, subtract, times tables, money, clocks, shapes and patterns
- ✅ Finger tracing of every letter and number, stroke by stroke, in the right order and direction, in **print** or **cursive**
- ✅ 483 illustrated words, 82 sentences, 36 word problems and 12 short stories set in Portugal, all written in European Portuguese
- ✅ Stories with two modes: **Lê para mim**, where each word lights up as it is spoken, and **Leio eu**, where a tap on a word says it aloud
- ✅ Every instruction is spoken, so a child who cannot read yet can use it alone; a tap on the mascot repeats it
- ✅ Sessions of about twelve exercises that mix new material with spaced revision of what was already learned
- ✅ Mistakes never punish: first a hint, then the answer, and the item comes back later so the child gets to succeed
- ✅ Difficulty that adjusts by itself, and visual help (objects, then a number line) that fades as the child gets confident
- ✅ An Iberian lynx mascot drawn and animated in code, that talks, cheers, thinks and waves
- ✅ A sticker album with 56 stickers: calm rewards, with no timers, lives, streaks or pressure
- ✅ Up to four children on the same device, each with an avatar and a nickname, with no accounts
- ✅ A parents' area behind a parental gate: progress in plain words, where the child still hesitates, time spent per day, and every setting
- ✅ A daily limit (20 minutes by default) that ends the day with a calm goodbye
- ✅ Parents choose the order of the letters, the handwriting style, the visible islands, the voice speed and the volumes
- ✅ A short opening presentation where the letters of the name fall into place, then straight into the app
- ✅ Language in Settings: Português (PT-PT) and English for the parents' area, independent of the system language; the child's activities are always in European Portuguese
- ✅ Dark mode, Light mode and System mode, in Settings; the child's area stays light unless the parents choose otherwise
- ✅ Accessibility: a dyslexia-friendly font, wider spacing, high contrast, VoiceOver labels, Dynamic Type in the parents' area and Reduce Motion support
- ✅ Colour identity taken from [ividi.dev](https://ividi.dev/): orange and amber on warm cream
- ✅ Synthesised sound effects (no audio files) and gentle haptics, both optional
- ✅ Works offline, with no accounts, no ads, no purchases, no analytics and no third-party code
- ✅ Layouts for iPhone and iPad, in portrait and landscape

## 🛠️ Tech Stack

| Category     | Technology                                                        |
| ------------ | ----------------------------------------------------------------- |
| Language     | Swift 6, strict concurrency                                       |
| UI           | SwiftUI                                                           |
| Architecture | Observation, with a UI-free learning core in a local Swift package |
| Storage      | SwiftData, on device, with optional iCloud key-value sync         |
| Content      | JSON files, validated by tests                                    |
| Speech       | AVSpeechSynthesizer (pt-PT only), ready for recorded audio        |
| Audio        | AVAudioEngine, synthesised, no audio files                        |
| Haptics      | Core Haptics                                                      |
| Charts       | Swift Charts                                                      |
| Localisation | String Catalog, PT-PT and EN, switched at run time                |
| Project      | XcodeGen                                                          |
| Min. iOS     | 18.0, iPhone and iPad                                             |

## 🚀 Quick Start

**Requirements:** Xcode 26 or later, iOS 18 or later.

1. Clone the repository:

   ```bash
   git clone https://github.com/VidiPT89/iLetrinhas.git
   cd iLetrinhas
   ```

2. Open the project:

   ```bash
   open iLetrinhas.xcodeproj
   ```

3. Select the `iLetrinhas` scheme and run with `⌘R`.

For a physical device, set your own team in `DEVELOPMENT_TEAM` in `project.yml` (then `xcodegen generate`) or under Signing & Capabilities.

The voice needs a European Portuguese system voice. If the device has none, the app stays silent and the parents' area explains how to download one.

## 📖 Usage

Pick an avatar, type a nickname and tap **Começar**. On the map, the big **Continuar** button always leads to the next step, or tap an island to choose a step yourself. Each session ends with stars, a new sticker and a goodbye from the hedgehog.

During an exercise, tap the lynx to hear the instruction again and the lightbulb to ask for help. The first request gives a hint, the second shows the answer.

The padlock opens the **parents' area** after a multiplication written out in words. There you will find the progress of each child, the settings (language, appearance, handwriting style, letter order, daily limit, accessibility) and the links to this page and to the privacy policy.

## 📚 Content and curriculum

Everything the child reads or hears lives in `Resources/Content/pt-PT/` as JSON, so it can be corrected or extended without touching code. `docs/curriculo.md` maps each island to the official documents (Aprendizagens Essenciais and the preschool guidelines) and says plainly where the app goes beyond them. `docs/gravacoes.md` lists every line to record if you want to replace the system voice with a human one.

## 🧪 Testing

The learning core and the content are tested on macOS, without a simulator:

```bash
swift test
```

The checks cover the spaced-revision rules, session planning, every kind of exercise at every level, the tracing of every letter in both styles, the Portuguese wording of numbers, times and money, and the content itself: every word has its syllables and its picture, every answer is among its options, and no Brazilian Portuguese term slips into the text.

In Xcode, `⌘U` adds app and interface tests on the simulator: the opening presentation, creating a profile, a whole session, the sticker album, the parental gate, the parents' area with language and appearance, and a tour that plays every kind of exercise to the end in portrait and landscape.

## 🔒 Privacy

iLetrinhas collects nothing. See the [privacy policy](docs/privacy.md), in Portuguese and English.

## 📄 License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.

The bundled typefaces, Andika and OpenDyslexic, are under the SIL Open Font License 1.1. Their licences are in `Resources/Fonts/`.

## 👨‍💻 Author

**David Arsénio Martins**

🌐 Website: [ividi.dev](https://ividi.dev/)
🐙 GitHub: [@VidiPT89](https://github.com/VidiPT89/)

## 🤝 Contributing

Issues and feature requests are welcome on the [issues page](https://github.com/VidiPT89/iLetrinhas/issues).

---

<p align="center">Developed by <a href="https://ividi.dev/">David Arsénio Martins</a></p>
<p align="center">If you like this project, consider giving it a ⭐</p>
