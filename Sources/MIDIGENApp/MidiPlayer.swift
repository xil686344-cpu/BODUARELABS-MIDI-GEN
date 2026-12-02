import Foundation
import AVFoundation
import Combine

@MainActor
public final class MidiPlayer: ObservableObject {
  @Published public var isPlaying = false
  private var engine: AVAudioEngine?
  private var sampler: AVAudioUnitSampler?
  private var drums: AVAudioUnitSampler?
  private var playTask: Task<Void, Never>?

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
      engine = e; sampler = s; drums = d
    }
  }

  public func play(song: MidiSong) {
    stop()
    isPlaying = true
    playTask = Task { @MainActor in
      do {
        try ensureEngine()
        guard let sampler, let drums else { return }
        let secPerBeat = 60.0 / max(20, song.bpm)
        struct Ev { var t: Double; var isDrum: Bool; var pitch: UInt8; var vel: UInt8; var dur: Double }
        var evs: [Ev] = []
        for n in song.melody { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
        for n in song.bass { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
        for n in song.chords { evs.append(Ev(t: n.startBeats*secPerBeat, isDrum: false, pitch: n.pitch, vel: n.velocity, dur: n.durationBeats*secPerBeat)) }
        for h in song.drums { evs.append(Ev(t: h.startBeats*secPerBeat, isDrum: true, pitch: h.midiNote, vel: h.velocity, dur: 0.25)) }
        evs.sort { $0.t < $1.t }
        let t0 = CFAbsoluteTimeGetCurrent()
        for e in evs {
          if (Task.isCancelled) { break }
          let now = CFAbsoluteTimeGetCurrent() - t0
          let wait = e.t - now
          if (wait > 0) { try? await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000)) }
          if (Task.isCancelled) { break }
          if (e.isDrum) { drums.startNote(e.pitch, withVelocity: e.vel, onChannel: 9) }
          else { sampler.startNote(e.pitch, withVelocity: e.vel, onChannel: 0) }
          Task.detached { [sampler, drums] in
            try? await Task.sleep(nanoseconds: UInt64(max(0.05, e.dur) * 1_000_000_000))
            await MainActor.run {
              if (e.isDrum) { drums.stopNote(e.pitch, onChannel: 9) }
              else { sampler.stopNote(e.pitch, onChannel: 0) }
            }
          }
        }
        if let last = evs.last {
          let now = CFAbsoluteTimeGetCurrent() - t0
          let rest = last.t + 1.0 - now
          if (rest > 0) { try? await Task.sleep(nanoseconds: UInt64(rest * 1_000_000_000)) }
        }
      } catch {}
      isPlaying = false
    }
  }

  public func stop() {
    playTask?.cancel(); playTask = nil
    sampler?.stopAllVoices(); drums?.stopAllVoices()
    isPlaying = false
  }
}
