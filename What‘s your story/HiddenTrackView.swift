import SwiftUI
import PhotosUI

struct HiddenTrackView: View {
    @State private var albums: [UserAlbum] = []
    @State private var draft: UserAlbum?
    @State private var failed = false
    private let store = AlbumStore()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Hidden Track").font(.system(.largeTitle, design: .serif).bold()).italic()
                Text("YOUR STORY   /   我的音樂回憶").tracking(2).font(.caption)
                if failed {
                    Text("無法讀取專輯，已暫停寫入以保留原始資料。")
                } else {
                    Button { draft = UserAlbum() } label: { ActionLabel(title: "＋   建立專輯") }
                }
                ForEach(albums) { album in
                    MemoryCardView(title: album.title, subtitle: album.start.formatted(date: .numeric, time: .omitted) + " – " + album.end.formatted(date: .numeric, time: .omitted), caption: album.songs.map(\.song).joined(separator: "  /  "), cover: album.cover)
                    Button("查看與編輯專輯") { draft = album }.buttonStyle(.bordered)
                    Divider()
                }
            }.padding(22)
        }.task {
            do { albums = try store.load() } catch { failed = true }
        }.sheet(item: $draft) { album in
            UserAlbumEditorView(album: album) { updated in
                var copy = albums
                if let index = copy.firstIndex(where: { $0.id == updated.id }) {
                    copy[index] = updated
                } else {
                    copy.insert(updated, at: 0)
                }
                try store.save(copy)
                albums = copy
            }
        }
    }
}

struct UserAlbumEditorView: View {
    @State var album: UserAlbum
    let save: (UserAlbum) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var failed = false
    @State private var deletion: UUID?
    @State private var loading = Set<UUID>()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    TextField("專輯名稱", text: $album.title).font(.title2.bold())
                    PhotoField(data: $album.cover, loading: $loading, label: "選擇專輯封面")
                    DatePicker("旅程開始", selection: $album.start, displayedComponents: .date)
                        .onChange(of: album.start) { _, date in album.end = max(date, album.end) }
                    DatePicker("旅程結束", selection: $album.end, in: album.start..., displayedComponents: .date)
                    Divider()
                    ForEach($album.songs) { $entry in
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("歌曲名稱", text: $entry.song)
                            TextField("這首歌讓你想起什麼？", text: $entry.story, axis: .vertical).lineLimit(3...12)
                            PhotoField(data: $entry.photo, loading: $loading, label: "選擇回憶照片")
                            Button("刪除這首歌", role: .destructive) { deletion = entry.id }
                            Divider()
                        }
                    }
                    Button("新增歌曲回憶", systemImage: "plus.circle") { album.songs.append(SongMemory()) }
                    TextField("想帶走的東西", text: $album.take, axis: .vertical)
                    TextField("帶不走的東西", text: $album.leave, axis: .vertical)
                    Text("請填寫專輯名稱和每首歌的歌名。").font(.caption)
                }.padding(22).textFieldStyle(.roundedBorder)
            }.background(Color.paper).navigationTitle("編輯專輯").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        do { try save(album); dismiss() } catch { failed = true }
                    }.disabled(!loading.isEmpty || album.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || album.songs.contains { $0.song.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                }
            }
            .confirmationDialog("確定刪除歌曲回憶？", isPresented: Binding(get: { deletion != nil }, set: { if !$0 { deletion = nil } }), presenting: deletion) { id in
                Button("刪除", role: .destructive) { album.songs.removeAll { $0.id == id } }
            }
            .alert("儲存失敗，請檢查可用空間後重試", isPresented: $failed) { Button("好") {} }
        }.interactiveDismissDisabled()
    }
}

struct PhotoField: View {
    @Binding var data: Data?
    @Binding var loading: Set<UUID>
    let label: String
    @State private var selection: PhotosPickerItem?
    @State private var failed = false
    @State private var token = UUID()

    var body: some View {
        if data != nil { PrintPhoto(name: "personal", data: data, height: 160) }
        HStack {
            PhotosPicker(selection: $selection, matching: .images) { Label(label, systemImage: "photo") }
            if loading.contains(token) { ProgressView() }
            else if data != nil {
                Button("移除", role: .destructive) { selection = nil; data = nil }
            }
        }.disabled(loading.contains(token)).task(id: selection) {
            guard let selection else { return }
            loading.insert(token)
            defer { loading.remove(token) }
            guard let bytes = try? await selection.loadTransferable(type: Data.self),
                  let image = UIImage(data: bytes),
                  let small = await image.byPreparingThumbnail(ofSize: CGSize(width: 1400, height: 1400)),
                  let jpeg = small.jpegData(compressionQuality: 0.82) else {
                if !Task.isCancelled { failed = true }
                return
            }
            if !Task.isCancelled { data = jpeg }
        }.alert("無法讀取照片，請重新選取", isPresented: $failed) { Button("好") { selection = nil } }
    }
}
