import SwiftUI

struct EndingView: View {
    @Binding var ready: Bool
    let beginFarewell: () -> Void
    @State private var closed = false
    @State private var airborne = false
    @State private var visible = 0

    private var summary: String {
        let places = stamps.countRecords(in: StoryData.cities.map(\.stop.id))
        let music = shows.countRecords(in: StoryData.concerts.map(\.ticket.id))
        let moments = diary.countRecords(in: StoryData.days.map(\.id))
        return "探索 \(places) 個地點  ·  翻閱 \(music) 則音樂紀錄  ·  收藏 \(moments) 個日常"
    }
    @AppStorage("stamps") private var stamps = ""
    @AppStorage("shows") private var shows = ""
    @AppStorage("diary") private var diary = ""

    var body: some View {
        if !airborne {
            Button { withAnimation(.easeInOut(duration: 1)) { closed = true } } label: {
                VStack(spacing: 28) {
                    Suitcase(closed: closed)
                    Text(closed ? "登機中…" : "輕點行李箱，準備登機")
                }.padding(.vertical, 65)
            }.disabled(closed)
            .task(id: closed) {
                guard closed else { return }
                try? await Task.sleep(for: .seconds(1.5))
                if !Task.isCancelled { withAnimation(.easeInOut(duration: 1.8)) { airborne = true } }
            }
        } else {
            PrintPhoto(name: StoryData.window, height: 246).frame(width: 190)
                .clipShape(Capsule()).overlay(Capsule().stroke(Color.white, lineWidth: 12))
                .shadow(color: .ink.opacity(0.2), radius: 10).padding()
                .task {
                    do {
                        for count in 1...StoryData.farewell.count {
                            try await Task.sleep(for: .seconds(count == 1 ? 1 : 2.2))
                            if count == 1 { beginFarewell() }
                            withAnimation(.easeIn(duration: 1.2)) { visible = count }
                        }
                        try await Task.sleep(for: .seconds(1.6))
                        withAnimation(.easeIn(duration: 1)) { ready = true }
                    } catch { return }
                }
            ForEach(StoryData.farewell.prefix(visible), id: \.self) { paragraph in
                Text(paragraph).lineSpacing(8).frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
            }
            if ready {
                MemoryCardView(title: "What's Your Story?", subtitle: "\(StoryData.period)  ·  \(StoryData.tracks.count) Tracks", caption: summary, cover: nil, asset: StoryData.window)
                Label("Hidden Track 已解鎖", systemImage: "lock.open")
            }
        }
    }
}

struct MemoryCardView: View {
    let title: String
    let subtitle: String
    let caption: String
    let cover: Data?
    var asset = "personal"
    @State private var rendered: Image?

    var card: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("HIDDEN TRACK").tracking(3)
                Spacer()
                Image(systemName: "opticaldisc.fill")
            }.font(.caption.monospaced())
            PrintPhoto(name: asset, data: cover, height: 208)
            Text(title).font(.system(.title, design: .serif).bold())
            Text(subtitle).font(.caption.monospaced())
            Divider().overlay(Color.gold)
            Text(caption).font(.callout).lineSpacing(5)
        }.padding(20).foregroundStyle(Color.paper).background(Color.ink)
    }

    var body: some View {
        card
            .onChange(of: [title, subtitle, caption, asset]) { rendered = nil }
            .onChange(of: cover) { rendered = nil }
        if let rendered {
            ShareLink(item: rendered, preview: SharePreview(title, image: rendered)) {
                Label("分享回憶卡", systemImage: "square.and.arrow.up")
            }
        } else {
            Button("生成分享圖片") {
                let renderer = ImageRenderer(content: card.frame(width: 360).fixedSize(horizontal: false, vertical: true))
                renderer.scale = 3
                if let image = renderer.uiImage { rendered = Image(uiImage: image) }
            }
        }
    }
}
