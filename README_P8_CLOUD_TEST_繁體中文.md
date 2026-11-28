# EMS V3.5.0 DEV11.4.8 / P8 雲端測試候選版

## 1. 專案用途

本套件將 P8 前端由 Firebase Emulator 專用版本，調整為連線至獨立 Firebase 雲端測試專案：

- Firebase Project ID：`heartpower-ems-p8-test`
- Realtime Database：`https://heartpower-ems-p8-test-default-rtdb.asia-southeast1.firebasedatabase.app`
- Database 根節點：`marathon_ems_tracker_test`
- Hosting：預設站台 `heartpower-ems-p8-test.web.app`

本套件不連線正式勤務專案 `thpaa-b605e`，也不包含 Admin SDK 服務帳號金鑰或 GitHub Token。

## 2. 套件內容

- `public/index.html`：已改為 P8 Firebase 雲端設定的前端。
- `database.rules.json`：P8 RTDB Rules 候選版，角色 Email 已改為新測試專案網域。
- `firebase.json`：Firebase Hosting 與 Realtime Database Rules 設定。
- `.firebaserc`：預設 Firebase 專案固定為 `heartpower-ems-p8-test`。
- `scripts/deploy-p8-database-rules.ps1`：確認後只部署新測試專案的 Realtime Database Rules。
- `scripts/check-p8-cloud-package.ps1`：檢查專案設定及檔案完整性。

## 3. 部署前必做：Firebase Authentication

在 Firebase Console 選擇 `heartpower-ems-p8-test`：

1. Authentication → Sign-in method，啟用 **Email/Password**。
2. 同一頁啟用 **Anonymous**。一般隊員的標準 UID 流程使用匿名登入；未啟用會無法申請及登入。
3. Authentication → Users，建立以下三個 Email/Password 帳號，密碼由管理者自行設定並妥善保管：
   - `dispatcher-login@heartpower-ems-p8-test.firebaseapp.com`
   - `super-admin-login@heartpower-ems-p8-test.firebaseapp.com`
   - `board-login@heartpower-ems-p8-test.firebaseapp.com`
4. 一般隊員不需要建立 `rider-login` Email 帳號，標準流程使用 Anonymous UID。
5. 緊急授權是選用功能；只有需要測試特定呼號緊急登入時，才另外建立對應的 `emergency-...@heartpower-ems-p8-test.firebaseapp.com` Email/Password 帳號。
6. Authentication → Settings → Authorized domains，確認包含 `heartpower-ems-p8-test.web.app`。若使用其他自訂網域，亦須加入該網域。

**不要把任何帳號密碼寫入 HTML、GitHub 檔案或傳給他人。**

## 4. 準備 GitHub Repository

建議新建獨立 Repository，例如 `heartpower-ems-p8-cloud-test`，避免把舊版 V3.4.9 或 P7 本機測試檔混入 P8 雲端站。

將本套件解壓縮後，把資料夾內的所有內容（包括 `public`、`scripts`、`firebase.json`、`.firebaserc`、`database.rules.json`）直接放在新 Repository 根目錄。不要只上傳 ZIP，也不要多包一層 `EMS_P8_CLOUD_TEST` 資料夾。

在解壓縮後的專案根目錄執行以下命令（先在 GitHub 建立空的 Repository，並將網址代入）：

```powershell
git init
git branch -M main
git add .
git commit -m "Add EMS P8 cloud test candidate"
git remote add origin https://github.com/YOUR_GITHUB_ACCOUNT/heartpower-ems-p8-cloud-test.git
git push -u origin main
```

## 5. 本機 PowerShell：檢查套件與登入 Firebase

先安裝 Node.js LTS、Git for Windows 與 Firebase CLI（若尚未安裝）：

```powershell
node -v
git --version
npm install -g firebase-tools
firebase --version
```

