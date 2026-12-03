🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 [Español](README.es.md) · 🇫🇷 **Français** · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN : piano-roll et contrôles](docs/preview-midi-fr.png)

*Piano-roll, genres et prompt style Suno — maquette fidèle à l'app SwiftUI.*

![MIDI-GEN en action : genres, génération procédurale et lecture](docs/demo-midigen.gif)

Générateur MIDI natif pour macOS (SwiftUI + AVFoundation), créé pour Ditta BoduareLabs.

## Fonctions v1.2
- v1.1 : accords + progressions, 4 styles de batterie (Pop/Trap/Techno/BoomBap), swing, humanize, export des stems (full/melody/bass/chords/drums)
- Génération procédurale : mélodie + basse + batterie
- Tonalité, gamme, BPM, mesures, densité, seed
- Aperçu audio en direct (AVAudioEngine + sampler intégré)
- Export Standard MIDI File (.mid) Format 1
- Piano-roll intégré

## Ouvrir / compiler
1. Nécessite macOS 13+ et Xcode 15+
2. Ouvrez le dossier dans Xcode : File > Open > sélectionnez `Package.swift`
3. Sélectionnez le schéma `MIDIGEN` > destination "My Mac" > Run (Cmd+R)
4. Pour créer l'app .app : Product > Archive, ou `swift build -c release`

## Structure
- `Sources/MIDIGENApp/MIDIGENApp.swift` point d'entrée
- `Sources/MIDIGENApp/ContentView.swift` UI
- `Sources/MIDIGENApp/MidiEngine.swift` génération + écriture .mid
- `Sources/MIDIGENApp/MidiPlayer.swift` aperçu audio

## Licence

**MIT © 2026 BoduareLabs** — texte complet dans [`LICENSE`](LICENSE).


## v1.2 - croisement de genres
- 12 genres : Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Sélection multiple avec poids % : chaque mesure choisit un genre selon les poids + ghost du secondaire
- Presets : Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk


## v1.3 style Suno
- Prompt style Suno (genres, mood, bpm, gamme) + bouton Dé aléatoire
- Le prompt comprend : genres, mood (dark/happy/chill…), slow/fast/128/174/90, majeur/mineur/blues/dorien, énergie (soft/anthem/drop)
- Structure du morceau : Intro/Verse/Chorus/Bridge/Outro avec énergies, fills et crashes
- Hook mélodique réutilisé dans les chorus, basse/vélocité suivent l'énergie










<p align="center">BoduareLabs ©</p>
