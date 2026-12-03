🇬🇧 [English](README.md) · 🇮🇹 [Italiano](README.it.md) · 🇪🇸 [Español](README.es.md) · 🇫🇷 **Français** · 🇩🇪 [Deutsch](README.de.md)

# BoduareLabs-MIDI-GEN

![MIDI-GEN en action : genres, génération procédurale et lecture](docs/demo-midigen-fr.gif)

Générateur MIDI natif pour macOS (SwiftUI + AVFoundation). BoduareLabs ©.

## v1.3 style Suno
- Prompt style Suno (genres, mood, bpm, gamme) + bouton Dé aléatoire
- Le prompt comprend : genres, mood (dark/happy/chill…), slow/fast/128/174/90, majeur/mineur/blues/dorien, énergie (soft/anthem/drop)
- Structure du morceau : Intro/Verse/Chorus/Bridge/Outro avec énergies, fills et crashes
- Hook mélodique réutilisé dans les chorus, basse/vélocité suivent l'énergie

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

## v1.2 - croisement de genres
- 12 genres : Pop, Trap, Techno, BoomBap, House, DnB, LoFi, Rock, Funk, Jazz Bop, Reggaeton, Dubstep
- Sélection multiple avec poids % : chaque mesure choisit un genre selon les poids + ghost du secondaire
- Presets : Solo Pop, Trap x Techno, LoFi x Jazz, House x Funk

## Monterey sur Mac Pro 2013 (Trashcan) : TIPS et SOLUTIONS

Pensé pour ce Mac : **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon 6 cœurs, 64 Go de RAM, double AMD FirePro D500 — sous macOS Monterey (12.x)**, le dernier macOS officiel pour cette machine. Catalina reste pris en charge : ci-dessous des notes pour Monterey.

- **Xcode sur Monterey** : le plus récent installable est **14.2** (14.3 exige Ventura). Compile en Intel natif : les scripts de `Build/` et `scripts/` marchent tels quels.
- **Premier lancement** : clic droit sur l'app → Ouvrir ; puis autorise **Micro** et **Accessibilité** dans Réglages Système → Confidentialité et Sécurité.
- **CPU, pas GPU** : whisper et les moteurs locaux tournent sur le CPU 6 cœurs — modèles `tiny/base` quasi temps réel, les gros plus lents mais OK avec 64 Go.
- **WORKAROUND version** : l'interface moderne exige macOS 13+/Xcode 15, NON installables sur le Trashcan → utilise la variante **Catalina/** avec Xcode 14.2, ou génère les MIDI avec les scripts et lis-les partout.

## Licence

**MIT © 2026 BoduareLabs** — texte complet dans [`LICENSE`](LICENSE).










<p align="center">BoduareLabs ©</p>
