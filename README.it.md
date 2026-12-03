🇬🇧 [English](README.md) · 🇮🇹 **Italiano** · 🇪🇸 [Español](README.es.md) · 🇫🇷 [Français](README.fr.md) · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN: piano-roll e controlli](docs/preview-midi-it.png)

*Piano-roll, generi e prompt stile Suno — mockup fedele all'app SwiftUI.*

![MIDI-GEN in azione: generi, generazione procedurale e playback](docs/demo-midigen.gif)

Generatore MIDI nativo per macOS (SwiftUI + AVFoundation), creato per Ditta BoduareLabs.

## Funzioni v1.2
- v1.1: accordi + progressioni, 4 stili batteria (Pop/Trap/Techno/BoomBap), swing, humanize, export stems (full/melody/bass/chords/drums)
- Generazione procedurale: melodia + basso + batteria
- Tonalita, scala, BPM, battute, densita, seed
- Preview audio live (AVAudioEngine + sampler interno)
- Export Standard MIDI File (.mid) Formato 1
- Piano-roll integrato

## Aprire / compilare
1. Richiede macOS 13+ e Xcode 15+
2. Apri la cartella in Xcode: File > Open > seleziona `Package.swift`
3. Seleziona schema `MIDIGEN` > destinazione "My Mac" > Run (Cmd+R)
4. Per creare l'app .app: Product > Archive, oppure `swift build -c release`

## Struttura
- `Sources/MIDIGENApp/MIDIGENApp.swift` entry point
- `Sources/MIDIGENApp/ContentView.swift` UI
- `Sources/MIDIGENApp/MidiEngine.swift` generazione + scrittura .mid
- `Sources/MIDIGENApp/MidiPlayer.swift` preview audio

## Licenza

**MIT © 2026 BoduareLabs** — testo completo in [`LICENSE`](LICENSE).


## v1.2 - incrocio generi
- 12 generi: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Selezione multipla con pesi %: ogni battuta sceglie un genere in base ai pesi + ghost dal secondario
- Preset: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk


## v1.3 Suno-style
- Prompt stile Suno (generi, mood, bpm, scala) + bottone Dado random
- Il prompt capisce: generi, mood (dark/happy/chill…), slow/fast/128/174/90, maggiore/minore/blues/dorico, energia (soft/anthem/drop)
- Struttura brano: Intro/Verse/Chorus/Bridge/Outro con energie, fill e crash
- Hook melodico riusato nei chorus, basso/velocita seguono l'energia










<p align="center">BoduareLabs ©</p>
