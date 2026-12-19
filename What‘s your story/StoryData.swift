import Foundation

struct AudioSettings {
    let audioFileName: String
    let fileExtension: String
    let startTime: TimeInterval
    let endTime: TimeInterval?
    let volume: Float
}

struct StoryTrack {
    let title: String
    let theme: String
    var heading: String? = nil
    var quote: String
    let audio: AudioSettings
}

struct Memory: Identifiable {
    let id: String // Stable collection key and asset prefix
    let title: String
    let detail: String
    let story: String
    var photos: [String] = []
}

struct ConcertMemory {
    let ticket: Memory
    var artist = ""
    var venue = ""
    var song = ""
}

struct TravelMemory {
    let stop: Memory
    let x: Double
    let y: Double
}

enum StoryData {
    static let photoOffsets: [String: CGFloat] = ["阿信個唱 (1)": 12]
    static let albumCover = "自傳"
    static let lightStickNote = "我已經迫不及待要去台灣了"
    static let period = "2026.08 – 12 Taiwan Exchange"
    static let tracks = [
        StoryTrack(title: "任意門", theme: "Prologue", quote: "椰林大道誰放棄了律師的家業",
                   audio: AudioSettings(audioFileName: "任意門", fileExtension: "mp3", startTime: 103, endTime: nil, volume: 0.6)),
        StoryTrack(title: "出頭天", theme: "Departure", quote: "我盼望的日子會真快來到我身邊",
                   audio: AudioSettings(audioFileName: "出頭天", fileExtension: "mp3", startTime: 140, endTime: nil, volume: 0.6)),
        StoryTrack(title: "離開地球表面", theme: "Live", quote: "一顆心撲通撲通的狂跳",
                   audio: AudioSettings(audioFileName: "離開地球表面", fileExtension: "m4a", startTime: 53, endTime: nil, volume: 0.6)),
        StoryTrack(title: "有些事現在不做一輩子都不會做了", theme: "Wander", quote: "有些事現在不做一輩子都不會做了",
                   audio: AudioSettings(audioFileName: "有些事", fileExtension: "mp3", startTime: 0, endTime: nil, volume: 0.6)),
        StoryTrack(title: "乾杯", theme: "Campus Life", heading: "台大生活", quote: "那片藍天那年畢業",
                   audio: AudioSettings(audioFileName: "乾杯", fileExtension: "m4a", startTime: 0, endTime: nil, volume: 0.6)),
        StoryTrack(title: "如煙", theme: "Unpacked", quote: "變成如煙帶不走的那些",
                   audio: AudioSettings(audioFileName: "如煙", fileExtension: "mp3", startTime: 115, endTime: nil, volume: 0.6)),
        StoryTrack(title: "終於結束的起點", theme: "To Be Continued", quote: "終於寫下句點",
                   audio: AudioSettings(audioFileName: "終於結束的起點", fileExtension: "mp3", startTime: 141, endTime: nil, volume: 0.6))
    ]

    static let arrival = [
        Memory(id: "arrival_music", title: "因為音樂，所以來到台灣", detail: "", story: "我來台灣交換的理由其實很簡單，就是因為喜歡五月天，也喜歡台灣音樂。聽了這麼多年的台灣樂團，總想有一天能真正生活在這片土地上，而不只是為了演唱會匆匆來去。", photos: ["音樂"]),
        Memory(id: "arrival_ntu", title: "從歌詞走進現實", detail: "", story: "以前聽《任意門》的時候，椰林大道只是一句歌詞。後來，我居然真的成為了台大的交換生，椰林大道也從歌詞裡的地名，變成了我的日常。", photos: ["椰林大道2", "椰林大道1 (1)"])
    ]