在解壓縮後的 Repository 根目錄開啟 PowerShell：

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\check-p8-cloud-package.ps1
firebase login
firebase projects:list
```

確認清單中有 `heartpower-ems-p8-test`，且套件檢查通過。

**目前先不要部署 Realtime Database Rules。** `scripts/deploy-p8-database-rules.ps1` 會因隱私保護檢查而主動停止：目前 `board-login` 仍能直接讀取包含人員定位欄位的 `unitPublicState`。即使畫面開啟隱私遮罩，資料庫層仍未完全禁止看板帳號讀取定位資料。不要手動繞過這個檢查，也不要把測試規則貼到 Firebase Console。

目前可先部署 Hosting，確認網站能從 Firebase Hosting 開啟；但在新的 Locked mode RTDB 上，資料讀寫功能會受限制，不能把「頁面開得起來」當成案件同步已驗收。

## 6. 設定 GitHub 自動部署 Firebase Hosting

Firebase 官方建議使用 Firebase CLI 建立 GitHub Actions 與部署服務帳號：

```powershell
firebase init hosting:github
```

依 CLI 互動提示：

1. 選擇 Firebase 專案 `heartpower-ems-p8-test`。
2. 指定你剛建立的 GitHub Repository。
3. 讓 CLI 建立 Hosting 部署工作流程及 GitHub Secret。
4. 選擇設定 Pull Request 預覽部署；合併至 `main` 時部署至 Firebase Hosting 的 live channel。
5. 將 CLI 產生的 `.github/workflows/*.yml` 提交至 GitHub。

Firebase 官方流程會建立部署用服務帳號、把金鑰存入 GitHub Repository Secret，並產生 workflow。不要自行把服務帳號 JSON 金鑰提交到 Repository。

**注意：** GitHub PR 預覽網址仍會連到 `heartpower-ems-p8-test` 這個雲端測試後端；預覽網址不是獨立資料庫。測試資料會共用同一個 P8 測試 Database。

## 7. 建議部署順序

1. 確認新專案 RTDB 已建立，位置為 `asia-southeast1`。
2. 啟用 Email/Password 與 Anonymous Authentication。
3. 建立三個管理角色帳號。
4. 解壓縮套件至新的 GitHub Repository 根目錄，執行 `check-p8-cloud-package.ps1`。
5. 先設定 Firebase Hosting 與 GitHub Actions，部署 Hosting 預覽／測試頁面。
6. 目前不要部署 Database Rules；先完成戰情看板人員定位資料投影及 Rules 隔離修正。
7. 修正後，使用 Emulator／Rules 測試驗證不同角色的讀寫與隱私隔離，再解除部署腳本中的隱私保護閘門，部署至 `heartpower-ems-p8-test`。
8. 完成跨瀏覽器、手機及電腦驗收後，才將 P8 測試站更新至 GitHub `main` 的 Hosting live channel。

## 8. 已知限制與未完成項目

這份是**P8 雲端連線候選版，不是完成端到端驗收的正式版**。以下限制在本次只切換 Firebase 連線時仍存在：

- 賽事名稱、日期及賽事密碼雜湊中的本機預覽資料仍部分存於瀏覽器 `localStorage`。公開賽事狀態會寫入 RTDB，但其他新瀏覽器未必有相同的本機 `eventId`／`passcodeHash`，因此跨裝置隊員申請／登入可能受影響。
- 固定名冊原型仍存於 `localStorage`，不同瀏覽器對名冊增刪或停用的變更不會自動同步。
- 緊急授權功能需要預先建立各呼號專屬的 Firebase Auth 備援帳號；此套件不會自動建立帳號。
- P8 Rules 源自 P8 Emulator 候選規則並將管理角色 Email 網域改為新專案；目前只完成 JSON 格式檢查，尚未在此雲端專案完成完整 Rules 模擬／跨角色讀寫驗收。
- **重要隱私限制：目前 Rules 仍允許 `board-login` 讀取 `unitPublicState`，該資料包含人員定位欄位。雖然戰情看板畫面會依隱私遮罩／人員定位開關隱藏人員標記，但這不代表資料庫層級也禁止讀取；具備戰情看板帳號的人仍可能透過瀏覽器開發工具或 RTDB 請求讀取該節點。** 因此，這一版尚未完整達成「隱私遮罩開啟時不向看板端提供人員定位資料」的安全要求。
- 在修正上述隱私架構前，只能使用虛構案件、虛構患者及假定位測試。不得放入真實人員定位、患者資料或用於實際勤務。建議後續將看板人員定位改由管理端依開關發布至 `boardPublicState` 的獨立投影，並移除看板角色對 `unitPublicState` 的直接讀取權限，再做 Rules 驗收。
- 本次不匯入任何正式案件或患者資料。請使用虛構測試資料。

因此目前可以先驗證雲端登入、Hosting 發布及部分雲端連線；但在修正戰情看板人員定位資料的資料庫層級保護、完成賽事設定／固定名冊跨裝置同步與 Rules 驗收之前，不應將此版本視為符合完整隱私要求，也不應用於實際救護勤務。

## 9. 安全提醒

- Firebase Web App `apiKey` 是瀏覽器端識別設定，會出現在前端，不是 Admin SDK 私鑰；部署後應至 Google Cloud API Key 設定限制允許的網站網域及 API。
- 絕對不要提交 Firebase Admin SDK service account JSON、私鑰、GitHub Token 或任何使用者密碼。
- 不要部署至 `thpaa-b605e` 或任何正式勤務 Firebase 專案。
- Realtime Database Rules 部署會覆蓋目標資料庫目前的 Rules；本套件腳本將目標固定為 `heartpower-ems-p8-test`，不要自行替換為正式 Project ID。
