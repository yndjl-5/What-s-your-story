# Hidden Track — What's Your Story?

七首歌，四個月，一座島。

用 Xcode 開啟 `Untitled Project.xcodeproj`，選擇 MyApp 與 iPhone 模擬器，按 ⌘R。沿用原專案的 iOS 27.3 部署版本。使用 SwiftUI、PhotosUI 和 Foundation，無須登入、API 金鑰或額外套件。

## 展示流程

1. 開始播放故事，選擇第一首。章節引言會自動淡出，也可以直接點進故事。
2. 點門後閱讀故事。拖曳或點按七件行李，合上行李箱。
3. 點開至少一張票根、探索一座城市、打開一張日常照片並返回。各章底部會出現下一首，也能回曲目重讀並補收集。
4. 收拾離台物品，等待無法帶走的回憶消散。最後一章再按行李箱登機，查看實際探索、翻閱及收藏數量。
5. 進入 Hidden Track，新增專輯、選照片、加入歌曲並儲存。再次開啟「查看與編輯專輯」即可修改或刪除歌曲，按儲存後生效。生成分享圖片後按分享回憶卡。

## 內容與儲存

- `MyApp/StoryData.swift` 管理 2026 年 8 月至 12 月的交換故事、曲目、引言、音樂活動、旅行、日常與告別。FF 的文字待補。紀念卡依實際點過的地點、音樂紀錄和日常去重統計。
- `MyApp/SuitcaseItem.swift` 管理行李名稱、圖示、示意克數和文字。離台時先裝入六件物品，再整理七件設定為 `dissolves: true` 的回憶。可隨時重新整理行李。
- `MyApp/Theme.swift` 管理顏色、唱片、相簿和替代圖。圖片及新增紀錄方式見 [素材指南](ASSETS_GUIDE.md)。
- `MyApp/UserAlbum.swift` 將所有專輯與縮圖原子寫入 App 沙盒的 Application Support/HiddenTrack/albums.json。閱讀進度和已收集項目使用 AppStorage。資料僅保存在本機，刪除 App 會移除資料。適合少量相片的課堂展示，沒有跨裝置同步。

## 章節背景音樂

打開 `MyApp/StoryData.swift`，在 `StoryData.tracks` 找到歌曲，修改該首的 `AudioSettings`。例如要從 01:43 播到 02:10，填入 `startTime: 103, endTime: 130, volume: 0.6`。起訖皆為原曲的秒數，結束時間須大於開始時間。保留 `endTime: nil` 即播放至曲末。音量範圍為 0 到 1。修改後按 ⌘R。

| Track | 本機檔案 | 開始秒數 |
| --- | --- | --- |
| 01 | 任意門.mp3 | 103 |
| 02 | 出頭天.mp3 | 140 |
| 03 | 離開地球表面.m4a | 53 |
| 04 | 有些事.mp3 | 0 |
| 05 | 乾杯.m4a | 0 |
| 06 | 如煙.mp3 | 115 |
| 07 | 終於結束的起點.mp3 | 141 |

第 01 章點門時播放，02 至 05 章在引言結束時播放，06 章整理第一件物品時播放，07 章第一段告別文字出現時播放。底部播放器顯示原曲時間，重播會回到設定的開始位置。靜音會延續至下一章。

音檔放在 `MyApp/Audio/`，`audioFileName` 不含副檔名，`fileExtension` 填 mp3 或 m4a。Xcode 目前將檔案複製到 App Bundle 根目錄。缺檔不影響閱讀。Git 已設定忽略音訊，其他裝置須自行放入有權使用的檔案。發布 App 前也請確認音樂授權，Git 忽略規則不會排除建置中的資源。
