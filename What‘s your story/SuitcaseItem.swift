import Foundation

struct SuitcaseItem: Identifiable {
    let id: String
    let symbol: String
    let grams: Int
    let note: String

    var dissolves = false

    // Illustrative weights only. Weightless memories can still travel.
    static let outbound = [
        SuitcaseItem(id: "護照", symbol: "book.closed", grams: 50, note: "出國交換，這個真的不能忘。"),
        SuitcaseItem(id: "耳機", symbol: "headphones", grams: 200, note: "先把喜歡的台灣音樂帶上。"),
        SuitcaseItem(id: "電腦", symbol: "laptopcomputer", grams: 1400, note: "畢竟交換生也是學生。"),
        SuitcaseItem(id: "衣服", symbol: "tshirt", grams: 3100, note: "要住四個月，到底要帶幾件？"),
        SuitcaseItem(id: "行動電源", symbol: "battery.100", grams: 220, note: "出門玩可以沒計畫，手機不能沒電。"),
        SuitcaseItem(id: "演唱會螢光棒", symbol: "wand.and.stars", grams: 170, note: StoryData.lightStickNote),
        SuitcaseItem(id: "對台灣的期待", symbol: "sparkles", grams: 0, note: "終於可以在台灣生活四個月了！")
    ]

    static let inbound = [
        SuitcaseItem(id: "演唱會票根", symbol: "ticket", grams: 10, note: "至少那些夜晚真的發生過。"),
        SuitcaseItem(id: "潛水紀念照", symbol: "photo", grams: 5, note: "原來我也可以一個人去做很多事。"),
        SuitcaseItem(id: "台大學生證", symbol: "person.text.rectangle", grams: 5, note: "但交換生的身分即將到期。"),
        SuitcaseItem(id: "TPASS", symbol: "creditcard", grams: 5, note: "卡帶得走，月票會過期。"),
        SuitcaseItem(id: "鹹酥雞 PTSD", symbol: "fork.knife", grams: 0, note: "不想帶走，但好像已經帶走了。"),
        SuitcaseItem(id: "紀念品", symbol: "gift", grams: 360, note: "行李箱越來越重了。"),
        SuitcaseItem(id: "永遠趕不上的公車", symbol: "bus.fill", grams: 0, note: "算了，反正也沒趕上過。", dissolves: true),
        SuitcaseItem(id: "椰林大道", symbol: "tree", grams: 0, note: "以後再走這條路，就不是以交換生的身分了。", dissolves: true),
        SuitcaseItem(id: "YouBike", symbol: "bicycle", grams: 0, note: "以後應該不用每天擔心被撞了，但好像也會有點想念。", dissolves: true),
        SuitcaseItem(id: "沒看成的演唱會", symbol: "music.mic", grams: 0, note: "留給下一次來台灣的理由。", dissolves: true),
        SuitcaseItem(id: "沒去成的地方", symbol: "map", grams: 0, note: "下次再去。", dissolves: true),
        SuitcaseItem(id: "街頭的音樂", symbol: "music.note", grams: 0, note: "不是每一場演出都有票根可以收藏。", dissolves: true),
        SuitcaseItem(id: "四個月的時間", symbol: "clock", grams: 0, note: "如果可以續費就好了。", dissolves: true)
    ]

    static let room = "departure_room"
}
