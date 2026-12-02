import Foundation

// MARK: - v1.3 Suno-style MIDI: struttura + prompt + dado
// Replica l'idea Suno (brano con sezioni/energia/hook) ma in MIDI.

public struct SectionInfo: Hashable {
  public var name: String
  public var startBar: Int
  public var bars: Int
  public var energy: Double
}

public struct SunoResult {
  public var song: MidiSong
  public var sections: [SectionInfo]
  public var promptUsed: String
  public var bpm: Double
}

public struct DiceParams {
  public var key: Int
  public var scale: String
  public var chord: String
  public var bpm: Double
  public var genres: [GenreMix]
  public var density: Double
  public var swing: Double
  public var humanize: Double
  public var bars: Int
  public var seed: UInt64
}

// Prompt -> parametri. Riconosce ITA + ENG.
public func parsePrompt(_ prompt: String) -> (genres: [GenreMix]?, bpm: Double?, scale: String?, chord: String?, energy: Double?) {
  let p = prompt.lowercased()
  var g: [Genre: Double] = [:]
  func add(_ genre: Genre, _ w: Double) { g[genre] = max(g[genre] ?? 0, w) }
  if (p.contains("trap")) { add(.trap, 1.0) }
  if (p.contains("techno")) { add(.techno, 1.0) }
  if (p.contains("house") || p.contains("dance")) { add(.house, 1.0) }
  if (p.contains("dnb") || p.contains("drum") || p.contains("jungle")) { add(.dnb, 1.0) }
  if (p.contains("lofi") || p.contains("lo-fi") || p.contains("chill") || p.contains("study")) { add(.lofi, 0.9); add(.jazz, 0.5) }
  if (p.contains("jazz") || p.contains("bop")) { add(.jazz, 1.0) }
  if (p.contains("rock")) { add(.rock, 1.0) }
  if (p.contains("funk")) { add(.funk, 1.0) }
  if (p.contains("reggaeton") || p.contains("dembow") || p.contains("latin")) { add(.reggaeton, 1.0) }
  if (p.contains("dubstep") || p.contains("aggress") || p.contains("drop")) { add(.dubstep, 1.0) }
  if (p.contains("boombap") || p.contains("boom") || p.contains("hip hop") || p.contains("hip-hop")) { add(.boomBap, 1.0) }
  if (p.contains("pop") || p.contains("radio")) { add(.pop, 1.0) }
  if (p.contains("dark") || p.contains("cupo") || p.contains("notte")) { add(.trap, 0.8); add(.dubstep, 0.5) }
  if (p.contains("happy") || p.contains("felice") || p.contains("estate") || p.contains("party")) { add(.house, 0.8); add(.pop, 0.7) }
  if (p.contains("epic") || p.contains("cinematic") || p.contains("film")) { add(.techno, 0.6); add(.rock, 0.6) }
  var bpm: Double? = nil
  if (p.contains("slow") || p.contains("lento") || p.contains("ballad")) { bpm = 80 }
  if (p.contains("fast") || p.contains("veloce") || p.contains("hard")) { bpm = 140 }
  if (p.contains("128") || p.contains("club")) { bpm = 128 }
  if (p.contains("174") || p.contains("jungle")) { bpm = 174 }
  if (p.contains("90") || p.contains("boom bap")) { bpm = 90 }
  var scale: String? = nil
  if (p.contains("major") || p.contains("maggiore") || p.contains("happy") || p.contains("estate")) { scale = "Maggiore" }
  if (p.contains("minor") || p.contains("minore") || p.contains("dark") || p.contains("sad") || p.contains("triste")) { scale = "Minore naturale" }
  if (p.contains("blues")) { scale = "Blues" }
  if (p.contains("dorian") || p.contains("dorico")) { scale = "Dorico" }
  var energy: Double? = nil
  if (p.contains("soft") || p.contains("piano") || p.contains("ambient")) { energy = 0.45 }
  if (p.contains("anthem") || p.contains("banger") || p.contains("drop") || p.contains("stadium")) { energy = 1.0 }
  let genres = g.isEmpty ? nil : g.map { GenreMix($0.key, $0.value) }
  return (genres, bpm, scale, nil, energy)
}

