import Foundation

// MARK: - Modelli (v1.2 con incrocio generi)
public struct MidiNote: Identifiable, Hashable {
  public var id = UUID()
  public var pitch: UInt8
  public var startBeats: Double
  public var durationBeats: Double
  public var velocity: UInt8
  public var channel: UInt8
  public init(pitch: UInt8, startBeats: Double, durationBeats: Double, velocity: UInt8, channel: UInt8 = 0) {
    self.pitch = pitch; self.startBeats = startBeats
    self.durationBeats = durationBeats; self.velocity = velocity; self.channel = channel
  }
}
public struct DrumHit: Identifiable, Hashable {
  public var id = UUID()
  public var startBeats: Double
  public var midiNote: UInt8
  public var velocity: UInt8
  public init(startBeats: Double, midiNote: UInt8, velocity: UInt8) {
    self.startBeats = startBeats; self.midiNote = midiNote; self.velocity = velocity
  }
}
public struct MidiSong {
  public var bpm: Double
  public var melody: [MidiNote]
  public var bass: [MidiNote]
  public var chords: [MidiNote]
  public var drums: [DrumHit]
  public var bars: Int
  public var genresUsed: [String]
  public var totalBeats: Double { Double(bars * 4) }
}

// Tutti i generi disponibili
public enum Genre: String, CaseIterable, Identifiable {
  case pop = "Pop"
  case trap = "Trap"
  case techno = "Techno"
  case boomBap = "Boom-Bap"
  case house = "House"
  case dnb = "DnB"
  case lofi = "LoFi"
  case rock = "Rock"
  case funk = "Funk"
  case jazz = "Jazz Bop"
  case reggaeton = "Reggaeton"
  case dubstep = "Dubstep"
  public var id: String { rawValue }
}
// compatibilita con v1.1
public typealias DrumStyle = Genre

public struct GenreMix: Hashable {
  public var genre: Genre
  public var weight: Double // 0...1
  public init(_ genre: Genre, _ weight: Double) { self.genre = genre; self.weight = weight }
}

public let midiScales: [String: [Int]] = [
  "Maggiore": [0,2,4,5,7,9,11],
  "Minore naturale": [0,2,3,5,7,8,10],
  "Minore armonica": [0,2,3,5,7,8,11],
  "Dorico": [0,2,3,5,7,9,10],
  "Misolidio": [0,2,4,5,7,9,10],
  "Pentatonica magg.": [0,2,4,7,9],
  "Pentatonica min.": [0,3,5,7,10],
  "Blues": [0,3,5,6,7,10]
]
public let noteNames = ["Do","Do#","Re","Re#","Mi","Fa","Fa#","Sol","Sol#","La","La#","Si"]
public let chordProgressions: [String: [Int]] = [
  "Pop I-V-vi-IV": [0,7,9,5],
  "Giro di Do": [0,9,5,7],
  "Minore i-VI-III-VII": [0,8,3,10],
  "Jazz ii-V-I-vi": [2,7,0,9],
  "Techno i-i-VII-VI": [0,0,10,8],
  "Blues I-IV-V": [0,5,7,7]
]

// Swing/densita base per genere (per incrocio)
func genreBase(_ g: Genre) -> (swing: Double, dens: Double) {
  switch g {
  case .pop: return (0.0, 0.6)
  case .trap: return (0.15, 0.7)
  case .techno: return (0.0, 0.75)
  case .boomBap: return (0.35, 0.55)
  case .house: return (0.05, 0.7)
  case .dnb: return (0.05, 0.8)
  case .lofi: return (0.3, 0.45)
  case .rock: return (0.0, 0.65)
  case .funk: return (0.15, 0.7)
  case .jazz: return (0.4, 0.5)
  case .reggaeton: return (0.1, 0.65)
  case .dubstep: return (0.1, 0.6)
  }
}

