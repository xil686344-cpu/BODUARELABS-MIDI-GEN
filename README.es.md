🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 **Español** · 🇫🇷 [Français](README.fr.md) · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN en acción: géneros, generación procedural y reproducción](docs/demo-midigen-es.gif)

Generador MIDI nativo para macOS (SwiftUI + AVFoundation). BoduareLabs ©.

## v1.3 estilo Suno
- Prompt estilo Suno (géneros, mood, bpm, escala) + botón Dado aleatorio
- El prompt entiende: géneros, mood (dark/happy/chill…), slow/fast/128/174/90, mayor/menor/blues/dórico, energía (soft/anthem/drop)
- Estructura del tema: Intro/Verse/Chorus/Bridge/Outro con energías, fills y crashes
- Hook melódico reutilizado en los chorus, bajo/velocidad siguen la energía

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

## v1.2 - cruce de géneros
- 12 géneros: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Selección múltiple con pesos %: cada compás elige un género según los pesos + ghost del secundario
- Presets: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk

## Monterey en Mac Pro 2013 (Trashcan): TIPS y SOLUCIONES

Pensado para este Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon de 6 núcleos, 64 GB de RAM, doble AMD FirePro D500 — con macOS Monterey (12.x)**, el último macOS oficial para esta máquina. Catalina sigue siendo compatible: abajo hay notas adicionales para Monterey.

- **Xcode en Monterey**: el último instalable es **14.2** (14.3 exige Ventura). Compila Intel nativo: los scripts de `Build/` y `scripts/` funcionan tal cual.
- **Primer inicio**: clic derecho en la app → Abrir; luego permite **Micrófono** y **Accesibilidad** en Ajustes del Sistema → Privacidad y Seguridad.
- **CPU, no GPU**: whisper y los motores locales corren en la CPU de 6 núcleos — modelos `tiny/base` casi en tiempo real, los grandes más lentos pero bien con 64 GB.
- **WORKAROUND versión**: la interfaz moderna exige macOS 13+/Xcode 15, NO instalables en el Trashcan → usa la variante **Catalina/** con Xcode 14.2, o genera los MIDI con los scripts y reprodúcelos donde quieras.

## Licencia

**MIT © 2026 BoduareLabs** — texto completo en [`LICENSE`](LICENSE).










<p align="center">BoduareLabs ©</p>
