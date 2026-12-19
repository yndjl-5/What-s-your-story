import SwiftUI

struct ArrivalView: View {
    @Binding var ready: Bool
    let openDoor: () -> Void
    var body: some View {
        Button {
            openDoor()
            withAnimation(.easeInOut(duration: 1.1)) { ready = true }
        } label: {
            // The 433 × 708 artwork has a left handle and a right hinge.
            let width: CGFloat = 282 * 433 / 708
            let panelWidth = width * 314 / 433
            let panelHeight: CGFloat = 282 * 552 / 708
            let door = Image("任意門").resizable().scaledToFit()
                .frame(width: width, height: 282)
            door.overlay {
                ZStack {
                    PrintPhoto(name: StoryData.arrival[0].photos.first ?? StoryData.arrival[0].id, height: panelHeight - 12)
                    door.offset(x: 0.4, y: 1.6)
                        .frame(width: panelWidth, height: panelHeight).clipped()
                        .rotation3DEffect(.degrees(ready ? 90 : 0), axis: (0, 1, 0), anchor: .trailing)
                }
                .frame(width: panelWidth, height: panelHeight)
                .offset(x: -0.4, y: -1.6)
            }
            .frame(width: 190, height: 282)
        }.buttonStyle(.plain).accessibilityLabel("打開任意門").disabled(ready)
        if ready {
            Text(StoryData.arrival[0].title).font(.title2.bold())
            Text(StoryData.arrival[0].story).lineSpacing(7)
            let campus = StoryData.arrival[1]
            ScrollView(.horizontal) {
                HStack(spacing: 14) {
                    ForEach(campus.photos, id: \.self) { name in
                        PrintPhoto(name: name, height: 280)
                            .frame(width: 222)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }.scrollIndicators(.hidden)
            VStack(alignment: .leading, spacing: 16) {
                Text(campus.title).font(.title2.bold())
                Text(campus.story).lineSpacing(7)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ConcertView: View {
    @Binding var ready: Bool
    @State private var selected: ConcertMemory?
    @AppStorage("shows") private var shows = ""
    var body: some View {
        Text("My Live Diary").font(.system(.title, design: .serif).italic())
        Text("左右滑動，點票根讀故事").font(.callout)
        ScrollView(.horizontal) {
            HStack(spacing: 16) {
                ForEach(StoryData.concerts, id: \.ticket.id) { show in
                    Button {
                        selected = show
                        shows.record(show.ticket.id)
                        ready = true
                    } label: {
                        VStack(alignment: .leading, spacing: 13) {
                            Text("LIVE   ✶   ADMIT ONE").tracking(3).font(.caption.monospaced())
                            Text(show.ticket.title).font(.title.bold())
                            if !show.artist.isEmpty { Text(show.artist) }
                            if !show.venue.isEmpty { Text(show.venue) }
                            if !show.ticket.detail.isEmpty { Text(show.ticket.detail).monospacedDigit() }
                            Divider()
                            HStack(spacing: 3) {
                                ForEach(1...36, id: \.self) { i in
                                    Rectangle().frame(width: CGFloat(i % 4 + 1), height: 29)
                                }
                            }
                        }.padding(20).frame(width: 265).background(Color.gold.opacity(0.62))
                        .overlay(alignment: .top) { Rectangle().fill(Color.ink).frame(height: 5) }
                    }
                }
            }.scrollTargetLayout()
        }.scrollTargetBehavior(.viewAligned)
        if let selected {
            if !selected.song.isEmpty { Label(selected.song, systemImage: "music.note") }
            DiaryPage(memory: selected.ticket)
        }
    }
}

extension String {
    mutating func record(_ key: String) {
        if !split(separator: ",").contains(Substring(key)) { self += key + "," }
    }
    func countRecords(in ids: [String]) -> Int {
        Set(split(separator: ",").map(String.init)).intersection(ids).count
    }
}

struct TravelMapView: View {
    @Binding var ready: Bool
    @State private var selected: Memory?
    @AppStorage("stamps") private var stamps = ""
    var body: some View {
        Text("點地點蓋章   \(stamps.countRecords(in: StoryData.cities.map(\.stop.id))) / \(StoryData.cities.count)")
        ZStack {
            Path { p in
                p.move(to: CGPoint(x: 199, y: 18))
                p.addCurve(to: CGPoint(x: 89, y: 118), control1: CGPoint(x: 126, y: 39), control2: CGPoint(x: 141, y: 60))
                p.addCurve(to: CGPoint(x: 72, y: 253), control1: CGPoint(x: 52, y: 155), control2: CGPoint(x: 33, y: 218))
                p.addQuadCurve(to: CGPoint(x: 115, y: 318), control: CGPoint(x: 109, y: 276))
                p.addCurve(to: CGPoint(x: 211, y: 58), control1: CGPoint(x: 127, y: 212), control2: CGPoint(x: 181, y: 266))
                p.addQuadCurve(to: CGPoint(x: 199, y: 18), control: CGPoint(x: 240, y: 20))
            }.fill(Color.sky).allowsHitTesting(false)
            ForEach(StoryData.cities, id: \.stop.id) { city in
                let visited = stamps.split(separator: ",").contains(Substring(city.stop.id))
                Button {
                    selected = city.stop
                    stamps.record(city.stop.id)
                    ready = true
                } label: {
                    Text(city.stop.title).font(.subheadline.bold()).lineLimit(1).minimumScaleFactor(0.8).frame(width: 58, height: 58)
                        .background(visited ? Color.gold : Color.paper, in: Circle())
                        .overlay(Circle().strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 2, dash: [4,2])))
                        .rotationEffect(.degrees(visited ? -12 : 0))
                        .frame(width: 66, height: 66)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .position(x: city.x * 260, y: city.y * 330)
            }
        }.frame(width: 260, height: 330).animation(.spring, value: stamps)
        if let selected {
            // A scaled photo can extend above its clipped frame into the map.
            DiaryPage(memory: selected).contentShape(Rectangle())
        }
    }
}

struct DailyMemoryView: View {
    @Binding var ready: Bool
    @State private var selected: Memory?
    @AppStorage("diary") private var diary = ""
    var body: some View {
        Text("點一張相片，翻到那一天  ·  \(diary.countRecords(in: StoryData.days.map(\.id))) / \(StoryData.days.count)").font(.callout)
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
            ForEach(StoryData.days) { day in
                Button {
                    selected = day
                    diary.record(day.id)
                } label: {
                    VStack {
                        PrintPhoto(name: day.photos.first ?? day.id, height: 110)
                        Text(day.title).font(.callout)
                    }.padding(5).background(.white)
                    .rotationEffect(.degrees(day.id.count.isMultiple(of: 2) ? -3 : 3))
                }
            }
        }.sheet(item: $selected, onDismiss: { ready = true }) { day in
            ScrollView {
                DiaryPage(memory: day).padding(24)
                if day.id == StoryData.busID { BusRideView() }
                Button("回到照片牆") { selected = nil }
            }.presentationBackground(Color.paper).presentationDragIndicator(.visible)
        }
    }
}

private struct BusRideView: View {
    @State private var departed = false

    var body: some View {
        VStack {
            Button {
                withAnimation(.easeIn(duration: 0.55)) { departed = true }
            } label: {
                Label("點一下公車", systemImage: "bus.fill").font(.title2)
                    .offset(x: departed ? 550 : 0).opacity(departed ? 0 : 1)
            }.disabled(departed)
            if departed {
                Text(StoryData.missedBus).transition(.opacity)
                Button("等下一班") { departed = false }
            }
        }.padding().frame(maxWidth: .infinity).clipped()
    }
}
