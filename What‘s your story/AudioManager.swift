import AVFoundation
import Observation

@MainActor
@Observable
final class AudioManager {
    private(set) var track: StoryTrack?
    private(set) var isPlaying = false
    private(set) var isMuted = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var end: TimeInterval = 0
    private(set) var unavailable = false

    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var monitor: Task<Void, Never>?
    @ObservationIgnored private var transition: Task<Void, Never>?
    @ObservationIgnored private var fadeOut: Task<Void, Never>?

    private var volume: Float { isMuted ? 0 : min(1, max(0, track?.audio.volume ?? 0)) }

    static func resource(_ settings: AudioSettings) -> URL? {
        let bundle = Bundle.main
        return bundle.url(forResource: settings.audioFileName, withExtension: settings.fileExtension)
            ?? bundle.url(forResource: settings.audioFileName, withExtension: settings.fileExtension, subdirectory: "Audio")
    }

    func start(_ next: StoryTrack) {
        guard track?.title != next.title else { return }
        stop()
        track = next
        // Even a fast skip through the intro must wait for the previous song.
        transition = Task { [weak self, fadeOut] in
            await fadeOut?.value
            guard !Task.isCancelled, let self else { return }
            let settings = next.audio
            guard let url = Self.resource(settings),
                  let audio = try? AVAudioPlayer(contentsOf: url) else {
                unavailable = true
                return
            }
            end = min(settings.endTime ?? audio.duration, audio.duration)
            guard settings.startTime >= 0, settings.startTime < end else {
                unavailable = true
                return
            }
            player = audio
            replay()
        }
    }

    func stop() {
        transition?.cancel()
        monitor?.cancel()
        track = nil
        isPlaying = false
        unavailable = false
        currentTime = 0
        end = 0
        guard let old = player else { return }
        player = nil
        guard old.isPlaying else { old.stop(); return }
        old.setVolume(0, fadeDuration: 1)
        fadeOut = Task {
            try? await Task.sleep(for: .seconds(1))
            old.stop()
        }
    }

    func toggleMute() {
        isMuted.toggle()
        player?.setVolume(volume, fadeDuration: 0.08)
    }

    func togglePlayback() {
        guard let player else { return }
        if isPlaying {
            monitor?.cancel()
            player.pause()
            currentTime = player.currentTime
            isPlaying = false
        } else if currentTime >= end {
            replay()
        } else {
            play(fade: false)
        }
    }

    func replay() {
        guard let player, let track else { return }
        currentTime = track.audio.startTime
        player.currentTime = currentTime
        play(fade: true)
    }

    private func play(fade: Bool) {
        guard let player else { return }
        monitor?.cancel()
        player.volume = fade ? 0 : volume
        isPlaying = player.play()
        unavailable = !isPlaying
        guard isPlaying else { return }
        if fade { player.setVolume(volume, fadeDuration: 1) }
        monitor = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                guard let self, let audio = self.player else { return }
                if !audio.isPlaying || audio.currentTime >= end {
                    audio.pause()
                    currentTime = end
                    isPlaying = false
                    return
                }
                currentTime = audio.currentTime
            }
        }
    }
}
