# 需求與驗證追溯

|需求|實作|驗證|
|---|---|---|
|四錢袋500元、多種合理分配|rules.gd budget_checks、main.gd show_budget|有效、邊界、不足、超額、負數、小數測試|
|情境分類、預算決策與餘額|questions.json products、classify、decide_buy|五商品正確與先錯後改流程、每筆金錢守恆|
|六客人總價找零與建議|customers、submit_checkout|六題三部分全部正確及先錯後改、個人錢袋不受影響|
|緊急金、延後玩具、可信成人|emergencies、answer_emergency|五題兩條作答路徑、一次40元、儲蓄不變|
|每站完成才解鎖、四徽章與證書|complete_unit、show_certificate|四站進度、最終100%與100/26兩種總分|
|分數一致、重試不刷分|first-attempt flags、events|每次事件得分重算與總分相等|
|完整來源與素材|.blend、兩GLB、字型授權、音訊|Blender產出、Godot匯入與Web匯出|
|瀏覽器遊玩與部署|docs、pages.yml|本機Chrome畫面與操作、Pages公開網址檢查|

自動測試直接操作 Godot UI 元件文字及其相同處理函式，不宣稱替代真實滑鼠／觸控測試。瀏覽器畫面檢查與真實操作另行記錄。學生試玩與實體平板驗證未完成，沒有聲稱教學成效已驗證。
