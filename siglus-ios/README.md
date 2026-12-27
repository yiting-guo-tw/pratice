# SiglusLauncher iOS 未簽名 IPA 自動建置與《サヤガタリ》安裝指南

本倉庫提供完整的 GitHub Actions 雲端 CI 工作流，**不需要擁有 Mac 電腦**，即可自動編譯 [`xmoezzz/siglus_rs`](https://github.com/xmoezzz/siglus_rs) 的 iOS 啟動器（`SiglusLauncher`）並打包成可直接側載（Sideload）的未簽名 `Siglus-ios-arm64-unsigned.ipa`。

- **相容系統**：iOS / iPadOS 14.0 以上（arm64 裝置）
- **執行需求**：**完全不需要 JIT**（免 SideJITServer / 免 AltJIT / 免越獄）
- **適用遊戲封裝**：已整理完成的 `Sayagatari_iOS`（含 `key.toml` 與 `font/ZenOldMincho-Black.ttf`）

---

## 一、取得 `.ipa` 的兩種路徑

### 路徑 1（最快，約 1 分鐘）：直接下載上游編譯好的 Artifact

如果不需要自訂 App 名稱、Bundle ID 或套用個人補丁，直接從原作者的 GitHub Actions 下載是最快的做法：

1. **登入你的 GitHub 帳號**（GitHub 規定必須登入才能下載 Actions Artifact）。
2. 前往 [`https://github.com/xmoezzz/siglus_rs/actions`](https://github.com/xmoezzz/siglus_rs/actions)。
3. 在工作流清單中，點選最新一筆**綠色打勾（通過）**的 Release / Build 工作流。
4. 捲動到頁面最下方的 **Artifacts** 區塊，下載 **`siglus-ios`**。
5. 將下載下來的 `.zip` 壓縮檔解壓，即可取得未簽名的 `.ipa` 檔案，直接跳至下方「二、Windows 側載安裝教學」。

---

### 路徑 2（客製化自編，約 10～15 分鐘）：推送本倉庫使用免費 `macos-latest` 自建

如果你想**自訂 App 顯示名稱 / Bundle ID**、**鎖定特定 commit / tag**，或未來想在 `patches/` 中放入客製化 `*.patch`，請使用本倉庫自動建置：

1. 在 GitHub 建立一個新的個人免費倉庫（建議設為 **Public 公開倉庫**，GitHub 對公開倉庫提供無限制免費 `macos-latest` Actions 額度；私有倉庫則會消耗每月免費額度）。
2. 在 Windows 開啟 PowerShell，進入本資料夾並推送到你的 GitHub 倉庫：
   ```powershell
   cd "C:\Users\Alvin\Desktop\Sayagatari_iOS_Port\ios_ci_repo"
   git init -b main
   git add .
   git commit -m "Add Siglus iOS unsigned IPA build workflow"
   git remote add origin https://github.com/<你的GitHub帳號>/<你的倉庫名稱>.git
   git push -u origin main
   ```
3. 打開 GitHub 倉庫頁面 → 點擊上方 **Actions** 分頁 → 左側選擇 **`Build Siglus iOS Unsigned IPA`**。
4. 點擊右側 **`Run workflow`**，依需求調整參數後按下綠色按鈕開始編譯：
   - `siglus_ref`：`xmoezzz/siglus_rs` 的分支、Tag 或 Commit SHA（預設 `main`）
   - `app_display_name`：iOS 主畫面顯示的 App 名稱（預設 `Siglus`）
   - `bundle_id`：側載用 Bundle Identifier（預設 `com.custom.sigluslauncher`）
5. 等待約 10～15 分鐘（第一次無 Rust 快取會稍久，之後有快取會快很多）。
6. 建置完成後，捲到該次執行的最下方 **Artifacts** 區塊，下載 **`Siglus-ios-arm64-unsigned`**，解壓取得 `Siglus-ios-arm64-unsigned.ipa`。

> **套用客製化 Patch**：只要將標準 `git diff` 產生的 `.patch` 檔放入 `patches/` 目錄並推上 GitHub，CI 就會在編譯前按檔名字典序自動執行 `git apply`。

---

## 二、Windows 側載安裝教學（Sideload，無需 JIT）

SiglusLauncher 以原生 Rust + Metal/Swift 編譯，**不需要開啟 JIT**，支援 **iOS 14.0 以上**，任選下列一種工具即可安裝：

### 方式 A：Sideloadly（Windows 最簡單推薦）

1. 在 Windows 安裝 **iTunes（非 Microsoft Store 版）** 與 **iCloud（非 Microsoft Store 版）**，並從官網下載安裝 [Sideloadly](https://sideloadly.io/)。
2. 用 USB 傳輸線連接 iPhone / iPad 與電腦，並在手機上點「信任這部電腦」。
3. 開啟 Sideloadly，確認 `iDevice` 欄位已抓到你的裝置。
4. 將下載好的 `.ipa` 拖進左側 `IPA` 圖示。
5. 輸入你的 Apple ID（可開啟進階選項確認 `Normal install`），按 **Start** 並依提示輸入密碼與雙重認證碼。
6. 安裝完成後，在 iPhone 上執行初次信任設定：
   - **信任憑證**：前往 `設定 → 一般 → VPN 與裝置管理` → 點選你的 Apple ID → 點「信任」。
   - **開啟開發者模式（iOS 16 以上必需）**：前往 `設定 → 隱私權與安全性 → 開發者模式` → 開啟並依提示重新開機。

### 方式 B：AltStore

1. 在 Windows 安裝 AltServer 並將 AltStore 安裝到 iPhone。
2. 把 `.ipa` 透過 USB 或雲端傳到 iPhone 的「檔案」App。
3. 打開 iPhone 上的 AltStore → `My Apps` → 左上角 `+` → 選取 `.ipa` 即可完成簽名與安裝（同 Wi-Fi 下開著電腦上的 AltServer 即可自動續簽）。

### 方式 C：SideStore（推薦長期遊玩，免電腦續簽）

1. 初次使用 Windows 搭配 AltServer / SideServer 安裝 SideStore 並匯入配對檔（Pairing File）。
2. 之後只需連上 Wi-Fi 與內建 WireGuard VPN，就能直接在 iPhone 上安裝 `.ipa` 並完成 7 天續簽，完全不需要再接電腦。

### 方式 D：ESign / 個人付費開發者憑證

- 如果你擁有 Apple 付費開發者帳號（\$99/年）或可用的 `.p12` + `.mobileprovision` 簽名憑證，直接將未簽名 `.ipa` 匯入 ESign（或類似自簽工具）簽名安裝即可，**無 7 天到期限制**。

---

## 三、USB 傳輸遊戲資料教學（放入 `Sayagatari_iOS`）

在傳輸之前，請先確認你電腦上已準備好的 `Sayagatari_iOS` 資料夾內包含：
- 所有轉換／封裝完成的遊戲資源與腳本檔
- 遊戲根目錄下的 **`key.toml`**
- 字型檔案 **`font/ZenOldMincho-Black.ttf`**

目標路徑為 iPhone 內的：
**`我的 iPhone（On My iPhone） → Siglus → siglus/Sayagatari/`**

### 步驟（使用 Windows Apple Devices 或 iTunes）

1. **先在手機上開啟一次 `Siglus` App**（讓 iOS 建立 App 的文件資料夾），然後關閉回到桌面。
2. **整理資料夾層級（最省事的一步到位做法）**：
   - 在電腦上建立一個名為 `siglus`（全小寫）的暫存資料夾。
   - 將 `Sayagatari_iOS` 複製進去並改名為 `Sayagatari`，形成 `siglus\Sayagatari\`。
3. 用 USB 連接 iPhone 與 Windows，開啟 **Apple 裝置（Apple Devices）**（或舊版 **iTunes**）。
4. 在左側選單點選你的 iPhone → 點選 **檔案（Files）**（iTunes 為「檔案共享 / File Sharing」）。
5. 在 App 清單中點選 **`Siglus`**，將剛剛準備好的 `siglus` 資料夾直接拖曳進去（或先將 `Sayagatari_iOS` 拖進 `Siglus`，再到 iPhone 的「檔案」App 內手動建立 `siglus` 資料夾並把 `Sayagatari_iOS` 移進去改名為 `Sayagatari`）。
6. 傳輸完成後，打開 iPhone 內建的 **檔案（Files）** App，核對最終目錄結構如下：

```text
我的 iPhone (On My iPhone)
└── Siglus
    └── siglus
        └── Sayagatari
            ├── key.toml
            ├── Gameexe.dat（以及其他遊戲資料檔）
            ├── Scene.pck
            └── font
                └── ZenOldMincho-Black.ttf
```

> **備選方式（免 iTunes）**：也可以把整理好的 `Sayagatari` 資料夾放進 USB-C / Lightning 隨身碟、區域網路 SMB 共享或雲端硬碟，再直接用 iPhone 的「檔案」App 複製到 `我的 iPhone → Siglus → siglus/Sayagatari/`。

---

## 四、操作方式與常見疑難排解

### 觸控、虛擬按鍵與鍵盤操作說明（含 `patches/0001-ios-siglus-controls.patch` 滿血版）

透過本倉庫 GitHub Actions 編譯的 `.ipa` 會自動套用 `patches/0001-ios-siglus-controls.patch`，提供完整操作支援：

| 操作方式 | 對應 PC 功能 |
|---|---|
| **單指點擊 / 拖曳** | 滑鼠左鍵點擊（推進對話、選選項、移動游標） |
| **雙指輕點** | **滑鼠右鍵**（隱藏對話框／開啟右鍵選單／取消） |
| **雙指上下滑動** | **滑鼠滾輪**（向下滑開啟 Backlog 對話回顧並捲動） |
| **右上角鍵盤圖示（可展開／收合）** | 展開半透明側邊懸浮按鈕列：`Shift`（切換按住／放開）、`Ctrl`（一鍵快進切換）、`Menu`（右鍵）、`Hide`（Space 藏框）、`Esc`、`×`（安全返回遊戲清單） |
| **藍牙／外接鍵盤（iOS 14+）** | 直接支援實體 `Shift`、`Ctrl`、`Alt`、`Enter`、`Esc`、`Space`、`Tab`、方向鍵與英數鍵 |

> 注意：若直接下載上游官方未加 Patch 的 `SiglusLauncher.ipa`，目前僅有單指左鍵觸控，沒有雙指右鍵、滾輪、懸浮鍵與外接鍵盤支援。

- **進入遊戲**：開啟 `Siglus` App 後，在遊戲清單中點選 `Sayagatari` 即可啟動。

### 存檔位置與 7 天續簽保留存檔注意事項

- **存檔位置**：遊戲存檔與系統設定保存在 `Siglus` App 的文件沙盒內（通常位於 `我的 iPhone → Siglus → siglus/Sayagatari/savedata` 或 Siglus 的資料夾內）。可用 iPhone「檔案」App 或 Windows Apple Devices 隨時把 `savedata` 複製出來備份。
- **7 天免費憑證續簽千萬不要刪除 App！**
  - 使用免費 Apple ID 側載時，憑證每 **7 天** 會到期一次。
  - **正確做法**：到期前（或無法開啟時），**不要卸載原 App**，直接用**同一個 Apple ID** 與**相同的 Bundle ID**，透過 Sideloadly 重新拖入同一份 `.ipa` 覆蓋安裝（或用 AltStore / SideStore 點 `Refresh`）。
  - 覆蓋續簽後，iOS 會**完整保留**原本沙盒內的遊戲檔案與所有存檔！
  - **錯誤做法**：若手動刪除 `Siglus` App 再重裝，iOS 會連同整個 `我的 iPhone → Siglus` 內的遊戲資料與存檔一併清空。

### 常見問題排查

1. **啟動後看不到遊戲項目**
   - 檢查資料夾名稱是否確為 `我的 iPhone → Siglus → siglus/Sayagatari/`（注意 `siglus` 為小寫，不要多套一層同名資料夾）。
2. **進入遊戲報錯、腳本無法讀取或解密失敗**
   - 確認 `key.toml` 是否確實放在 `siglus/Sayagatari/` 的根目錄下，而非子資料夾中。
3. **文字變成方塊、缺字或排版異常**
   - 確認字型路徑為 `siglus/Sayagatari/font/ZenOldMincho-Black.ttf`，且檔名大小寫完全一致。
4. **Sideloadly 提示超過 3 個 App 上限**
   - 免費 Apple ID 同一台裝置最多同時啟用 3 個側載 App（若使用 AltStore / SideStore 本身也會占 1 個名額），請先移除其他不用的側載 App。
5. **打開 App 閃退或提示「無法驗證」**
   - 確認已在「設定 → 一般 → VPN 與裝置管理」信任憑證，iOS 16+ 已開啟「開發者模式」，或距離上次簽名已超過 7 天需重新覆蓋續簽。