public struct SeededRNG {
  var s: UInt64
  init(_ seed: UInt64) { s = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
  mutating func next() -> UInt64 {
    s ^= s >> 12; s ^= s << 25; s ^= s >> 27
    return s &* 2685821657736338717
  }
  mutating func nextDouble() -> Double { Double(next() >> 11) / Double(1 << 53) }
  mutating func nextInt(_ n: Int) -> Int { Int(next() % UInt64(max(n,1))) }
  mutating func pick<T>(_ a: [T]) -> T { a[nextInt(a.count)] }
}

// compat v1.1: singolo genere
public func generateSong(keyRoot: Int = 0, scaleName: String = "Minore naturale",
  bars: Int = 8, bpm: Double = 120, density: Double = 0.6, seed: UInt64 = 7,
  drumStyle: DrumStyle = .pop, chordName: String = "Pop I-V-vi-IV",
  swing: Double = 0.0, humanize: Double = 0.2) -> MidiSong {
  return generateHybrid(keyRoot: keyRoot, scaleName: scaleName, bars: bars, bpm: bpm,
    density: density, seed: seed, genres: [GenreMix(drumStyle, 1.0)], chordName: chordName, swing: swing, humanize: humanize)
}

// v1.2: incrocio generi pesato
public func generateHybrid(keyRoot: Int = 0, scaleName: String = "Minore naturale",
  bars: Int = 8, bpm: Double = 120, density: Double = 0.6, seed: UInt64 = 7,
  genres: [GenreMix] = [GenreMix(.pop, 1.0)], chordName: String = "Pop I-V-vi-IV",
  swing: Double = 0.0, humanize: Double = 0.2) -> MidiSong {
  var rng = SeededRNG(seed)
  let active = genres.filter { $0.weight > 0.01 }
  let list = active.isEmpty ? [GenreMix(.pop, 1.0)] : active
  let wsum = list.map { $0.weight }.reduce(0, +)
  let norm = list.map { GenreMix($0.genre, $0.weight / wsum) }
  func pickGenre() -> Genre {
    var r = rng.nextDouble(); var acc = 0.0
    for m in norm { acc += m.weight; if (r <= acc) { return m.genre } }
    return norm.last!.genre
  }
  // swing/densita effettivi = media pesata + slider utente
  var baseSwing = 0.0, baseDens = 0.0
  for m in norm { let b = genreBase(m.genre); baseSwing += b.swing * m.weight; baseDens += b.dens * m.weight }
  let effSwing = min(0.6, max(0, swing + baseSwing * 0.5))
  let effDens = min(1.0, max(0.15, density * (0.7 + 0.6 * baseDens)))
  let intervals = midiScales[scaleName] ?? midiScales["Minore naturale"]!
  let roots = chordProgressions[chordName] ?? chordProgressions["Pop I-V-vi-IV"]!
  func degreeToPitch(_ degree: Int, octave: Int) -> UInt8 {
    let n = intervals.count
    var d = degree % n; if (d < 0) { d += n }
    let octShift = (degree >= 0 ? degree / n : (degree - n + 1) / n)
    let p = keyRoot + intervals[d] + (octave + octShift) * 12 + 12 * 5
    return UInt8(min(127, max(0, p)))
  }
  func rootPitch(_ semi: Int, octave: Int) -> UInt8 {
    UInt8(min(127, max(0, keyRoot + semi + octave * 12 + 12 * 5)))
  }
  func hum(_ b: Double) -> Double {
    guard humanize > 0 else { return b }
    return b + (rng.nextDouble()*2-1) * 0.02 * humanize * 5.0
  }
  func humVel(_ v: Int) -> UInt8 {
    let r = Double(rng.nextInt(100))/100.0 - 0.5
    return UInt8(min(127, max(1, Int(Double(v) + r * 20.0 * humanize))))
  }
  func sw(_ b: Double) -> Double {
    let e = (b * 2).rounded()
    if (Int(e) % 2 == 1 && effSwing > 0) { return b + effSwing * 0.18 }
    return b
  }
  // Melodia
  var melody: [MidiNote] = []
  var degree = rng.nextInt(intervals.count)
  for bar in 0..<bars {
    for step in 0..<8 {
      var beat = Double(bar*4) + Double(step)*0.5
      var prob = effDens * (step % 2 == 0 ? 1.0 : 0.75)
      if (step == 0) { prob = 0.95 }
      if (rng.nextDouble() > prob) { continue }
      let mv = rng.nextDouble()
      if (mv < 0.5) { degree += rng.pick([-1,1]) }
      else if (mv < 0.7) { degree += rng.pick([-2,2]) }
      else if (mv < 0.8) { degree = rng.nextInt(intervals.count) }
      if ((bar % 2 == 1) && step >= 6 && rng.nextDouble() < 0.4) { degree = 0 }
      let oct = rng.nextDouble() < 0.8 ? 0 : 1
      let dur: Double = rng.nextDouble() < 0.7 ? 0.5 : 1.0
      beat = hum(sw(beat))
      melody.append(MidiNote(pitch: degreeToPitch(degree, octave: oct),
        startBeats: beat, durationBeats: dur, velocity: humVel(70+rng.nextInt(45)), channel: 0))
    }
  }
  // Accordi + basso (basso segue genere dominante della battuta)
  var bass: [MidiNote] = []
  var chords: [MidiNote] = []
  var barGenres: [Genre] = []
  for bar in 0..<bars {
    let semi = roots[bar % roots.count]
    let rp = rootPitch(semi, octave: -2)
    let g = pickGenre(); barGenres.append(g)
    let bassBeats: [Double]
    switch g {
      case .techno, .house: bassBeats = [0,1,2,3]
      case .trap: bassBeats = [0, 1.5, 2]
      case .boomBap: bassBeats = [0, 1.75, 2, 3.5]
      case .dnb: bassBeats = [0, 2.5]
      case .dubstep: bassBeats = [0, 2.5]
      case .reggaeton: bassBeats = [0, 1.75, 2.5]
      case .funk: bassBeats = [0, 0.75, 1.5, 2.75]
      case .jazz: bassBeats = [0, 2]
      case .lofi: bassBeats = [0, 2.5]
      case .rock: bassBeats = [0, 1, 2, 3]
      case .pop: bassBeats = [0,1,2,3]
    }
    for qb in bassBeats {
      if (qb != 0 && rng.nextDouble() < 0.15) { continue }
      let bp: UInt8 = (qb == 3 && rng.nextDouble() < 0.4) ? UInt8(min(127, Int(rp)+7)) : rp
      let dd = (g == .techno || g == .house) ? 0.45 : 0.9
      bass.append(MidiNote(pitch: bp, startBeats: hum(Double(bar*4)+qb), durationBeats: dd,
        velocity: humVel(88+rng.nextInt(20)), channel: 1))
    }
    let c1 = rootPitch(semi, octave: 0)
    let third = scaleName.contains("Magg") ? 4 : 3
    let c2 = UInt8(min(127, Int(c1)+third))
    let c3 = UInt8(min(127, Int(c1)+7))
    for cp in [c1,c2,c3] {
      chords.append(MidiNote(pitch: cp, startBeats: hum(Double(bar*4)), durationBeats: 1.8,
        velocity: humVel(55+rng.nextInt(15)), channel: 2))
    }
  }
  // Batteria: pattern per genere dominante + ghost dal secondario
  var drums: [DrumHit] = []
  func kick(_ B: Double, _ o: Double, _ v: Int) { drums.append(DrumHit(startBeats: hum(B+o), midiNote: 36, velocity: humVel(v))) }
  func snare(_ B: Double, _ o: Double, _ v: Int, _ n: UInt8 = 38) { drums.append(DrumHit(startBeats: hum(B+o), midiNote: n, velocity: humVel(v))) }
  func hat(_ B: Double, _ o: Double, _ v: Int, _ n: UInt8 = 42) { drums.append(DrumHit(startBeats: hum(sw(B+o)), midiNote: n, velocity: humVel(v))) }
  for bar in 0..<bars {
    let B = Double(bar*4)
    let g = barGenres[bar]
    switch g {
    case .pop:
      for q in 0..<4 { kick(B,Double(q),q==0 ? 120:105); if(q==1||q==3){snare(B,Double(q),115)}; hat(B,Double(q),70); hat(B,Double(q)+0.5,55) }
    case .trap:
      kick(B,0,122); kick(B,1.5,110); kick(B,2.75,100); snare(B,2,120)
      for s in 0..<16 { var v = 60+(s%4==0 ? 15:0); if(bar%2==1 && s>=12){v=95}; hat(B,Double(s)*0.25,v) }
    case .techno:
      for q in 0..<4 { kick(B,Double(q),122); if(q==1||q==3){snare(B,Double(q),110,39)}; hat(B,Double(q)+0.5,85) }
      drums.append(DrumHit(startBeats: hum(B), midiNote: 49, velocity: humVel(bar%4==0 ? 95:60)))
    case .boomBap:
      kick(B,0,118); kick(B,1.75,100); snare(B,1,115); snare(B,3,115)
      for s in 0..<8 { hat(B,Double(s)*0.5,s%2==0 ? 72:52) }
    case .house:
      for q in 0..<4 { kick(B,Double(q),122); if(q==1||q==3){snare(B,Double(q),108,39)}; hat(B,Double(q)+0.5,88,46) }
      for s in 0..<16 { if (s%4 != 2) { hat(B,Double(s)*0.25,45) } }
    case .dnb:
      kick(B,0,120); kick(B,2.5,110); snare(B,1,118); snare(B,3,118)
      for s in 0..<16 { hat(B,Double(s)*0.25,s%2==0 ? 70:50) }
      hat(B,3.75,90,46)
    case .lofi:
      kick(B,0,110); kick(B,1.75,95); kick(B,2.5,90); snare(B,1,100); snare(B,3,100)
      for s in 0..<8 { hat(B,Double(s)*0.5,s%2==0 ? 62:45) }
    case .rock:
      kick(B,0,122); kick(B,2,115); snare(B,1,120); snare(B,3,120)
      for s in 0..<8 { hat(B,Double(s)*0.5,78) }
      if(bar%4==0){ drums.append(DrumHit(startBeats: hum(B), midiNote: 49, velocity: humVel(100))) }
    case .funk:
      kick(B,0,118); kick(B,0.75,95); kick(B,1.5,105); kick(B,2.75,100)
      snare(B,1,115); snare(B,3,115); snare(B,3.5,70)
      for s in 0..<16 { hat(B,Double(s)*0.25,s%4==0 ? 75:52) }
    case .jazz:
      kick(B,0,90); kick(B,2,85)
      hat(B,0,80,46); hat(B,1,70); hat(B,1.5,80,46); hat(B,2,70); hat(B,2.5,80,46); hat(B,3,70); hat(B,3.5,85,46)
      if(rng.nextDouble()<0.6){ snare(B,rng.pick([0.5,1.5,2.5,3.5]),80) }
    case .reggaeton:
      kick(B,0,118); kick(B,1.75,105); kick(B,2.5,110)
      snare(B,1,115); snare(B,3,115)
      for s in 0..<8 { hat(B,Double(s)*0.5,65) }
    case .dubstep:
      kick(B,0,124); kick(B,2.5,112); snare(B,2,124)
      for s in 0..<8 { hat(B,Double(s)*0.5,s%2==0 ? 68:48) }
    }
    // ghost: 30% probabilita di un colpo dal secondo genere
    if (norm.count > 1 && rng.nextDouble() < 0.3) {
      let others = norm.filter { $0.genre != g }
      if let o = others.pickRandom(using: &rng) {
        _ = o
        hat(B, Double(rng.nextInt(16))*0.25, 50)
      }
    }
    if (bar % 4 == 3 && g != .trap) {
      drums.append(DrumHit(startBeats: hum(B+3.75), midiNote: 49, velocity: humVel(85)))
    }
  }
  let used = Array(Set(barGenres.map { $0.rawValue })).sorted()
  return MidiSong(bpm: bpm, melody: melody, bass: bass, chords: chords, drums: drums, bars: bars, genresUsed: used)
}

extension Array {
  func pickRandom(using rng: inout SeededRNG) -> Element? {
    guard !isEmpty else { return nil }
    return self[rng.nextInt(count)]
  }
}

// MARK: - SMF (uguale v1.1)
func encodeVLQ(_ v: Int) -> [UInt8] {
  var val = v; var bytes: [UInt8] = [UInt8(val & 0x7F)]; val >>= 7
  while (val > 0) { bytes.insert(UInt8((val & 0x7F) | 0x80), at: 0); val >>= 7 }
  for i in 0..<(bytes.count-1) { bytes[i] |= 0x80 }
  return bytes
}
struct TrackEvent { var tick: Int; var bytes: [UInt8]; var order: Int }
func buildTrack(_ events: [TrackEvent]) -> Data {
  let sorted = events.sorted { a, b in a.tick == b.tick ? a.order < b.order : a.tick < b.tick }
  var d = Data(); var last = 0
  for e in sorted {
    let delta = max(0, e.tick - last); last = e.tick
    d.append(contentsOf: encodeVLQ(delta)); d.append(contentsOf: e.bytes)
  }
  d.append(contentsOf: [0x00, 0xFF, 0x2F, 0x00])
  return d
}
public func writeSMF(_ song: MidiSong, ticksPerQuarter: Int = 480) -> Data {
  return buildSongData(song, include: ["melody","bass","chords","drums"], ticksPerQuarter: ticksPerQuarter)
}
public func writeStems(_ song: MidiSong) -> [(String, Data)] {
  return [
    ("full", buildSongData(song, include: ["melody","bass","chords","drums"])),
    ("melody", buildSongData(song, include: ["melody"])),
    ("bass", buildSongData(song, include: ["bass"])),
    ("chords", buildSongData(song, include: ["chords"])),
    ("drums", buildSongData(song, include: ["drums"]))
  ]
}
func buildSongData(_ song: MidiSong, include: Set<String>, ticksPerQuarter: Int = 480) -> Data {
  func beatsToTick(_ b: Double) -> Int { Int((b * Double(ticksPerQuarter)).rounded()) }
  let mpq = Int((60_000_000.0 / max(20, song.bpm)).rounded())
  var cond: [TrackEvent] = [
    TrackEvent(tick: 0, bytes: [0xFF,0x58,0x04,0x04,0x02,0x18,0x08], order: 0),
    TrackEvent(tick: 0, bytes: [0xFF,0x51,0x03, UInt8((mpq>>16)&0xFF), UInt8((mpq>>8)&0xFF), UInt8(mpq&0xFF)], order: 1),
    TrackEvent(tick: 0, bytes: [0xFF,0x03,0x0C] + Array("MIDIGEN v1.2".utf8), order: 2)
  ]
  var t1: [TrackEvent] = [
    TrackEvent(tick: 0, bytes: [0xC0, 0x00], order: 0),
    TrackEvent(tick: 0, bytes: [0xC1, 0x20], order: 1),
    TrackEvent(tick: 0, bytes: [0xC2, 0x18], order: 2)
  ]
  var ord = 10
  if (include.contains("melody")) {
    for n in song.melody {
      let on = beatsToTick(n.startBeats), off = beatsToTick(n.startBeats + n.durationBeats)
      t1.append(TrackEvent(tick: on, bytes: [0x90, n.pitch, n.velocity], order: ord)); ord += 1
      t1.append(TrackEvent(tick: off, bytes: [0x80, n.pitch, 0x40], order: ord)); ord += 1
    }
  }
  if (include.contains("bass")) {
    for n in song.bass {
      let on = beatsToTick(n.startBeats), off = beatsToTick(n.startBeats + n.durationBeats)
      t1.append(TrackEvent(tick: on, bytes: [0x91, n.pitch, n.velocity], order: ord)); ord += 1
      t1.append(TrackEvent(tick: off, bytes: [0x81, n.pitch, 0x40], order: ord)); ord += 1
    }
  }
  if (include.contains("chords")) {
    for n in song.chords {
      let on = beatsToTick(n.startBeats), off = beatsToTick(n.startBeats + n.durationBeats)
      t1.append(TrackEvent(tick: on, bytes: [0x92, n.pitch, n.velocity], order: ord)); ord += 1
      t1.append(TrackEvent(tick: off, bytes: [0x82, n.pitch, 0x40], order: ord)); ord += 1
    }
  }
  var t2: [TrackEvent] = []
  if (include.contains("drums")) {
    for h in song.drums {
      let on = beatsToTick(h.startBeats), off = on + ticksPerQuarter/4
      t2.append(TrackEvent(tick: on, bytes: [0x99, h.midiNote, h.velocity], order: ord)); ord += 1
      t2.append(TrackEvent(tick: off, bytes: [0x89, h.midiNote, 0x40], order: ord)); ord += 1
    }
  }
  let tracks = [buildTrack(cond), buildTrack(t1), buildTrack(t2)]
  var out = Data()
  out.append(contentsOf: [0x4D,0x54,0x68,0x64, 0x00,0x00,0x00,0x06, 0x00,0x01])
  out.append(contentsOf: [UInt8((tracks.count>>8)&0xFF), UInt8(tracks.count&0xFF)])
  out.append(contentsOf: [UInt8((ticksPerQuarter>>8)&0xFF), UInt8(ticksPerQuarter&0xFF)])
  for t in tracks {
    out.append(contentsOf: [0x4D,0x54,0x72,0x6B])
    let len = t.count
    out.append(contentsOf: [UInt8((len>>24)&0xFF), UInt8((len>>16)&0xFF), UInt8((len>>8)&0xFF), UInt8(len&0xFF)])
    out.append(t)
  }
  return out
}
