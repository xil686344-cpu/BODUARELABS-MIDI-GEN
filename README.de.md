🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 [Español](README.es.md) · 🇫🇷 [Français](README.fr.md) · 🇩🇪 **Deutsch**

# BoduareLabs-MIDI-GEN

![MIDI-GEN: Piano-Roll und Steuerung](docs/preview-midi-de.png)

*Piano-Roll, Genres und Suno-Stil-Prompt — originalgetreues Mockup der SwiftUI-App.*

![MIDI-GEN in Aktion: Genres, prozedurale Generierung und Wiedergabe](docs/demo-midigen.gif)

Nativer MIDI-Generator für macOS (SwiftUI + AVFoundation), gebaut für Ditta BoduareLabs.

## Funktionen v1.2
- v1.1: Akkorde + Progressionen, 4 Drum-Stile (Pop/Trap/Techno/BoomBap), Swing, Humanize, Stem-Export (full/melody/bass/chords/drums)
- Prozedurale Generierung: Melodie + Bass + Drums
- Tonart, Skala, BPM, Takte, Dichte, Seed
- Live-Audio-Vorschau (AVAudioEngine + eingebauter Sampler)
- Standard-MIDI-File-Export (.mid) Format 1
- Eingebaute Piano-Roll

## Öffnen / bauen
1. Benötigt macOS 13+ und Xcode 15+
2. Ordner in Xcode öffnen: File > Open > `Package.swift` wählen
3. Schema `MIDIGEN` wählen > Ziel "My Mac" > Run (Cmd+R)
4. Für die .app: Product > Archive, oder `swift build -c release`

## Struktur
- `Sources/MIDIGENApp/MIDIGENApp.swift` Einstiegspunkt
- `Sources/MIDIGENApp/ContentView.swift` UI
- `Sources/MIDIGENApp/MidiEngine.swift` Generierung + .mid-Schreiben
- `Sources/MIDIGENApp/MidiPlayer.swift` Audio-Vorschau

## Lizenz

**MIT © 2026 BoduareLabs** — vollständiger Text in [`LICENSE`](LICENSE).


## v1.2 - Genre-Kreuzung
- 12 Genres: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Mehrfachauswahl mit %-Gewichten: Jeder Takt wählt ein Genre nach Gewicht + Ghost aus dem zweiten
- Presets: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk


## v1.3 Suno-Stil
- Suno-Stil-Prompt (Genres, Mood, BPM, Skala) + Zufalls-Würfel-Button
- Der Prompt versteht: Genres, Mood (dark/happy/chill…), slow/fast/128/174/90, Dur/Moll/Blues/Dorisch, Energie (soft/anthem/drop)
- Songstruktur: Intro/Verse/Chorus/Bridge/Outro mit Energien, Fills und Crashes
- Melodischer Hook in den Chorussen wiederverwendet, Bass/Velocity folgen der Energie










<p align="center">BoduareLabs ©</p>
