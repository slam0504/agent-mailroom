本輪結論為「需修正」：程式碼符合 Task 3；唯一問題是 Step 2 含無關錯誤後，缺少依 r6 要求排除衝突並重跑的證據。

**審查範圍**

- 階段：`mailroom-profile-source-p1`，第 1 輪。
- 基準 SHA：`61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5`
- 受審 SHA：`3ca4e3a6ef1ed5769f5b81a910bb0d873506364e`
- 本次 HEAD 等於受審 SHA，工作目錄乾淨，基準為受審版本的祖先。
- 已讀 r6 指定章節、共用契約、交接紀錄、完整 diff、相關呼叫端與測試 log。r6 SHA-256 與契約記載相符。
- 全程唯讀，未修改檔案或執行 Git 寫入。

**問題清單**

1. **[P2] Step 2 尚未符合 r6 的失敗判定程序。**  
   [step2-fail.txt](/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g2/mr-p1/step2-fail.txt:2092) 記錄 `15 failed, 134 passed, 28 errors`。15 個 FAIL 確實都因舊訊息不符合新斷言，足以證明相應案例會偵測尚未實作的功能；但另外 28 個 ERROR 全是 `Address already in use`，不能算預期失敗。

   r6 §1 明定無關錯誤須「修正後重跑，不得進下一步」。目前提供的檔案中未見排除埠衝突後的 Step 2 重跑紀錄，因此[交接紀錄](/Users/eason/playground/project/agent-mailroom-records/mailroom-profile-source/handoff-p1.md:28)將 Step 0–5 全部列為完成，證據不足。Step 4 全套通過可以證明最終版本的測試結果，不能補證 Step 2 當時符合程序。

   請保留原始失敗，補上隔離執行的實作前測試重現紀錄，明列使用的程式與測試版本、重建差異及結果，再更新交接紀錄。若屬事後重現，須明確標示，不能改寫為原始執行紀錄。

**五項重點核對**

1. **五句 ProbeError：符合。**  
   已以程式將實際拋出的五句完整訊息與 r6 模板比對，含空白、標點及 terminal 不存在時的環境變數提示，全部逐字一致。[bat.py](/Users/eason/playground/project/agent-mailroom-pse-p1/src/agent_mailroom/bat.py:244)只插入呼叫者送出的 profile、terminal、runtime，以及契約指定的匹配筆數；未回顯 BAT 的 preset 或名稱。另以辨識字串實測 preset 不會出現在訊息中，未知 runtime 也會被拒絕。

2. **既有測試 expected 更新：必要且未削弱原意。**  
   [test_failed_validation_does_not_create_room_or_member](/Users/eason/playground/project/agent-mailroom-pse-p1/tests/test_dynamic_registration.py:302)的 runtime／missing 兩列原本都依賴舊訊息中的 `runtime`。更新為各自的新訊息片段，屬 Task 3 拆分錯誤訊息所需的同步調整。HTTP 503、`rooms`／`members`／`bat_bindings` 均為零，以及 pin／disabled 不送出憑證的斷言全部保留；原本防止驗證失敗留下資料的意圖未改變，錯誤原因的辨識反而更精確。

3. **重複 terminal 測試：確實進入多筆分支。**  
   monkeypatch 只替換 `probe.terminals()` 的資料來源，仍呼叫真正的 `target()`。兩筆相同 id 經列表篩選後保留兩筆，觸發 `len(matches) != 1`。本次追蹤也確認執行到 `bat.py:282–285` 的多筆錯誤分支，符合 r6「fixture 回兩筆同 id」的測試意圖。

4. **失敗判定與通過數：數量正確，程序仍有上述缺口。**  
   Step 0 重跑 log 為 `576 passed`；Step 4 為 `583 passed`。新增數量是 `test_bat_poc.py` 三例，加上動態註冊一例乘四種 BAT 版本，共七例，所以 `576 + 3 + 4 = 583` 正確。既有案例改 match 不增加數量。本次亦獨立收集到 583 筆測試。  
   埠佔用可由 fixture 與錯誤紀錄支持；「佔用者就是 sibling p2」則僅有交接說明，本次未取得當時程序證據。

5. **notifications.py 包裝格式：未變。**  
   基準與受審版本的檔案 blob 均為 `98fc33222ac28444dca1ed6fd36837ed93c881e1`。已讀取兩個方法，仍分別使用：
   - `BAT registration validation failed during {stage}: {detail}`
   - `BAT reconnect validation failed during {stage}: {detail}`

**驗證結果**

- 本次獨立執行相關單元案例：`11 passed, 74 deselected`。
- 五句訊息完整比對、preset 不回顯、未知 runtime 拒絕、多筆分支追蹤：通過。
- 全套收集：`583 tests collected`。
- `ruff check --no-cache`：通過。
- `ruff format --check --no-cache`：46 檔已符合格式。
- `git diff --check`：通過。
- 既存 log：Step 0 重跑 `576 passed`；Step 4 `583 passed`。這兩項是本次讀取的既存證據，並非本次重跑結果。

**未驗證項目與試跑觀察**

- 未獨立重跑全套 pytest、動態註冊 TLS／資料庫案例、BAT 實機或跨 repo 整合；本次為唯讀環境，這些案例需要寫入或啟動服務。
- pytest 初次因預設輸出擷取需要暫存檔而受阻；改用 `-s -p no:cacheprovider` 並停用 bytecode 寫入後，完成上述單元測試與收集。
- 固定測試埠 `18765` 在 worktree 間共用；後續須序列執行相關測試。Step 0 已有成功重跑，Step 2 仍待補證。
- 本次未發現其他程式碼修正項目；本結論不代表整合驗證或使用者驗收完成。

審查結論：需修正