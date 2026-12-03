🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 [Español](README.es.md) · 🇫🇷 [Français](README.fr.md) · 🇩🇪 **Deutsch**

# BoduareLabs-MIDI-GEN

![MIDI-GEN in Aktion: Genres, prozedurale Generierung und Wiedergabe](docs/demo-midigen-de.gif)

Nativer MIDI-Generator für macOS (SwiftUI + AVFoundation). BoduareLabs ©.

## v1.3 Suno-Stil
- Suno-Stil-Prompt (Genres, Mood, BPM, Skala) + Zufalls-Würfel-Button
- Der Prompt versteht: Genres, Mood (dark/happy/chill…), slow/fast/128/174/90, Dur/Moll/Blues/Dorisch, Energie (soft/anthem/drop)
- Songstruktur: Intro/Verse/Chorus/Bridge/Outro mit Energien, Fills und Crashes
- Melodischer Hook in den Chorussen wiederverwendet, Bass/Velocity folgen der Energie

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

## v1.2 - Genre-Kreuzung
- 12 Genres: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Mehrfachauswahl mit %-Gewichten: Jeder Takt wählt ein Genre nach Gewicht + Ghost aus dem zweiten
- Presets: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk

## Monterey auf Mac Pro 2013 (Trashcan): TIPPS und WORKAROUNDS

Gedacht für diesen Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — 6-Kern-Xeon, 64 GB RAM, doppelte AMD FirePro D500 — mit macOS Monterey (12.x)**, dem letzten offiziellen macOS für dieses Gerät. Catalina wird weiterhin unterstützt: unten zusätzliche Hinweise für Monterey.

- **Xcode auf Monterey**: Das neueste installierbare Xcode ist **14.2** (14.3 braucht Ventura). Baut Intel-nativ: Skripte in `Build/` und `scripts/` laufen unverändert.
- **Erster Start**: Rechtsklick auf die App → Öffnen; dann **Mikrofon** und **Bedienungshilfen** in Systemeinstellungen → Datenschutz & Sicherheit erlauben.
- **CPU, nicht GPU**: Whisper und lokale Engines laufen auf der 6-Kern-CPU — `tiny/base` fast Echtzeit, größere langsamer, aber mit 64 GB OK.
- **WORKAROUND Version**: Die moderne UI braucht macOS 13+/Xcode 15, NICHT auf dem Trashcan installierbar → nimm die **Catalina/**-Variante mit Xcode 14.2, oder erzeuge MIDIs per Skript und spiele sie überall ab.

## Lizenz

**MIT © 2026 BoduareLabs** — vollständiger Text in [`LICENSE`](LICENSE).










<p align="center">BoduareLabs ©</p>