public func rollDice(bars: Int = 8) -> DiceParams {
  let seed = UInt64.random(in: 1...UInt64.max)
  var rng = SeededRNG(seed)
  let keys = Array(0..<12)
  let scales = Array(midiScales.keys)
  let chords = Array(chordProgressions.keys)
  // 1-3 generi con pesi musicali sensati
  let pool: [Genre] = [.pop, .trap, .techno, .house, .dnb, .lofi, .rock, .funk, .jazz, .reggaeton, .dubstep, .boomBap]
  let n = 1 + rng.nextInt(3)
  var picked: [Genre] = []
  while (picked.count < n) {
    let c = pool[rng.nextInt(pool.count)]
    if (!picked.contains(c)) { picked.append(c) }
  }
  // BPM coerente col primo genere
  let baseBPM: Double
  switch (picked[0]) {
    case .dnb: baseBPM = 174
    case .techno, .house: baseBPM = 126 + Double(rng.nextInt(6))
    case .trap, .dubstep: baseBPM = 140 + Double(rng.nextInt(10)) - 5
    case .boomBap: baseBPM = 88 + Double(rng.nextInt(8))
    case .lofi, .jazz: baseBPM = 78 + Double(rng.nextInt(14))
    case .reggaeton: baseBPM = 96 + Double(rng.nextInt(8))
    case .rock: baseBPM = 120 + Double(rng.nextInt(20))
    default: baseBPM = 100 + Double(rng.nextInt(30))
  }
  return DiceParams(
    key: keys[rng.nextInt(keys.count)],
    scale: scales[rng.nextInt(scales.count)],
    chord: chords[rng.nextInt(chords.count)],
    bpm: baseBPM,
    genres: picked.map { GenreMix($0, 0.6 + rng.nextDouble()*0.4) },
    density: 0.45 + rng.nextDouble()*0.4,
    swing: Double(rng.nextInt(40))/100.0,
    humanize: 0.15 + rng.nextDouble()*0.35,
    bars: bars,
    seed: seed
  )
}

// Struttura stile Suno: Intro -> Verse -> Chorus -> Verse -> Chorus -> Bridge -> Outro
func arrangeSuno(totalBars: Int) -> [(name: String, bars: Int, energy: Double)] {
  if (totalBars <= 4) { return [("Intro",1,0.35),("Chorus",2,1.0),("Outro",totalBars-3,0.4)] }
  if (totalBars <= 8) {
    return [("Intro",1,0.35),("Verse",2,0.6),("Chorus",2,1.0),("Verse",1,0.65),("Chorus",1,1.0),("Outro",1,0.4)]
  }
  // 16: struttura completa
  if (totalBars >= 16) {
    return [("Intro",2,0.35),("Verse",4,0.6),("Chorus",4,1.0),("Verse",2,0.65),("Chorus",2,1.0),("Bridge",1,0.75),("Outro",1,0.4)]
  }
  // altri: proporzionale
  let names: [(String, Double, Double)] = [("Intro",0.12,0.35),("Verse",0.25,0.6),("Chorus",0.25,1.0),("Verse",0.13,0.65),("Chorus",0.15,1.0),("Outro",0.1,0.4)]
  var out: [(String, Int, Double)] = []
  var used = 0
  for (i, s) in names.enumerated() {
    var b = Int((Double(totalBars) * s.1).rounded())
    if (i == names.count-1) { b = totalBars - used }
    if (b <= 0) { continue }
    out.append((s.0, b, s.2)); used += b
  }
  return out
}

