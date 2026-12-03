🇬🇧 **English** · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 [Español](README.es.md) · 🇫🇷 [Français](README.fr.md) · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN: piano-roll and controls](docs/preview-midi-en.png)

*Piano-roll, genres and Suno-style prompt — mockup faithful to the SwiftUI app.*

![MIDI-GEN in action: genres, procedural generation and playback](docs/demo-midigen.gif)

Native MIDI generator for macOS (SwiftUI + AVFoundation), built for Ditta BoduareLabs.

## v1.2 features
- v1.1: chords + progressions, 4 drum styles (Pop/Trap/Techno/BoomBap), swing, humanize, stem export (full/melody/bass/chords/drums)
- Procedural generation: melody + bass + drums
- Key, scale, BPM, bars, density, seed
- Live audio preview (AVAudioEngine + built-in sampler)
- Standard MIDI File export (.mid) Format 1
- Built-in piano-roll

## Open / build
1. Requires macOS 13+ and Xcode 15+
2. Open the folder in Xcode: File > Open > select `Package.swift`
3. Select the `MIDIGEN` scheme > "My Mac" destination > Run (Cmd+R)
4. To build the .app: Product > Archive, or `swift build -c release`

## Structure
- `Sources/MIDIGENApp/MIDIGENApp.swift` entry point
- `Sources/MIDIGENApp/ContentView.swift` UI
- `Sources/MIDIGENApp/MidiEngine.swift` generation + .mid writing
- `Sources/MIDIGENApp/MidiPlayer.swift` audio preview

## License

**MIT © 2026 BoduareLabs** — full text in [`LICENSE`](LICENSE).


## v1.2 - genre crossing
- 12 genres: Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Multiple selection with % weights: each bar picks a genre by weight + ghost from the secondary
- Presets: Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk


## v1.3 Suno-style
- Suno-style prompt (genres, mood, bpm, scale) + random Dice button
- The prompt understands: genres, mood (dark/happy/chill…), slow/fast/128/174/90, major/minor/blues/dorian, energy (soft/anthem/drop)
- Song structure: Intro/Verse/Chorus/Bridge/Outro with energies, fills and crashes
- Melodic hook reused in choruses, bass/velocity follow the energy










<p align="center">BoduareLabs ©</p>
