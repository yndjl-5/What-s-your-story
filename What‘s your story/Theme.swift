import SwiftUI

extension Color {
    static let paper = Color(red: 245/255, green: 241/255, blue: 232/255)
    static let ink = Color(red: 38/255, green: 59/255, blue: 80/255)
    static let sky = Color(red: 168/255, green: 200/255, blue: 224/255)
    static let gold = Color(red: 217/255, green: 189/255, blue: 133/255)
}

struct Disc: View {
    @State private var turn = false
    var body: some View {
        ZStack {
            Circle().fill(Color.paper)
                .overlay { Image(StoryData.albumCover).resizable().scaledToFill() }
                .clipShape(Circle())
            Circle().fill(Color.paper).scaleEffect(0.12)
        }
        .aspectRatio(1, contentMode: .fit)
        .rotationEffect(.degrees(turn ? 360 : 0))
        .onAppear { withAnimation(.linear(duration: 32).repeatForever(autoreverses: false)) { turn = true } }
        .shadow(color: .ink.opacity(0.18), radius: 8, y: 6)
    }
}

struct PrintPhoto: View {
    let name: String
    var data: Data? = nil
    var height: CGFloat = 210

    var body: some View {
        GeometryReader { geo in
            if let photo = data.flatMap({ UIImage(data: $0) }) ?? UIImage(named: name) {
                // Limit the shift to the available crop so the frame stays filled.
                let overflow = max(0, (geo.size.width * photo.size.height / photo.size.width - height) / 2)
                let shift = min(StoryData.photoOffsets[name] ?? 0, overflow)
                Image(uiImage: photo).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: height)
                    .offset(y: shift).clipped()
            } else {
                ZStack {
                    LinearGradient(colors: [.sky, .paper, .gold], startPoint: .top, endPoint: .bottom)
                    Circle().fill(Color.gold).frame(width: height * 0.28)
                        .position(x: geo.size.width * 0.72, y: height * 0.32)
                    ForEach(0..<3) { i in
                        Path { p in
                            let w = geo.size.width
                            let y = height * (0.62 + CGFloat(i) * 0.13)
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addCurve(to: CGPoint(x: w, y: y - 12),
                                       control1: CGPoint(x: w * 0.3, y: y - 90 + CGFloat(i)*50),
                                       control2: CGPoint(x: w * 0.7, y: y + 65 - CGFloat(i)*45))
                            p.addLine(to: CGPoint(x: w, y: height))
                            p.addLine(to: CGPoint(x: 0, y: height))
                        }.fill(Color.ink.opacity(0.32 + Double(i)*0.18))
                    }
                    Text(name.uppercased()).font(.caption2.monospaced()).tracking(2)
                        .foregroundStyle(.white).frame(maxHeight: .infinity, alignment: .bottom).padding(8)
                }
            }
        }.frame(height: height).padding(6).background(.white)
            .shadow(color: .ink.opacity(0.13), radius: 4, y: 3)
    }
}

struct ActionLabel: View {
    let title: String
    var body: some View {
        Text(title).font(.headline).padding().frame(maxWidth: .infinity)
            .foregroundStyle(Color.paper).background(Color.ink, in: Capsule())
    }
}

extension Memory {
    // A base asset is optional. Numbered photos start at 01 without gaps.
    @MainActor var gallery: [String] {
        if !photos.isEmpty { return photos }
        var names = UIImage(named: id) == nil ? [] : [id]
        for number in 1...99 {
            let name = id + String(format: "_%02d", number)
            guard UIImage(named: name) != nil else { break }
            names.append(name)
        }
        return names.isEmpty ? [id] : names
    }
}

struct DiaryPage: View {
    let memory: Memory
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            let names = memory.gallery
            if names.count > 1 {
                TabView {
                    ForEach(names, id: \.self) { name in PrintPhoto(name: name) }
                }.tabViewStyle(.page).frame(height: 228).id(memory.id)
            } else {
                PrintPhoto(name: names.first ?? memory.id)
            }
            if !memory.detail.isEmpty { Text(memory.detail).font(.caption.monospaced()) }
            Text(memory.title).font(.title2.bold())
            if !memory.story.isEmpty { Text(memory.story).lineSpacing(7) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}
