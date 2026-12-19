# Hidden Track 相片指南

在 Xcode 開啟 MyApp/Assets.xcassets，為每張照片建立 Image Set。名稱區分大小寫，不含副檔名。可選 Single Scale 放入單張高解析照片。圖片會置中裁切，請將主體留在中央。完全沒有照片時會顯示山景替代圖。

| 頁面 | Image Set 名稱 | 用途 | 建議像素 |
| --- | --- | --- | --- |
| 01 | arrival_music | 門後的五月天或音樂照片 | 1200 × 1800 |
| 01 | 椰林大道2 | 校園橫向相簿第一張 | 1500 × 2000 |
| 01 | 椰林大道1 (1) | 校園橫向相簿第二張，請保留空格與括號 | 1500 × 2000 |
| 03 | live_hebe | 田馥甄 | 1800 × 1200 |
| 03 | live_ff | FF | 1800 × 1200 |
| 03 | live_mayday_movie | 五月天大電影 | 1800 × 1200 |
| 03 | live_ashin | 阿信個人演唱會 | 1800 × 1200 |
| 03 | live_cosmospeople | 宇宙人 | 1800 × 1200 |
| 03 | live_street | 不在行程表上的演出 | 1800 × 1200 |
| 04 | travel_taipei | 台北 | 1800 × 1200 |
| 04 | travel_taichung | 台中 | 1800 × 1200 |
| 04 | travel_tainan | 台南 | 1800 × 1200 |
| 04 | travel_xiaoliuqiu | 小琉球、水肺潛水 | 1800 × 1200 |
| 05 | daily_youbike | 台大交通生存指南 | 1500 × 1100 |
| 05 | daily_assignment | 交換生也是學生 | 1500 × 1100 |
| 05 | daily_bus | 永遠趕不上的公車 | 1500 × 1100 |
| 05 | daily_bento | 台大生活・便當 | 1500 × 1100 |
| 05 | daily_club | 台大生活・社團 | 1500 × 1100 |
| 06 | departure_room | 離台前行李箱背景 | 1800 × 1000 |
| 07 | farewell_window | 機窗及分享卡 | 1800 × 1800 |
| Your Story | personal | 使用者未選封面時的通用圖片，請勿放私人交換照 | 1800 × 1200 |

## 多張照片

演出和旅行可以只放表中的基本名稱，也可以直接放 live_hebe_01、live_hebe_02 或 travel_tainan_01、travel_tainan_02。每張各建一個 Image Set。基本名稱若存在會排第一，之後從 01 連號到 99，遇到缺號就停止。超過一張時左右滑動即可翻閱。若有特殊排序需求，在 Memory 的 photos 陣列明列所有名稱，參考 arrival_ntu。

## 新增紀錄

1. 打開 MyApp/StoryData.swift，在 concerts 複製一筆 ConcertMemory，或在 cities 複製一筆 TravelMemory。陣列項目用逗號隔開。
2. 改寫 Memory 的 id、title、detail 和 story。id 同時是素材名稱和收藏識別碼，請用唯一且不含逗號的英文代號，發布後避免更名。音樂活動 detail 放日期，可另外在 ConcertMemory 填 artist、venue、song。未知欄位保留空字串。
3. 旅行 detail 放英文地名，x、y 是示意圖位置，左上角為 (0, 0)，右下角為 (1, 1)。調整後請在模擬器確認印章沒有互相遮住。
4. 依新 id 加入照片，再按 ⌘R。票根、地圖和讀過的紀錄統計會使用新資料。

開場與專輯主頁共用 StoryData.albumCover 指定的「自傳」。第 01 章使用「任意門」完整門框圖。門板裁切位置依現有圖片比例設定。第 02 章不用準備相片。
