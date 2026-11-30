# 大溪老街理財小當家：零用錢大冒險

適合國小四年級的繁體中文生活理財遊戲。Godot 4.5.1 製作，使用 Blender 原創 3D 紙雕街屋、人物與道具。所有價格、金錢均為虛擬教學設定，無帳號、無真實交易、無投資商品。

**線上遊玩：https://tschph085-maker.github.io/1123Game3/**

## 遊玩方式

- 電腦用方向鍵或 A / D 左右移動；走近任務攤位後按空白鍵、Enter，或點「看看攤位」。
- 平板按住畫面上的向左、向右按鈕，再點互動按鈕。橫向畫面體驗較好；可進入全螢幕。
- 四站必須依序完成。沒有倒數、跳躍障礙或速度分數。
- 答錯會解釋並允許重試。徽章代表完成修正，分數保留首次作答紀錄。
- 「玩法」內可切換減少動態、查看收支；聲音預設關閉，可自行開啟。
- 進度僅存在目前瀏覽器／本機；清除網站資料或換裝置不會保留。可重新開始。
- 結尾可下載學習證書圖片，不需輸入學生姓名。

## 四站與計分（每站25分，總分100）

1. **零用錢規劃桌**：500元，以10元為單位分配。合計500元、需要至少180元、儲蓄至少50元、緊急金至少40元；想要可為0元。符合所有條件得25分，可在確認前自由修改。例：200/150/100/50，或180/230/50/40。比例是本次任務限制，並非每個家庭的標準答案。
2. **買家採買**：五筆情境商品，每筆首次分類答對2分、首次購物決策合理3分。必要餐飲與交通共180元，必須照顧；想要可在對應錢袋足夠時購買，或選擇延後。超支不會扣款，不能挪用儲蓄。每次回饋顯示原因與餘額。
3. **賣家收銀**：六位客人，每題總價1分、找零1分、消費建議2分；六題全完成另得1分。三項依首次完整送出分開計分；答對部分鎖定，錯誤部分可修正。客人付款不是玩家收入，不改變玩家錢袋。
4. **突發狀況**：水壺摔壞的五個連續決定，每題首次答對5分。引導先安全、再找老師、判斷必要支出、用緊急金支付40元水費、延後預算不足的玩具、必要時請可信任成人處理。水費只扣一次。

需要／想要取決於**當下情境**。不把豆干、玩具固定貼標籤，也不把合理的想要消費判為壞行為。所有支出可在收支紀錄核對：**累計支出＋四袋餘額＝500元**。

完成進度與首次答對分數分開：四站完成就是100%進度，總分不一定100。這是形成性練習，不是正式學力測驗或理財能力認證。

## 本機啟動

1. 安裝官方 [Godot 4.5.1](https://godotengine.org/download/archive/4.5.1-stable/)。
2. 下載本儲存庫或網站上的「完整專案」，解壓縮。
3. 在 Godot 匯入 `game/project.godot`，等待素材匯入，按 F6/F5 中的 **F5** 執行主場景。
4. 命令列：`godot --path game`。

完整下載包亦含已匯出的 `docs/play/`。以 Python 3 在專案根目錄執行：

```sh
python3 -m http.server 8000 --directory docs
```

開啟 `http://localhost:8000/`。不能只雙擊HTML檔，WebAssembly須透過HTTP伺服器載入。瀏覽器需支援 WebGL 2 與 WebAssembly，建議近期 Chrome / Edge / Firefox；本專案使用單執行緒，不需跨來源隔離標頭。

## Blender 來源與重建

- `blender/DaxiPaperTown.blend`：完整可編輯來源，含街屋、分層紙板造型、角色、豆干攤車、陀螺、復古收銀機、硬幣與教學紙鈔。
- `blender/build_scene.py`：用 Blender Python 重建原創場景、兩個 GLB 與預覽。
- `blender/optimize_export.py`：把街景依材質合批，降低網頁繪圖呼叫；不改動來源 .blend。
- `game/assets/town.glb`、`child.glb`：遊戲實際使用的模型。Blender 使用 Z 軸向上，Godot 匯入時自動轉換。

```sh
blender --background --python blender/build_scene.py
blender --background --python blender/optimize_export.py
```

來源在 Blender 5.3.0 產生。Godot 開啟專案不需安裝 Blender，因為使用預先匯出的 GLB。

## 測試與網頁匯出

```sh
godot --headless --path game --script "$PWD/tests/run.gd"
python3 tools/get_web_template.py /tmp/web_nothreads_release.zip
python3 tools/export_web.py /path/to/godot /tmp/web_nothreads_release.zip
```

也可在 Godot 安裝對應 4.5.1 官方匯出模板，使用 `Web` 預設匯出。官方模板下載腳本利用 Range 僅取需要的單執行緒模板，若代理不支援 Range，請從 Godot 編輯器安裝完整官方模板。

GitHub Actions 會測試、匯出、打包完整來源與已建置版本，再部署 Pages；不把大型引擎執行檔提交進原始碼。Pages 的 Source 設為 GitHub Actions。

## 素材與教學說明

本專案原創角色、場景、模型與程式採 MIT；字型為 Noto Sans TC 衍生的 Daxi TC 半粗體子集，依 SIL OFL 1.1 授權，詳見 `game/assets/OFL.txt`。音效與短背景旋律為本專案合成原創音訊。沒有使用《小小夢魘》的角色、場景、音樂或故事。

僅參考 [Little Nightmares 官方商店頁](https://store.steampowered.com/app/424840/Little_Nightmares/?l=tchinese)的側視探索呈現。大溪文化依[桃園觀光導覽網](https://travel.tycg.gov.tw/zh-tw/travel/attraction/414?OpBrowser=1)，先存後花概念可參考[行政院兒童網](https://kids.ey.gov.tw/Page/1CE6DF7CB88B7D7)。街景是原創文化意象，並非真實店家的精確重建；價格不代表現場售價。

技術測試不等於學生實測。尚未進行四年級學生的正式使用性或學習成效研究，建議教師先試玩，再依學生閱讀與計算能力搭配引導。
