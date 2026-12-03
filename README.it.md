🇬🇧 [English](README.md) · 🇮🇹 **Italiano** · 🇪🇸 [Español](README.es.md) · 🇫🇷 [Français](README.fr.md) · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN in azione: generi, generazione procedurale e playback](docs/demo-midigen-it.gif)

Generatore MIDI nativo per macOS (SwiftUI + AVFoundation). BoduareLabs ©.

## v1.3 Suno-style
- Prompt stile Suno (generi, mood, bpm, scala) + bottone Dado random
- Il prompt capisce: generi, mood (dark/happy/chill…), slow/fast/128/174/90, maggiore/minore/blues/dorico, energia (soft/anthem/drop)
- Struttura brano: Intro/Verse/Chorus/Bridge/Outro con energie, fill e crash
- Hook melodico riusato nei chorus, basso/velocita seguono l'energia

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

## v1.2 - incrocio generi
- 12 generi: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Selezione multipla con pesi %: ogni battuta sceglie un genere in base ai pesi + ghost dal secondario
- Preset: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk

## Monterey su Mac Pro 2013 (Trashcan): TIPS e WORKAROUND

Pensato per questo Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon 6-core, 64 GB di RAM, doppia AMD FirePro D500 — con macOS Monterey (12.x)**, l'ultimo macOS ufficiale per questa macchina. Catalina resta supportata: sotto trovi note aggiuntive per Monterey.

- **Xcode su Monterey**: l'ultimo installabile è il **14.2** (dal 14.3 serve Ventura). Compila Intel nativo: gli script in `Build/` e `scripts/` funzionano così come sono.
- **Primo avvio**: tasto destro sull'app → Apri; poi consenti **Microfono** e **Accessibilità** in Impostazioni di Sistema → Privacy e Sicurezza.
- **CPU, non GPU**: whisper e i motori locali girano sul 6-core — i modelli `tiny/base` sono quasi in tempo reale, quelli grandi più lenti ma gestibili con 64 GB.
- **WORKAROUND versione**: l'interfaccia moderna richiede macOS 13+/Xcode 15, NON installabili sul Trashcan → usa la variante **Catalina/** con Xcode 14.2, oppure genera i MIDI con gli script e riproducili con qualsiasi player.

## Licenza

**MIT © 2026 BoduareLabs** — testo completo in [`LICENSE`](LICENSE).










<p align="center">BoduareLabs ©</p>
