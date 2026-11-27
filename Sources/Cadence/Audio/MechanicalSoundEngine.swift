import AVFoundation
import Foundation
import os

enum KeystrokeKind: UInt8, Sendable {
    case alpha = 0
    case space = 1
    case backspace = 2
    case error = 3
    case finishChime = 4
}

/// Real-time procedural stereo mechanical keyboard switch synthesizer.
/// Zero external audio files, zero audio-thread heap allocations, polyphonic up to 16 voices.
final class MechanicalSoundEngine: @unchecked Sendable {
    private struct Voice {
        var active: Bool = false
        var ageSamples: Int = 0
        var maxSamples: Int = 0
        var profile: SwitchSoundProfile = .thock
        var kind: KeystrokeKind = .alpha
        var pitchScale: Float = 1.0
        var gain: Float = 0.0
        var panL: Float = 0.707
        var panR: Float = 0.707
        var phase1: Float = 0.0
        var phase2: Float = 0.0
        var lpState: Float = 0.0
        var bpState1: Float = 0.0
        var bpState2: Float = 0.0
    }

    private struct SharedState {
        var voices: [Voice] = Array(repeating: Voice(), count: 16)
        var nextVoiceIndex: Int = 0
        var masterVolume: Float = 0.74
        var isEnabled: Bool = true
        var profile: SwitchSoundProfile = .thock
        var rngState: UInt32 = 0x51A7_C9E3
    }

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let lock = OSAllocatedUnfairLock(initialState: SharedState())
    private var isStarted = false

    func startIfNeeded() {
        guard !isStarted else { return }
        let sampleRate = max(44100.0, engine.outputNode.outputFormat(forBus: 0).sampleRate)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }

        let lockRef = self.lock
        let sr = Float(sampleRate)

        let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            guard abl.count >= 2,
                  let left = abl[0].mData?.assumingMemoryBound(to: Float.self),
                  let right = abl[1].mData?.assumingMemoryBound(to: Float.self)
            else { return noErr }

            let frames = Int(frameCount)
            for i in 0..<frames {
                left[i] = 0
                right[i] = 0
            }

            lockRef.withLockUnchecked { state in
                let vol = state.isEnabled ? state.masterVolume : 0.0
                guard vol > 0.0005 else { return }

                for vIdx in 0..<state.voices.count {
                    guard state.voices[vIdx].active else { continue }
                    var v = state.voices[vIdx]
                    let twoPi: Float = 2.0 * .pi

                    for i in 0..<frames {
                        let age = v.ageSamples
                        if age >= v.maxSamples {
                            v.active = false
                            break
                        }
                        let t = Float(age) / sr

                        // Fast xorshift noise
                        state.rngState ^= state.rngState << 13
                        state.rngState ^= state.rngState >> 17
                        state.rngState ^= state.rngState << 5
                        let white = (Float(Int32(bitPattern: state.rngState)) / Float(Int32.max))

                        var sample: Float = 0.0

                        if v.kind == .finishChime {
                            // Subtle horological two-harmonic crystal ping
                            let env1 = expf(-t * 4.2)
                            let env2 = expf(-t * 7.5)
                            v.phase1 += twoPi * (587.33 * v.pitchScale) / sr
                            v.phase2 += twoPi * (880.0 * v.pitchScale) / sr
                            sample = (sinf(v.phase1) * env1 * 0.65 + sinf(v.phase2) * env2 * 0.35) * 0.28
                        } else {
                            let kindPitch: Float = switch v.kind {
                            case .space: 0.72
                            case .backspace: 0.88
                            case .error: 0.64
                            default: 1.0
                            }
                            let p = v.pitchScale * kindPitch

                            switch v.profile {
                            case .thock:
                                // Deep lubed PBT bottom-out thock + subtle plastic snap
                                let bodyFreq = (158.0 * p) * (1.0 + 0.55 * expf(-t * 140.0))
                                v.phase1 += twoPi * bodyFreq / sr
                                let bodyEnv = expf(-t * 46.0)
                                let body = sinf(v.phase1) * bodyEnv * 0.78

                                let clickFreq = 520.0 * p
                                v.phase2 += twoPi * clickFreq / sr
                                let knock = sinf(v.phase2) * expf(-t * 190.0) * 0.32

                                // Low-passed impact burst
                                v.lpState += 0.16 * (white - v.lpState)
                                let impact = v.lpState * expf(-t * 210.0) * 0.55
                                sample = (body + knock + impact) * (v.kind == .error ? 0.55 : 0.92)

                            case .creamy:
                                // Marbly POM switch: resonant mid-pop + smooth damped tail
                                let marbFreq = (310.0 * p) * (1.0 + 0.42 * expf(-t * 180.0))
                                v.phase1 += twoPi * marbFreq / sr
                                let marb = sinf(v.phase1) * expf(-t * 68.0) * 0.64

                                let popFreq = 920.0 * p
                                v.phase2 += twoPi * popFreq / sr
                                let pop = sinf(v.phase2) * expf(-t * 240.0) * 0.36

                                v.lpState += 0.24 * (white - v.lpState)
                                let tap = v.lpState * expf(-t * 260.0) * 0.48
                                sample = (marb + pop + tap) * (v.kind == .error ? 0.55 : 0.88)

                            case .clicky:
                                // Crisp tactile click-bar + firm stem bottom-out
                                let clickFreq = 3150.0 * p
                                v.phase1 += twoPi * clickFreq / sr
                                let clickSnap = sinf(v.phase1) * expf(-t * 420.0) * 0.45

                                let stemFreq = 460.0 * p
                                v.phase2 += twoPi * stemFreq / sr
                                let stem = sinf(v.phase2) * expf(-t * 95.0) * 0.46

                                // High-passed crisp transient
                                let hp = white - v.lpState
                                v.lpState += 0.35 * (white - v.lpState)
                                let transient = hp * expf(-t * 380.0) * 0.58
                                sample = (clickSnap + stem + transient) * (v.kind == .error ? 0.5 : 0.78)

                            case .typewriter:
                                // Vintage mechanical strike bar + warm steel housing resonance
                                let strikeFreq = 1850.0 * p
                                v.phase1 += twoPi * strikeFreq / sr
                                let strike = sinf(v.phase1) * expf(-t * 320.0) * 0.42

                                let chassisFreq = 225.0 * p
                                v.phase2 += twoPi * chassisFreq / sr
                                let chassis = sinf(v.phase2) * expf(-t * 54.0) * 0.62

                                v.lpState += 0.42 * (white - v.lpState)
                                let clack = v.lpState * expf(-t * 170.0) * 0.72
                                sample = (strike + chassis + clack) * (v.kind == .error ? 0.5 : 0.82)

                            case .silent:
                                sample = 0.0
                            }
                        }

                        // Micro-attack anti-click ramp (first 14 samples)
                        let attack = age < 14 ? (Float(age) / 14.0) : 1.0
                        let out = sample * attack * v.gain * vol
                        left[i] += out * v.panL
                        right[i] += out * v.panR
                        v.ageSamples += 1
                    }

                    state.voices[vIdx] = v
                }
            }

