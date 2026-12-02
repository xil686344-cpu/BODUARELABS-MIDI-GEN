import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
  @State private var bpm: Double = 120
  @State private var keyRoot: Int = 0
  @State private var scaleName: String = "Minore naturale"
  @State private var chordName: String = "Pop I-V-vi-IV"
  @State private var bars: Int = 8
  @State private var density: Double = 0.65
  @State private var swing: Double = 0.0
  @State private var humanize: Double = 0.2
  @State private var seed: UInt64 = UInt64.random(in: 1...UInt64.max)
  @State private var mix: [Genre: Double] = [.pop: 1.0]
  @State private var prompt: String = "dark trap anthem"
  @State private var sections: [SectionInfo] = []
  @State private var song: MidiSong?
  @StateObject private var player = MidiPlayer()
  @State private var status: String = "Scrivi un prompt stile Suno oppure tira il dado."

  func isOn(_ g: Genre) -> Binding<Bool> {
    Binding(get: { (mix[g] ?? 0) > 0.01 }, set: { if ($0) { mix[g] = 0.8 } else { mix[g] = 0 } })
  }
  func weight(_ g: Genre) -> Binding<Double> {
    Binding(get: { mix[g] ?? 0 }, set: { mix[g] = $0 })
  }
  var activeMix: [GenreMix] {
    mix.filter { $0.value > 0.01 }.map { GenreMix($0.key, $0.value) }
  }

  var body: some View {
    HSplitView {
      ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        Text("BoduareLabs MIDI-GEN").font(.largeTitle).bold()
        Text("v1.3 Suno-style - struttura + hook + prompt").foregroundStyle(.secondary)
        GroupBox("Prompt stile Suno") {
          VStack(alignment: .leading, spacing: 6) {
            TextField("es. dark trap anthem, lofi chill 80 bpm, techno club 128", text: $prompt)
              .textFieldStyle(.roundedBorder)
            HStack {
              Button("Genera da prompt") { generateSuno() }
              Button("Dado random") { dice() }.keyboardShortcut("d")
              Button("Genera mix") { generate() }.keyboardShortcut("r").disabled(activeMix.isEmpty)
            }
            Text("Il prompt capisce: generi, dark/happy/chill, slow/fast/128/174, maggiore/minore/blues.").font(.caption).foregroundStyle(.secondary)
          }.padding(8)
        }
        GroupBox("Generi - incrocia selezionando + peso") {
          VStack(alignment: .leading, spacing: 4) {
            ForEach(Genre.allCases) { g in
              HStack {
                Toggle(g.rawValue, isOn: isOn(g)).frame(width: 130)
                Slider(value: weight(g), in: 0...1).disabled(!(mix[g] ?? 0 > 0.01))
                Text(String(format: "%.0f%%", (mix[g] ?? 0)*100)).frame(width: 42).font(.caption)
              }
            }
            HStack {
              Button("Solo Pop") { mix = [.pop: 1.0] }
              Button("Trap x Techno") { mix = [.trap: 0.7, .techno: 0.7] }
              Button("LoFi x Jazz") { mix = [.lofi: 0.8, .jazz: 0.6] }
            }.font(.caption)
          }.padding(8)
        }
        GroupBox("Composizione") {
          VStack(alignment: .leading, spacing: 8) {
            HStack { Text("BPM"); Slider(value: $bpm, in: 60...180, step: 1); Text("\(Int(bpm))").frame(width: 40) }
            HStack {
              Text("Ton.")
              Picker("", selection: $keyRoot) {
                ForEach(0..<12, id: \.self) { i in Text(noteNames[i]).tag(i) }
              }.frame(width: 100)
              Text("Scala")
              Picker("", selection: $scaleName) {
                ForEach(Array(midiScales.keys).sorted(), id: \.self) { Text($0) }
              }.frame(width: 160)
            }
            HStack {
              Text("Accordi")
              Picker("", selection: $chordName) {
                ForEach(Array(chordProgressions.keys).sorted(), id: \.self) { Text($0) }
              }.frame(width: 200)
              Text("Battute")
              Picker("", selection: $bars) {
                Text("4").tag(4); Text("8").tag(8); Text("16").tag(16)
              }.frame(width: 80)
            }
            HStack {
              Text("Densita"); Slider(value: $density, in: 0.2...1.0); Text(String(format: "%.2f", density)).frame(width: 40)
            }
            HStack {
              Text("Swing"); Slider(value: $swing, in: 0...0.6); Text(String(format: "%.2f", swing)).frame(width: 40)
            }
            HStack {
              Text("Human"); Slider(value: $humanize, in: 0...1.0); Text(String(format: "%.2f", humanize)).frame(width: 40)
            }
          }.padding(8)
        }
        GroupBox("Output MIDI") {
          HStack {
            Button(player.isPlaying ? "Stop" : "Play") {
              if player.isPlaying { player.stop() } else if let s = song { player.play(song: s) }
            }.disabled(song == nil)
            Button("Esporta .mid") { exportMid() }.disabled(song == nil)
            Button("Stems") { exportStems() }.disabled(song == nil)
          }.padding(8)
        }
        Text(status).font(.footnote).foregroundStyle(.secondary)
        Spacer()
      }.padding().frame(minWidth: 420)
      }
      VStack {
        if let s = song {
          Text("Piano-roll - \(s.melody.count) mel / \(s.chords.count) acc / \(s.bass.count) basso").font(.headline)
          if (!sections.isEmpty) {
            Text("Struttura: " + sections.map { "\($0.name) \($0.bars)b" }.joined(separator: " - ")).font(.caption).foregroundStyle(.secondary)
          }
          Text("Generi: " + s.genresUsed.joined(separator: ", ")).font(.caption).foregroundStyle(.secondary)
          PianoRoll(song: s).border(Color.gray.opacity(0.3))
        } else {
          Spacer(); Text("Nessun MIDI ancora").foregroundStyle(.secondary); Spacer()
        }
      }.padding()
    }
  }

  func generate() {
    let g = activeMix
    guard !g.isEmpty else { status = "Seleziona almeno 1 genere"; return }
    song = generateHybrid(keyRoot: keyRoot, scaleName: scaleName, bars: bars, bpm: bpm,
      density: density, seed: seed, genres: g, chordName: chordName, swing: swing, humanize: humanize)
    sections = []
    if let s = song {
      status = "Mix generato (" + s.genresUsed.joined(separator: ", ") + "): " + String(s.melody.count) + " note. Play o esporta."
    }
  }

  func generateSuno() {
    let res = generateSuno(prompt: prompt, bars: bars, density: density, swing: swing, humanize: humanize, seed: seed)
    song = res.song; sections = res.sections
    bpm = res.bpm
    status = "Suno: '" + prompt + "' -> " + res.song.genresUsed.joined(separator: " + ") + " @ " + String(Int(res.bpm)) + " BPM, " + String(res.sections.count) + " sezioni, hook riusato nel chorus."
  }

  func dice() {
    let d = rollDice(bars: bars)
    keyRoot = d.key; scaleName = d.scale; chordName = d.chord; bpm = d.bpm
    density = d.density; swing = d.swing; humanize = d.humanize; seed = d.seed
    var m: [Genre: Double] = [:]
    for x in d.genres { m[x.genre] = x.weight }
    mix = m; prompt = ""
    let res = generateSuno(prompt: "", key: d.key, scale: d.scale, chord: d.chord, bars: d.bars, bpm: d.bpm,
      density: d.density, swing: d.swing, humanize: d.humanize, genres: d.genres, seed: d.seed)
    song = res.song; sections = res.sections
    status = "Dado: " + d.genres.map { $0.genre.rawValue }.joined(separator: " + ") + " @ " + String(Int(d.bpm)) + " BPM, scala " + d.scale + "."
  }

  func exportMid() {
    guard let s = song else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [UTType(filenameExtension: "mid")!]
    panel.nameFieldStringValue = "midigen-\(Int(bpm))bpm.mid"
    if panel.runModal() == .OK, let url = panel.url {
      do { try writeSMF(s).write(to: url); status = "Salvato: \(url.path)" }
      catch { status = "Errore: \(error.localizedDescription)" }
    }
  }

  func exportStems() {
    guard let s = song else { return }
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true; panel.canChooseFiles = false; panel.canCreateDirectories = true
    panel.prompt = "Salva stems qui"
    if panel.runModal() == .OK, let dir = panel.url {
      for (name, data) in writeStems(s) {
        try? data.write(to: dir.appendingPathComponent("midigen-\(name).mid"))
      }
      status = "Stems salvati in: \(dir.path)"
    }
  }
}