    static let concerts = [
        ConcertMemory(ticket: Memory(id: "live_hebe", title: "田馥甄", detail: "", story: "很幸運能被抽到，讓我也有機會聽到田馥甄的現場。", photos: ["田馥甄 (1)"])),
        ConcertMemory(ticket: Memory(id: "live_ff", title: "FF", detail: "F Forever恆星之城", story: "我的青春也成為了別人的青春", photos: ["FF (1)"])),
        ConcertMemory(ticket: Memory(id: "live_mayday_movie", title: "五月天大電影", detail: "", story: "雖然不是一場真正的演唱會，但對五迷來說，看五月天大電影也是交換期間不能錯過的行程。", photos: ["五月天大電影 (1)"])),
        ConcertMemory(ticket: Memory(id: "live_ashin", title: "阿信個人演唱會", detail: "", story: "作為一個因為五月天而來台灣交換的人，能在交換期間看到阿信的個人演唱會，成為了這段日子中最難忘的事", photos: ["阿信個唱 (1)"])),
        ConcertMemory(ticket: Memory(id: "live_cosmospeople", title: "宇宙人", detail: "", story: "我在台灣看了宇宙人的現場。不過比起演唱會，我可能更常在追公車的時候想起《像狗一樣》。", photos: ["宇宙人 (1)"])),
        ConcertMemory(ticket: Memory(id: "live_street", title: "不在行程表上的演出", detail: "", story: "除了特地買票去看的演唱會，這幾個月我也看了很多路演。有時候沒有特別的計畫，只是剛好經過，就停下來聽一會兒。這也是我很喜歡台灣的地方。", photos: ["路演 (1)"]))
    ]

    static let cities = [
        TravelMemory(stop: Memory(id: "travel_taipei", title: "台北", detail: "Taipei", story: "感謝 TPASS，讓我幾乎走遍了台北的每個角落。交換期間最值得買的東西之一，沒有之一。", photos: ["台北 (1)"]), x: 0.72, y: 0.12),
        TravelMemory(stop: Memory(id: "travel_taichung", title: "台中", detail: "Taichung", story: "為了音樂出發，也順便探索一座新的城市。交換期間的旅行，很多時候都是從一場演出開始的。", photos: ["台中 (1)"]), x: 0.37, y: 0.39),
        TravelMemory(stop: Memory(id: "travel_tainan", title: "台南", detail: "Tainan", story: "我一個人跑去台南吃丹丹漢堡，比起一定要打卡多少景點，我更喜歡按照自己的節奏到處走走吃吃。", photos: ["台南 (1)"]), x: 0.24, y: 0.65),
        TravelMemory(stop: Memory(id: "travel_xiaoliuqiu", title: "小琉球", detail: "Xiaoliuqiu", story: "臨時決定一個人去小琉球，還體驗了水肺潛水。既然都來台灣交換了，有些事情現在不做，下一次就不知道是什麼時候了。", photos: ["小琉球 (1)"]), x: 0.19, y: 0.88)
    ]

    static let busID = "daily_bus"
    static let missedBus = "又沒趕上"
    static let days = [
        Memory(id: "daily_youbike", title: "台大交通生存指南", detail: "YouBike", story: "剛來台大的時候，每天走在椰林大道上都很怕被橫衝直撞的 YouBike 撞到。直到後來，我也成功加入了 YouBike 撞人大軍（bushi）。", photos: ["單車"]),
        Memory(id: "daily_assignment", title: "交換生也是學生", detail: "Assignments", story: "來交換之前以為自己會每天到處玩、看演唱會。來了以後才發現，作業、考試、期末專題一個都不會少。出去玩的代價，通常就是回來熬夜寫作業。", photos: ["學習"]),
        Memory(id: busID, title: "永遠趕不上的公車", detail: "宇宙人・像狗一樣", story: "不知道為什麼，台北的公車總是能精準地在我走到站牌前的那一刻開走。每次追公車的時候，都覺得宇宙人的《像狗一樣》簡直是為我寫的。", photos: ["公車"]),
        Memory(id: "daily_bento", title: "便當", detail: "Lunch Box", story: "便當也是台大生活的一部分。每天除了煩惱作業，還要煩惱今天到底要吃什麼。一般我的選擇都是普通前面的餐車", photos: ["便當 (1)"]),
        Memory(id: "daily_club", title: "社團", detail: "Club Life", story: "除了上課之外，社團也是交換生活中值得記錄的一部分。", photos: ["社團"])
    ]

    static let farewell = [
        "四個月以前，我因為喜歡五月天，因為喜歡台灣音樂，來到了這座島。",
        "四個月裡，我看了很多場演出，一個人去了不同的城市，體驗了水肺潛水，也慢慢習慣了在台灣生活。",
        "雖然還是趕不上公車，還是對鹹酥雞有點陰影，也還有很多想去卻沒去成的地方、想看卻沒看成的演唱會。",
        "以前來台灣，是為了見到喜歡的人，聽到喜歡的歌。",
        "但現在，即使沒有演唱會，我也會想念台灣。",
        "交換生活有期限，但喜歡沒有。",
        "下次見，台灣。"
    ]
    static let window = "句點 (1)"
}
