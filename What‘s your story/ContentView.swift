import SwiftUI

struct ContentView: View {
    @State private var audio = AudioManager()
    @State private var started = false
    @State private var page: Int?
    @AppStorage("finished") private var finished = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.paper.ignoresSafeArea()
                if let page {
                    if page == 7 {
                        HiddenTrackView()
                    } else {
                        ChapterView(index: page, audio: audio) {
                            finished = max(finished, page + 1)
                            self.page = page + 1
                        }.id(page)
                    }
                } else if started {
                    AlbumHomeView(finished: finished) { self.page = $0 }
                } else {
                    OpeningView { started = true }
                }
            }
            .animation(.easeInOut(duration: 0.45), value: started)
            .animation(.easeInOut(duration: 0.45), value: page)
            .onChange(of: page) { audio.stop() }
            .toolbar {
                if page != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("曲目", systemImage: "chevron.left") { page = nil }
                    }
                }
            }
        }.tint(.ink).foregroundStyle(Color.ink).preferredColorScheme(.light)
    }
}

struct OpeningView: View {
    let start: () -> Void
    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 24) {
                    Text("STEREO    ✳    TW – 2026").font(.caption.monospaced()).tracking(3)
                    Divider()
                    Text("Hidden Track").font(.system(size: 50, weight: .bold, design: .serif)).italic().minimumScaleFactor(0.6).lineLimit(1)
                    Text("What's Your Story?").font(.title2.bold()).tracking(1).lineLimit(1).minimumScaleFactor(0.75)
                    Disc().frame(maxWidth: min(330, geo.size.height * 0.38)).padding(.vertical)
                    Text("七首歌，四個月，一座島。").tracking(2)
                    Button(action: start) { ActionLabel(title: "▶   開始播放故事") }
                }.padding(28).frame(minHeight: geo.size.height)
            }
        }
    }
}

struct AlbumHomeView: View {
    let finished: Int
    let open: (Int) -> Void
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 20) {
                    Disc().frame(width: 94).padding(8).background(Color.sky.opacity(0.45))
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Hidden Track").font(.system(.title, design: .serif).bold()).italic()
                        Text("What's Your Story?").lineLimit(1).minimumScaleFactor(0.75)
                        Text(StoryData.period).font(.caption.monospaced())
                    }
                }
                Text("故事進度   \(finished) / 7").font(.caption)
                ProgressView(value: Double(finished), total: 7).tint(.gold)
                ForEach(StoryData.tracks.indices, id: \.self) { i in
                    let track = StoryData.tracks[i]
                    Button { open(i) } label: {
                        HStack(spacing: 16) {
                            Text("0\(i+1)").font(.title3.monospaced())
                            VStack(alignment: .leading, spacing: 5) {
                                Text(track.title).font(.headline)
                                Text(track.theme).font(.caption)
                            }
                            Spacer()
                            Image(systemName: i < finished ? "checkmark.circle.fill" : i == finished ? "play.fill" : "lock")
                        }.contentShape(Rectangle())
                    }.disabled(i > finished).opacity(i > finished ? 0.55 : 1)
                    Divider()
                }
                Button { open(7) } label: {
                    Label(finished == 7 ? "Hidden Track  ·  我的專輯" : "Hidden Track  ·  完成七章解鎖", systemImage: finished == 7 ? "music.note" : "lock")
                        .padding().frame(maxWidth: .infinity).background(Color.gold.opacity(0.45))
                }.disabled(finished < 7)
            }.padding(24)
        }.buttonStyle(.plain)
    }
}

struct ChapterView: View {
    let index: Int
    let audio: AudioManager
    let next: () -> Void
    @State private var intro = true
    @State private var ready = false
    @AppStorage("finished") private var finished = 0
    var track: StoryTrack { StoryData.tracks[index] }

    var body: some View {
        ZStack {
            if intro {
                VStack(spacing: 32) {
                    Text("TRACK   0\(index+1)").tracking(5).font(.caption.monospaced())
                    Text(track.title).font(.largeTitle.bold())
                    Rectangle().fill(Color.gold).frame(width: 52, height: 2)
                    Text(track.quote).font(.title3).lineSpacing(8)
                    Button("進入故事 →") { intro = false }.padding()
                }.multilineTextAlignment(.center).padding(30)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.sky.opacity(0.3).ignoresSafeArea())
                .task {
                    try? await Task.sleep(for: .seconds(3.5))
                    if !Task.isCancelled { intro = false }
                }
            } else {
                ScrollView {
                    VStack(spacing: 22) {
                        Text("TRACK 0\(index+1)   /   \(track.title)").font(.caption.monospaced())
                        if let heading = track.heading {
                            VStack(spacing: 5) {
                                Text(heading).font(.title2.bold())
                                Text(track.theme).font(.subheadline)
                            }
                        } else {
                            Text(track.theme).font(.title2.bold())
                        }
                        switch index {
                        case 0: ArrivalView(ready: $ready) { audio.start(track) }
                        case 1, 5: PackingView(leaving: index == 5, ready: $ready) { audio.start(track) }
                        case 2: ConcertView(ready: $ready)
                        case 3: TravelMapView(ready: $ready)
                        case 4: DailyMemoryView(ready: $ready)
                        default: EndingView(ready: $ready) { audio.start(track) }
                        }
                        if ready {
                            Button(action: next) {
                                ActionLabel(title: index == 6 ? "Hidden Track  ·  建立我的專輯" : "下一首   →")
                            }
                        }
                    }.padding(22)
                }.background(index == 5 ? Color.sky.opacity(0.28) : Color.clear)
            }
        }.animation(.easeInOut(duration: 0.8), value: intro)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if audio.track?.title == track.title {
                MiniPlayer(audio: audio, track: track)
            }
        }
        .onChange(of: intro) { _, showingIntro in
            if !showingIntro && (1...4).contains(index) { audio.start(track) }
        }
        .onChange(of: ready) { _, done in
            if done { finished = max(finished, index + 1) }
        }
    }
}

#Preview { ContentView() }