struct PianoRoll: View {
  var song: MidiSong
  var body: some View {
    Canvas { ctx, size in
      ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(nsColor: .textBackgroundColor)))
      guard song.totalBeats > 0 else { return }
      let all = song.melody + song.bass + song.chords
      guard let lo = all.map({ $0.pitch }).min(), let hi = all.map({ $0.pitch }).max() else { return }
      let range = max(12, Int(hi) - Int(lo) + 4)
      func x(_ b: Double) -> Double { size.width * CGFloat(b / song.totalBeats) }
      func y(_ p: UInt8) -> Double {
        let rel = Double(Int(p) - Int(lo) + 2) / Double(range)
        return size.height * (1.0 - rel)
      }
      for bar in 0...song.bars {
        let bx = x(Double(bar*4))
        var p = Path(); p.move(to: CGPoint(x: bx, y: 0)); p.addLine(to: CGPoint(x: bx, y: size.height))
        ctx.stroke(p, with: .color(.gray.opacity(0.4)), lineWidth: bar % 4 == 0 ? 1.5 : 0.5)
      }
      for n in song.chords {
        let r = CGRect(x: x(n.startBeats), y: y(n.pitch)-8, width: max(4, x(n.startBeats+n.durationBeats)-x(n.startBeats)), height: 8)
        ctx.fill(Path(r), with: .color(.purple.opacity(0.7)))
      }
      for n in song.melody {
        let r = CGRect(x: x(n.startBeats), y: y(n.pitch)-6, width: max(3, x(n.startBeats+n.durationBeats)-x(n.startBeats)), height: 6)
        ctx.fill(Path(r), with: .color(.blue))
      }
      for n in song.bass {
        let r = CGRect(x: x(n.startBeats), y: y(n.pitch)-6, width: max(3, x(n.startBeats+n.durationBeats)-x(n.startBeats)), height: 6)
        ctx.fill(Path(r), with: .color(.green))
      }
      for h in song.drums {
        let cx = x(h.startBeats)
        let rr = CGRect(x: cx-1.5, y: 2, width: 3, height: 6)
        let c: Color = h.midiNote == 36 ? .red : (h.midiNote == 38 || h.midiNote == 39 ? .orange : .gray)
        ctx.fill(Path(rr), with: .color(c))
      }
    }
  }
}
