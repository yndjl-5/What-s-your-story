import SwiftUI

struct MiniPlayer: View {
    let audio: AudioManager
    let track: StoryTrack

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "opticaldisc.fill")
                .font(.title2)
                .rotationEffect(.degrees(audio.currentTime * 24))
                .animation(audio.isPlaying ? .linear(duration: 0.1) : nil, value: audio.currentTime)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(track.title).font(.subheadline.bold()).lineLimit(2)
                if audio.unavailable {
                    Text("音訊暫時無法播放").font(.caption)
                } else {
                    ProgressView(value: min(audio.currentTime, audio.end), total: max(audio.end, 1))
                    Text(Duration.seconds(audio.currentTime.rounded(.down)), format: .time(pattern: .minuteSecond))
                        .font(.caption.monospacedDigit())
                }
            }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 5)
            if !audio.unavailable {
                Button(action: audio.replay) {
                    Label("重新播放", systemImage: "arrow.counterclockwise").frame(width: 44, height: 44)
                }
                Button(action: audio.togglePlayback) {
                    Label(audio.isPlaying ? "暫停" : "播放", systemImage: audio.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 44, height: 44)
                }
                Button(action: audio.toggleMute) {
                    Label(audio.isMuted ? "取消靜音" : "靜音", systemImage: audio.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .frame(width: 44, height: 44)
                }
            }
        }.labelStyle(.iconOnly).buttonStyle(.plain)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(Color.paper).overlay(alignment: .top) { Divider() }
    }
}