            // Soft limiter to guarantee zero clipping during rapid 200+ WPM bursts
            for i in 0..<frames {
                left[i] = tanhf(left[i] * 1.15)
                right[i] = tanhf(right[i] * 1.15)
            }
            return noErr
        }

        self.sourceNode = node
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
            isStarted = true
        } catch {
            // Audio hardware unavailable in headless environment; fail gracefully.
        }
    }

    func configure(profile: SwitchSoundProfile, volume: Double, enabled: Bool) {
        lock.withLock { state in
            state.profile = profile
            state.masterVolume = Float(min(1.0, max(0.0, volume)))
            state.isEnabled = enabled && profile != .silent
        }
    }

    func playKeystroke(kind: KeystrokeKind = .alpha, keyHint: Character? = nil) {
        startIfNeeded()
        let sampleRate = max(44100.0, engine.outputNode.outputFormat(forBus: 0).sampleRate)

        // Subtle stereo pan based on QWERTY horizontal key position
        let pan = stereoPan(for: keyHint, kind: kind)
        let angle = (pan + 1.0) * 0.25 * Float.pi
        let panL = cosf(angle)
        let panR = sinf(angle)

        lock.withLock { state in
            guard state.isEnabled else { return }
            if state.profile == .silent && kind != .finishChime { return }

            let idx = state.nextVoiceIndex
            state.nextVoiceIndex = (idx + 1) % state.voices.count

            // Deterministic fast micro-variation per press
            state.rngState ^= state.rngState << 13
            state.rngState ^= state.rngState >> 17
            state.rngState ^= state.rngState << 5
            let unitRand = Float(state.rngState & 0xFFFF) / 65535.0 // 0...1

            var voice = Voice()
            voice.active = true
            voice.ageSamples = 0
            voice.maxSamples = kind == .finishChime ? Int(sampleRate * 0.9) : Int(sampleRate * 0.11)
            voice.profile = state.profile
            voice.kind = kind
            voice.pitchScale = kind == .finishChime ? 1.0 : (0.93 + unitRand * 0.14)
            voice.gain = kind == .space ? 0.92 : (0.76 + unitRand * 0.18)
            voice.panL = panL
            voice.panR = panR
            state.voices[idx] = voice
        }
    }

    private func stereoPan(for char: Character?, kind: KeystrokeKind) -> Float {
        if kind == .space || kind == .finishChime { return 0.0 }
        if kind == .backspace { return 0.26 }
        guard let c = char?.lowercased().first else { return 0.0 }
        let leftKeys = "qwertasdfgzxcvb12345"
        let rightKeys = "yuiophjklnm67890"
        if leftKeys.contains(c) { return -0.20 }
        if rightKeys.contains(c) { return 0.20 }
        return 0.0
    }
}
