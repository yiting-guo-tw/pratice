# PitchLab — iOS 17+ 桌面互動式音準與樂理練習小工具

**PitchLab** 是一個原生 SwiftUI + WidgetKit iOS App，透過 iOS 17+ 的 `AudioPlaybackIntent` 與互動式按鈕，讓你**完全不離開 iPhone 桌面**就能直接播放題目音頻並原地作答！

且專案刻意**不使用付費專屬的 `App Groups` 權限**，支援 **免費一般 Apple ID** 自簽安裝。

---

## 功能一覽

### 桌面互動 Widget（支援大尺寸 4×4 與中尺寸 4×2）
內建 8 大練習模組，可直接在桌面切換模式、難度、播音方式與音色（柔和鋼琴／純正弦波）：
1. **音準微調（±30¢ / ±15¢ / ±8¢ / ±5¢）**：播基準音與測試音，判斷「偏低 / 準 / 偏高」，答完顯示精確 cents 誤差。
2. **音程聽辨**：小二度～純八度（12 種），支援上行 / 和聲切換。
3. **和弦性質**：大三、小三、增三、減三、大七、屬七、小七、半減七、減七，支援柱式 / 分解琶音。
4. **五線譜識譜 & 調號**：向量五線譜顯示單音或升降調號，可按播放聽音高對照。
5. **功能級數（相對音高）**：先播 `I–IV–V–I` 定調終止式，再猜目標單音級數（Do～Ti）。
6. **音階調式**：大小調、和聲/旋律小調、Dorian / Phrygian / Lydian / Mixolydian。
7. **和弦進行**：常見 4 和弦進行（`I–V–vi–IV`、`ii–V–I` 等）。
8. **鋼琴鍵盤辨識**：高亮鍵盤單音或和弦，可按播放試聽。

### 主 App 功能
* **即時練耳**：完整大畫面版的 8 大練習與統計紀錄。
* **🎤 唱音準調音器**：麥克風即時 YIN 音高偵測（顯示音名、Hz、±cents 指針）＋ 目標基準音播放。
* **樂理速查**：音程、和弦公式與五度圈速查表。

---

## 只有 Windows 怎麼編譯並安裝到 iPhone？

### 步驟 1：推上 GitHub 雲端免費編譯 `.ipa`（免 Mac）
1. 在 [GitHub](https://github.com/new) 建立一個新的倉庫（Public 或 Private 皆可，免費帳號皆有 GitHub Actions 額度）。
2. 在本資料夾開啟 PowerShell，將專案推送到你的 GitHub 倉庫：
   ```powershell
   git remote add origin https://github.com/<你的帳號>/<你的倉庫名稱>.git
   git branch -M main
   git push -u origin main
   ```
3. 打開 GitHub 倉庫頁面的 **Actions** 分頁，等待 **Build Unsigned iOS IPA** 跑完（約 2～3 分鐘）。
4. 點進該次執行結果，在最下方 **Artifacts** 下載 **`PitchLab-unsigned-ipa`** 並解壓縮，即可得到 `PitchLab-unsigned.ipa`。

### 步驟 2：用 Windows 免費自簽安裝到 iPhone
任選以下一種免費工具（只需一般 Apple ID，不需 US\$99 開發者帳號）：

* **方式 A：Sideloadly（最快上手）**
  1. 在 Windows 下載並安裝 [Sideloadly](https://sideloadly.io/)。
  2. 用 USB 線連接 iPhone，把 `PitchLab-unsigned.ipa` 拖進 Sideloadly。
  3. 輸入你的免費 Apple ID，按 **Start** 等待約 30 秒安裝完成。
* **方式 B：SideStore（首次安裝後可免電腦 Wi-Fi 自動續簽）**
  1. 依 [SideStore 官方文件](https://docs.sidestore.io/) 裝好 SideStore 後，直接將 `PitchLab-unsigned.ipa` 傳到 iPhone 匯入安裝。

### 步驟 3：在 iPhone 信任憑證並加入桌面 Widget
1. 打開 iPhone **設定 → 一般 → VPN 與裝置管理**，點選你的 Apple ID 並按下 **信任**。
2. 確認 **設定 → 隱私權與安全性 → 開發者模式** 已開啟。
3. 先點開一次 **PitchLab** App 確認能正常啟動。
4. 回到 iPhone 主畫面長按空白處 → 點左上角 **`+`** → 搜尋 **PitchLab** → 選擇 **大尺寸（推薦）** 或 **中尺寸** 加入桌面即可開始練習！
