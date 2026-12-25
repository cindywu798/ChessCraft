import AVFoundation
import Foundation

public enum ChessSoundEffect: Sendable {
    case move
    case capture
    case check
    case castle
    case success
    case error
}

@MainActor
public final class SoundEngine {
    public static let shared = SoundEngine()

    private var engine: AVAudioEngine?
    private var player: AVAudioPlayerNode?
    private let sampleRate: Double = 44_100
    private var format: AVAudioFormat?
    private var buffers: [ChessSoundEffect: AVAudioPCMBuffer] = [:]
    private var isPrepared = false

    private init() {}

    private func prepareIfNeeded() {
        guard !isPrepared else { return }
        isPrepared = true

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Audio session optional in simulators
        }

        let audioEngine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }

        audioEngine.attach(playerNode)
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: fmt)
        audioEngine.mainMixerNode.outputVolume = 0.72

        self.engine = audioEngine
        self.player = playerNode
        self.format = fmt

        buffers[.move] = synthesizeWoodTap(freq: 215, duration: 0.075, clickGain: 0.35)
        buffers[.capture] = synthesizeCaptureClack()
        buffers[.castle] = synthesizeDoubleTap()
        buffers[.check] = synthesizeCheckChime()
        buffers[.success] = synthesizeSuccessChord()
        buffers[.error] = synthesizeSoftError()

        try? audioEngine.start()
    }

    public func play(_ effect: ChessSoundEffect, enabled: Bool) {
        guard enabled else { return }
        prepareIfNeeded()
        guard let audioEngine = engine, let playerNode = player, let buffer = buffers[effect] else { return }

        if !audioEngine.isRunning {
            try? audioEngine.start()
        }
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    private func makeBuffer(duration: Double) -> AVAudioPCMBuffer? {
        guard let fmt = format else { return nil }
        let frames = AVAudioFrameCount(sampleRate * duration)
        guard let buf = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: frames) else { return nil }
        buf.frameLength = frames
        return buf
    }

    /// Warm wooden piece-placement knock
    private func synthesizeWoodTap(freq: Double, duration: Double, clickGain: Double) -> AVAudioPCMBuffer? {
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let count = Int(buf.frameLength)
        var seed: UInt64 = 1234567
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let env = exp(-t * 58.0)
            let body = sin(2.0 * .pi * freq * t) * 0.55 + sin(2.0 * .pi * (freq * 2.15) * t) * 0.25
            seed = seed &* 6364136223846793005 &+ 1
            let noise = (Double(Int64(bitPattern: seed) >> 33) / Double(Int32.max)) * exp(-t * 190.0) * clickGain
            ch[i] = Float((body * env + noise) * 0.55)
        }
        return buf
    }

    /// Heavier solid wood clack for captures
    private func synthesizeCaptureClack() -> AVAudioPCMBuffer? {
        let duration = 0.115
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let count = Int(buf.frameLength)
        var seed: UInt64 = 9876543
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let env1 = exp(-t * 48.0)
            let body1 = sin(2.0 * .pi * 175.0 * t) * 0.65 + sin(2.0 * .pi * 390.0 * t) * 0.30
            let t2 = max(0.0, t - 0.022)
            let env2 = t > 0.022 ? exp(-t2 * 70.0) : 0.0
            let body2 = sin(2.0 * .pi * 270.0 * t2) * 0.45
            seed = seed &* 6364136223846793005 &+ 1
            let noise = (Double(Int64(bitPattern: seed) >> 33) / Double(Int32.max)) * exp(-t * 140.0) * 0.45
            ch[i] = Float((body1 * env1 + body2 * env2 + noise) * 0.55)
        }
        return buf
    }

    /// Double wood tap for castling (King + Rook)
    private func synthesizeDoubleTap() -> AVAudioPCMBuffer? {
        let duration = 0.19
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let count = Int(buf.frameLength)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            var sample = sin(2.0 * .pi * 210.0 * t) * exp(-t * 55.0) * 0.5
            if t > 0.085 {
                let t2 = t - 0.085
                sample += sin(2.0 * .pi * 245.0 * t2) * exp(-t2 * 55.0) * 0.5
            }
            ch[i] = Float(sample * 0.6)
        }
        return buf
    }

    /// Crisp warm brass chime for Check
    private func synthesizeCheckChime() -> AVAudioPCMBuffer? {
        let duration = 0.28
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let count = Int(buf.frameLength)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let attack = min(1.0, t / 0.008)
            let env = attack * exp(-t * 11.0)
            let tone = sin(2.0 * .pi * 659.25 * t) * 0.55 + sin(2.0 * .pi * 987.77 * t) * 0.30
            ch[i] = Float(tone * env * 0.42)
        }
        return buf
    }

    /// Warm ascending acoustic marimba triad for lesson/puzzle completion
    private func synthesizeSuccessChord() -> AVAudioPCMBuffer? {
        let duration = 0.52
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let notes: [(Double, Double)] = [(523.25, 0.0), (659.25, 0.085), (783.99, 0.17)]
        let count = Int(buf.frameLength)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            var sum = 0.0
            for (freq, start) in notes where t >= start {
                let dt = t - start
                let attack = min(1.0, dt / 0.01)
                let env = attack * exp(-dt * 9.5)
                sum += (sin(2.0 * .pi * freq * dt) * 0.7 + sin(2.0 * .pi * freq * 2.0 * dt) * 0.15) * env
            }
            ch[i] = Float(sum * 0.32)
        }
        return buf
    }

    /// Gentle low muted thud for an incorrect attempt
    private func synthesizeSoftError() -> AVAudioPCMBuffer? {
        let duration = 0.18
        guard let buf = makeBuffer(duration: duration), let ch = buf.floatChannelData?[0] else { return nil }
        let count = Int(buf.frameLength)
        for i in 0..<count {
            let t = Double(i) / sampleRate
            let env = min(1.0, t / 0.01) * exp(-t * 20.0)
            let freq = 180.0 - 45.0 * t
            ch[i] = Float(sin(2.0 * .pi * freq * t) * env * 0.42)
        }
        return buf
    }
}
