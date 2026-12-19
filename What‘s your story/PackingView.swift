import SwiftUI

struct Suitcase: View {
    let closed: Bool
    var packed: [SuitcaseItem] = []
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).stroke(Color.ink, lineWidth: 7)
                .frame(width: 55, height: 24).offset(y: -62)
            RoundedRectangle(cornerRadius: 20).fill(Color.sky)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.ink, lineWidth: 6))
            HStack {
                ForEach(packed) { item in Image(systemName: item.symbol) }
            }
            ZStack {
                RoundedRectangle(cornerRadius: 20).fill(Color.ink)
                HStack(spacing: 100) {
                    Rectangle().fill(Color.gold).frame(width: 10)
                    Rectangle().fill(Color.gold).frame(width: 10)
                }
                Text("TW").font(.headline).padding(10).background(Color.paper, in: Circle()).rotationEffect(.degrees(-15))
            }.rotation3DEffect(.degrees(closed ? 0 : 88), axis: (1,0,0), anchor: .top)
        }.frame(width: 220, height: 120).padding(.top, 18)
    }
}

struct PackingView: View {
    let leaving: Bool
    @Binding var ready: Bool
    let beginPacking: () -> Void
    @State private var handled = Set<String>()
    @State private var last: SuitcaseItem?
    @State private var fading: SuitcaseItem?
    @State private var closed = false
    @State private var target = CGRect.zero
    var items: [SuitcaseItem] { leaving ? SuitcaseItem.inbound : SuitcaseItem.outbound }
    var packed: [SuitcaseItem] { items.filter { handled.contains($0.id) && !$0.dissolves } }
    private var remaining: [SuitcaseItem] {
        let available = items.filter { !handled.contains($0.id) }
        let tangible = available.filter { !$0.dissolves }
        return tangible.isEmpty ? available : tangible
    }
    private var duration: Double { 1.6 + 0.2 * Double(handled.count - packed.count) }
    var weight: Double { 3 + Double(packed.reduce(0) { $0 + $1.grams }) / 1000 }

    var body: some View {
        VStack(spacing: 14) {
            if leaving {
                Text("離開台灣前  ·  Unpacked").font(.caption.monospaced())
            }
            Suitcase(closed: closed, packed: packed)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("packing")) } action: { target = $0 }
                .overlay {
                    if let fading { DustView(item: fading, duration: duration).id(fading.id) }
                }
                .background {
                    if leaving {
                        PrintPhoto(name: SuitcaseItem.room, height: 150).frame(width: 290).opacity(0.32)
                    }
                }
            HStack {
                Text("已裝入 \(packed.count) 件")
                Spacer()
                if ready && leaving {
                    Text("∞").font(.largeTitle).transition(.scale.combined(with: .opacity))
                } else {
                    Text("\(weight, format: .number.precision(.fractionLength(2))) kg")
                }
            }.monospacedDigit()
            Text(last?.note ?? (fading == nil ? "拖進行李箱，或點一下物品。" : ""))
                .frame(minHeight: 54).lineSpacing(5).id(last?.id).transition(.opacity)
            if handled.count < items.count {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 14) {
                    ForEach(remaining) { item in
                        if !handled.contains(item.id) {
                            PackingToken(item: item, target: target) { collect(item) }
                        }
                    }
                }.disabled(fading != nil)
            } else if !leaving && !closed {
                Button("合上行李箱") {
                    withAnimation(.easeInOut(duration: 0.8)) { closed = true; ready = true }
                }.buttonStyle(.bordered)
            }
            if leaving {
                Button("重新整理行李", systemImage: "arrow.counterclockwise") {
                    handled.removeAll()
                    last = nil
                    fading = nil
                    ready = false
                }.font(.callout)
            }
        }.coordinateSpace(name: "packing")
        .task(id: fading?.id) {
            guard let item = fading else { return }
            do {
                try await Task.sleep(for: .seconds(duration + 0.45))
                withAnimation(.easeInOut(duration: 0.85)) { last = item }
                try await Task.sleep(for: .seconds(duration * 0.55))
                withAnimation(.easeInOut(duration: 1.7)) {
                    fading = nil
                    ready = handled.count == items.count
                }
            } catch { return } // Reset or chapter change cancels the sequence.
        }
    }

    private func collect(_ item: SuitcaseItem) {
        guard fading == nil, !handled.contains(item.id) else { return }
        if leaving && handled.isEmpty { beginPacking() }
        withAnimation(.easeInOut(duration: 0.55)) {
            handled.insert(item.id)
            last = item.dissolves ? nil : item
            if item.dissolves { fading = item }
        }
    }
}

struct PackingToken: View {
    let item: SuitcaseItem
    let target: CGRect
    let collect: () -> Void
    @GestureState private var offset = CGSize.zero

    var body: some View {
        VStack {
            Image(systemName: item.symbol).font(.title2)
            Text(item.id).font(.callout)
        }.frame(maxWidth: .infinity).padding(.vertical, 7)
            .background(item.dissolves ? Color.sky.opacity(0.35) : Color.gold.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
            .offset(offset).zIndex(offset == .zero ? 0 : 1)
            .onTapGesture(perform: collect)
            .highPriorityGesture(DragGesture(minimumDistance: 8, coordinateSpace: .named("packing"))
                .updating($offset) { value, state, _ in state = value.translation }
                .onEnded { value in if target.contains(value.location) { collect() } })
            .accessibilityAddTraits(.isButton).accessibilityAction { collect() }
    }
}

struct DustView: View {
    let item: SuitcaseItem
    let duration: Double
    @State private var drift = false
    var body: some View {
        ZStack {
            Image(systemName: item.symbol).font(.largeTitle)
                .blur(radius: drift ? 14 : 0).opacity(drift ? 0 : 1)
            ForEach(0..<36) { i in
                Circle().fill(i.isMultiple(of: 2) ? Color.paper : Color.gold).frame(width: 4)
                    .offset(x: drift ? CGFloat(i * 37 % 201 - 100) : 0,
                            y: drift ? -CGFloat(40 + i * 17 % 114) : 0)
                    .opacity(drift ? 0 : 1)
                    .animation(.easeOut(duration: duration).delay(Double(i % 6)*0.09), value: drift)
            }
        }.onAppear { withAnimation(.easeIn(duration: duration)) { drift = true } }
    }
}
