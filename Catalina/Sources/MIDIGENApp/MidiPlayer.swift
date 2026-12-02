import Foundation
import AVFoundation

// Player compatibile Catalina (10.15): niente async/await, solo DispatchQueue
public final class MidiPlayer: ObservableObject {
  @Published public var isPlaying = false
  private var engine: AVAudioEngine?
  private var sampler: AVAudioUnitSampler?
  private var drumKit: AVAudioUnitSampler?
  private var workItems: [DispatchWorkItem] = []

  public init() {}

  func ensureEngine() throws {
    if engine == nil {
      let e = AVAudioEngine()
      let s = AVAudioUnitSampler()
      let d = AVAudioUnitSampler()
      e.attach(s); e.attach(d)
      e.connect(s, to: e.mainMixerNode, format: nil)
      e.connect(d, to: e.mainMixerNode, format: nil)
      try e.start()
      engine = e; sampler = s; drumKit = d
    }
  }

  public func play(song: MidiSong) {
    stop()
    do { try ensureEngine() } catch { return }
    guard let sampler = sampler, let drumKit = drumKit else { return }
    isPlaying = true
    let secPerBeat = 60.0 / max(20, song.bpm)
    struct Ev { var t: Double; var isDrum: Bool; var pitch: UInt8; var vel: UInt8; var dur: Double }
    var evs: [Ev] = []
    for n in song.melody { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
    for n in song.bass { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
    for n in song.chords { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
    for h in song.drums { evs.append(Ev(t: h.startBeats*secPerBeat, isDrum: true, pitch: h.midiNote, vel: h.velocity, dur: 0.25)) }
    evs.sort { $0.t < $1.t }
    workItems = []
    for e in evs {
      let on = DispatchWorkItem {
        if e.isDrum { drumKit.startNote(e.pitch, withVelocity: e.vel, onChannel: 9) }
        else { sampler.startNote(e.pitch, withVelocity: e.vel, onChannel: 0) }
      }
      let off = DispatchWorkItem {
        if e.isDrum { drumKit.stopNote(e.pitch, onChannel: 9) }
        else { sampler.stopNote(e.pitch, onChannel: 0) }
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + e.t, execute: on)
      DispatchQueue.main.asyncAfter(deadline: .now() + e.t + max(0.05, e.dur), execute: off)
      workItems.append(contentsOf: [on, off])
    }
    if let last = evs.last {
      let end = DispatchWorkItem { [weak self] in self?.isPlaying = false }
      DispatchQueue.main.asyncAfter(deadline: .now() + last.t + 1.2, execute: end)
      workItems.append(end)
    }
  }

  public func stop() {
    for w in workItems { w.cancel() }
    workItems = []
    sampler?.stopAllVoices(); drumKit?.stopAllVoices()
    isPlaying = false
  }
}
