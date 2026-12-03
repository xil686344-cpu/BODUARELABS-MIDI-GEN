🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 **Español** · 🇫🇷 [Français](README.fr.md) · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN: piano-roll y controles](docs/preview-midi-es.png)

*Piano-roll, géneros y prompt estilo Suno — maqueta fiel a la app SwiftUI.*

![MIDI-GEN en acción: géneros, generación procedural y reproducción](docs/demo-midigen.gif)

Generador MIDI nativo para macOS (SwiftUI + AVFoundation), creado para Ditta BoduareLabs.

## Funciones v1.2
- v1.1: acordes + progresiones, 4 estilos de batería (Pop/Trap/Techno/BoomBap), swing, humanize, exportar stems (full/melody/bass/chords/drums)
- Generación procedural: melodía + bajo + batería
- Tonalidad, escala, BPM, compases, densidad, seed
- Preview de audio en vivo (AVAudioEngine + sampler interno)
- Exportar Standard MIDI File (.mid) Formato 1
- Piano-roll integrado

## Abrir / compilar
1. Requiere macOS 13+ y Xcode 15+
2. Abre la carpeta en Xcode: File > Open > selecciona `Package.swift`
3. Selecciona el esquema `MIDIGEN` > destino "My Mac" > Run (Cmd+R)
4. Para crear la .app: Product > Archive, o `swift build -c release`

## Estructura
- `Sources/MIDIGENApp/MIDIGENApp.swift` punto de entrada
- `Sources/MIDIGENApp/ContentView.swift` UI
- `Sources/MIDIGENApp/MidiEngine.swift` generación + escritura .mid
- `Sources/MIDIGENApp/MidiPlayer.swift` preview de audio

## Licencia

**MIT © 2026 BoduareLabs** — texto completo en [`LICENSE`](LICENSE).


## v1.2 - cruce de géneros
- 12 géneros: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Selección múltiple con pesos %: cada compás elige un género según los pesos + ghost del secundario
- Presets: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk


## v1.3 estilo Suno
- Prompt estilo Suno (géneros, mood, bpm, escala) + botón Dado aleatorio
- El prompt entiende: géneros, mood (dark/happy/chill…), slow/fast/128/174/90, mayor/menor/blues/dórico, energía (soft/anthem/drop)
- Estructura del tema: Intro/Verse/Chorus/Bridge/Outro con energías, fills y crashes
- Hook melódico reutilizado en los chorus, bajo/velocidad siguen la energía










<p align="center">BoduareLabs ©</p>
