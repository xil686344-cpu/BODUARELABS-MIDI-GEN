import SwiftUI
import AppKit

// v1.3 Catalina-safe: prompt + dado + struttura, niente Canvas/StateObject/UTType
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
  @ObservedObject private var player = MidiPlayer()
  @State private var status: String = "Scrivi un prompt oppure tira il dado."

  var activeMix: [GenreMix] { mix.filter { $0.value > 0.01 }.map { GenreMix($0.key, $0.value) } }

  var body: some View {
    HSplitView {
      ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        Text("BoduareLabs MIDI-GEN").font(.largeTitle).bold()
        Text("v1.3-catalina - 10.15+ Suno-style").foregroundColor(.secondary)
        GroupBox(label: Text("Prompt + dado")) {
          VStack(alignment: .leading, spacing: 6) {
            TextField("es. dark trap anthem, lofi chill", text: $prompt)
            HStack {
              Button("Genera da prompt") { generateSuno() }
              Button("Dado random") { dice() }
              Button("Genera mix") { generate() }.disabled(activeMix.isEmpty)
            }
          }.padding(8)
        }
        GroupBox(label: Text("Generi")) {
          VStack(alignment: .leading, spacing: 4) {
            ForEach(Genre.allCases) { g in
              HStack {
                Toggle(g.rawValue, isOn: Binding(get: { (mix[g] ?? 0) > 0.01 }, set: { if ($0) { mix[g] = 0.8 } else { mix[g] = 0 } })).frame(width: 130)
                Slider(value: Binding(get: { mix[g] ?? 0 }, set: { mix[g] = $0 }), in: 0...1).disabled(!(mix[g] ?? 0 > 0.01))
                Text(String(format: "%.0f%%", (mix[g] ?? 0)*100)).font(.caption).frame(width: 42)
              }
            }
          }.padding(8)
        }
        GroupBox(label: Text("Composizione")) {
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
              Text("Densita"); Slider(value: $density, in: 0.2...1.0)
              Text("Swing"); Slider(value: $swing, in: 0...0.6)
              Text("Human"); Slider(value: $humanize, in: 0...1.0)
            }
          }.padding(8)
        }
        GroupBox(label: Text("Output")) {
          HStack {
            Button(player.isPlaying ? "Stop" : "Play") {
              if player.isPlaying { player.stop() } else if let s = song { player.play(song: s) }
            }.disabled(song == nil)
            Button("Esporta .mid") { exportMid() }.disabled(song == nil)
            Button("Stems") { exportStems() }.disabled(song == nil)
          }.padding(8)
        }
        Text(status).font(.footnote).foregroundColor(.secondary)
        Spacer()
      }.padding().frame(minWidth: 400)
      }
      VStack {
        if let s = song {
          Text("Mel \(s.melody.count) / acc \(s.chords.count) / basso \(s.bass.count) / batt \(s.drums.count)").font(.headline)
          if (!sections.isEmpty) {
            Text("Struttura: " + sections.map { $0.name + " " + String($0.bars) + "b" }.joined(separator: " - ")).font(.caption).foregroundColor(.secondary)
          }
          Text("Generi: " + s.genresUsed.joined(separator: ", ")).font(.caption).foregroundColor(.secondary)
          PianoRollCatalina(song: s).border(Color.gray.opacity(0.3))
        } else {
          Spacer(); Text("Nessun MIDI ancora").foregroundColor(.secondary); Spacer()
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
    if let s = song { status = "Mix: " + s.genresUsed.joined(separator: ", ") + " - " + String(s.melody.count) + " note." }
  }
  func generateSuno() {
    let res = generateSuno(prompt: prompt, bars: bars, density: density, swing: swing, humanize: humanize, seed: seed)
    song = res.song; sections = res.sections; bpm = res.bpm
    status = "Suno: " + res.song.genresUsed.joined(separator: " + ") + " @ " + String(Int(res.bpm)) + " BPM, " + String(res.sections.count) + " sezioni."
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
    status = "Dado: " + d.genres.map { $0.genre.rawValue }.joined(separator: " + ") + " @ " + String(Int(d.bpm)) + " BPM."
  }
  func exportMid() {
    guard let s = song else { return }
    let panel = NSSavePanel()
    panel.allowedFileTypes = ["mid"]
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
      status = "Stems in: \(dir.path)"
    }
  }
}

struct PianoRollCatalina: View {
  var song: MidiSong
  var body: some View {
    GeometryReader { geo in
      ZStack(alignment: .topLeading) {
        Color(nsColor: .textBackgroundColor)
        ForEach(0...song.bars, id: \.self) { bar in
          Rectangle().fill(Color.gray.opacity(0.3)).frame(width: 1)
            .offset(x: geo.size.width * CGFloat(Double(bar*4) / song.totalBeats))
            .frame(height: geo.size.height)
        }
        ForEach(noteViews(geo: geo), id: \.id) { nv in
          Rectangle().fill(nv.color).frame(width: nv.w, height: nv.h).offset(x: nv.x, y: nv.y)
        }
      }
    }
  }
  struct NV { var id: String; var x: CGFloat; var y: CGFloat; var w: CGFloat; var h: CGFloat; var color: Color }
  func noteViews(geo: GeometryProxy) -> [NV] {
    let all = song.melody + song.bass + song.chords
    guard let lo = all.map({ $0.pitch }).min(), let hi = all.map({ $0.pitch }).max(), song.totalBeats > 0 else { return [] }
    let range = max(12, Int(hi) - Int(lo) + 4)
    func x(_ b: Double) -> CGFloat { geo.size.width * CGFloat(b / song.totalBeats) }
    func y(_ p: UInt8, _ h: CGFloat) -> CGFloat {
      let rel = Double(Int(p) - Int(lo) + 2) / Double(range)
      return geo.size.height * CGFloat(1.0 - rel) - h/2
    }
    var out: [NV] = []
    for (i, n) in song.chords.enumerated() {
      out.append(NV(id: "c\(i)", x: x(n.startBeats), y: y(n.pitch, 8), w: max(4, x(n.startBeats+n.durationBeats)-x(n.startBeats)), h: 8, color: .purple))
    }
    for (i, n) in song.melody.enumerated() {
      out.append(NV(id: "m\(i)", x: x(n.startBeats), y: y(n.pitch, 6), w: max(3, x(n.startBeats+n.durationBeats)-x(n.startBeats)), h: 6, color: .blue))
    }
    for (i, n) in song.bass.enumerated() {
      out.append(NV(id: "b\(i)", x: x(n.startBeats), y: y(n.pitch, 6), w: max(3, x(n.startBeats+n.durationBeats)-x(n.startBeats)), h: 6, color: .green))
    }
    for (i, h) in song.drums.enumerated() {
      out.append(NV(id: "d\(i)", x: x(h.startBeats)-1.5, y: 2, w: 3, h: 6, color: h.midiNote == 36 ? .red : .gray))
    }
    return out
  }
}
