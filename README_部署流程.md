此專案使用 Firebase Hosting 的 GitHub Actions 整合。先在 GitHub 建立新的空 Repository，將 P8 套件內容放在 Repository 根目錄並 push，然後在 Repository 根目錄執行：

```powershell
firebase login
firebase projects:list
firebase init hosting:github
```

選擇 `heartpower-ems-p8-test` 與此 GitHub Repository，依照提示建立 GitHub Secret 及 Pull Request Preview / main branch Hosting deployment workflows。

目前只先部署 Hosting 網頁。**不要部署 `database.rules.json`**：目前尚有戰情看板帳號可直接讀取 `unitPublicState` 人員定位欄位的隱私缺口；`scripts/deploy-p8-database-rules.ps1` 會主動阻擋部署。待資料投影及 Rules 權限修正、測試通過後才部署 RTDB Rules。

不要把服務帳號 JSON 金鑰、GitHub Token 或密碼存成一般 Repository 檔案或提交至 Git。