public func generateSuno(prompt: String = "", key: Int? = nil, scale: String? = nil, chord: String? = nil,
  bars: Int = 8, bpm: Double? = nil, density: Double = 0.65, swing: Double = 0.0, humanize: Double = 0.2,
  genres: [GenreMix]? = nil, seed: UInt64? = nil) -> SunoResult {
  let parsed = parsePrompt(prompt)
  let sd = seed ?? UInt64.random(in: 1...UInt64.max)
  var rng = SeededRNG(sd)
  let g = (genres?.isEmpty == false ? genres : nil) ?? parsed.genres ?? [GenreMix(.pop, 1.0)]
  let bpmF = bpm ?? parsed.bpm ?? 120
  let scaleF = scale ?? parsed.scale ?? "Minore naturale"
  let chordF = chord ?? "Pop I-V-vi-IV"
  let energyBoost = parsed.energy ?? 0.8
  let keyF = key ?? rng.nextInt(12)
  let plan = arrangeSuno(totalBars: bars)
  var mel: [MidiNote] = []
  var bass: [MidiNote] = []
  var chords: [MidiNote] = []
  var drums: [DrumHit] = []
  var sections: [SectionInfo] = []
  var barCursor = 0
  var hook: [MidiNote] = [] // hook del primo chorus
  var isFirstChorusDone = false
  for (sec in plan) {
    let secGenres: [GenreMix]
    if (sec.name == "Chorus") { secGenres = g }
    else if (sec.name == "Verse") { secGenres = [g[0]] + (g.count > 1 ? [GenreMix(g[1].genre, g[1].weight*0.4)] : []) }
    else if (sec.name == "Bridge" && g.count > 1) { secGenres = [g[1]] }
    else { secGenres = [g[0]] }
    let e = sec.energy * (0.7 + 0.3*energyBoost)
    let part = generateHybrid(keyRoot: keyF, scaleName: scaleF, bars: sec.bars, bpm: bpmF,
      density: min(1.0, density * (0.5 + e)), seed: UInt64(rng.next() % UInt64.max),
      genres: secGenres, chordName: chordF, swing: swing, humanize: humanize)
    let off = Double(barCursor * 4)
    func shift(_ n: MidiNote) -> MidiNote {
      var m = n; m.startBeats += off; m.id = UUID(); return m
    }
    var pMel = part.melody.map(shift)
    // hook: primo chorus -> salva, chorus dopo -> riusa trasposto
    if (sec.name == "Chorus" && !isFirstChorusDone) {
      if let first = pMel.first {
        let hookBar = first.startBeats
        hook = pMel.filter { $0.startBeats < hookBar + 4.0 }
      }
      isFirstChorusDone = true
    } else if (sec.name == "Chorus" && !hook.isEmpty) {
      // variazione hook: trasponi di +/-2 semitoni su 30% note
      let t = rng.nextDouble() < 0.5 ? 0 : (rng.nextDouble() < 0.5 ? 2 : -2)
      let hookBar = Double(barCursor * 4)
      let base = hook.map { h -> MidiNote in
        var m = h
        let np = Int(h.pitch) + t
        m.pitch = UInt8(min(127, max(0, np)))
        m.startBeats = hookBar + (h.startBeats.truncatingRemainder(dividingBy: 4.0))
        m.id = UUID()
        return m
      }
      // sostituisci prima battuta del chorus col hook
      pMel.removeAll { $0.startBeats < hookBar + 4.0 }
      pMel.append(contentsOf: base)
    }
    // energia: velocity scaling
    let vMul = 0.85 + 0.3 * e
    pMel = pMel.map { var m = $0; m.velocity = UInt8(min(127, Int(Double(m.velocity)*vMul))); return m }
    mel.append(contentsOf: pMel)
    bass.append(contentsOf: part.bass.map(shift))
    chords.append(contentsOf: part.chords.map(shift))
    drums.append(contentsOf: part.drums.map { d -> DrumHit in
      var x = d; x.startBeats += off; x.id = UUID()
      x.velocity = UInt8(min(127, Int(Double(d.velocity)*vMul))); return x
    })
    // fill di fine sezione + crash inizio prossima (tranne outro)
    if (sec.name != "Outro") {
      let fillAt = Double((barCursor + sec.bars) * 4) - 0.5
      for k in 0..<4 {
        drums.append(DrumHit(startBeats: fillAt + Double(k)*0.125, midiNote: 38, velocity: UInt8(90+k*8)))
      }
    }
    if (sec.name != "Intro") {
      drums.append(DrumHit(startBeats: Double(barCursor*4), midiNote: 49, velocity: 100))
    }
    sections.append(SectionInfo(name: sec.name, startBar: barCursor, bars: sec.bars, energy: e))
    barCursor += sec.bars
  }
  let song = MidiSong(bpm: bpmF, melody: mel, bass: bass, chords: chords, drums: drums, bars: bars, genresUsed: g.map { $0.genre.rawValue })
  return SunoResult(song: song, sections: sections, promptUsed: prompt, bpm: bpmF)
}
