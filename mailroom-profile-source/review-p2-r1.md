mailroom-profile-source-p2 第 1 輪審查完成，未發現阻擋通過的實作問題。

- 基準 SHA：`61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5`
- 受審 SHA：`e90fb1598afee910066c2f4989007c56022cc84c`
- 審查依據：git-branch-workflow 草案 4.4、r6 §1／§2 Q1／Task 4、共用契約及交接紀錄。
- 本輪全程唯讀，未修改檔案或執行 Git 寫入；結束時 HEAD 仍為受審 SHA，工作樹乾淨。

**審查結論與問題清單**

無阻擋問題，三項重點均符合：

1. [instructions](/Users/eason/playground/project/agent-mailroom-pse-p2/src/agent_mailroom/bridge.py:72)：將實作中的換行換成單一空白後，與 r6 固定文字完全相同，包含反引號、大小寫及標點。交接所稱「只在空白處換行」成立。
2. [欄位描述與相容性](/Users/eason/playground/project/agent-mailroom-pse-p2/src/agent_mailroom/models.py:136)：description 與 r6 逐字一致；預設仍為 `"default"`。本輪實際檢查 `BatRegistration`、建立房間、加入與重新連線的請求模型，省略 `profile_id` 均得到 `default`。HTTP／MCP 共用此模型，相關執行邏輯未變；沒有資料遷移變更。
3. docs、README、工具 docstring 與 notification prompt 均指向自己 terminal 的 `BAT_PROFILE_ID`／`BAT_AGENT_SESSION_ID`。docs 三處範例、缺值回報、Codex 尚無變數的限制，以及省略欄位的相容說明，均符合契約。既有測試斷言未被放寬。

**驗證結果**

本輪實際執行：

- 相關 pytest：`4 passed, 7 deselected`，含三個新增案例與既有恢復順序案例。
- `ruff check --no-cache`：通過。
- `ruff format --check --no-cache`：通過，46 個檔案。
- `git diff --check`：通過。
- 固定文字、欄位描述及請求模型檢查：通過。
- `bridge.py`／`prompt.py` 移除文字內容後的 AST 比較：與基準相同。
- r6 SHA-256 與契約記載的 `d9595dc5…87d70c4` 相符；基準前的規劃／契約 commit 與檔案清單亦符合交接紀錄。

已讀既有 log，以下並非本輪重跑：

- 基準：`576 passed, 1 warning`。
- Step 2：`2 failed, 1 passed`；失敗分別為缺少環境變數文字及 description，相容性案例通過。
- 修改後全套：`579 passed, 1 warning`，符合基準加三項測試。

**未驗證項目**

- 本輪未重跑全套 pytest、HTTP／MCP 註冊端到端流程，也未操作既有 binding／key_index 資料。
- 未執行真實 BAT 環境、跨 repo 整合與 G5 實機驗收；本結論僅適用本階段指定 SHA。
- 交接所述中間兩次「26 errors」與 E501 修正過程，指定目錄未見對應獨立 log，未能逐次核對。

**試跑觀察**

- 既有基準失敗紀錄分別保留 `536 passed／40 errors`、`562 passed／14 errors`；後者明確出現固定埠 18765 的占用錯誤。交接將原因歸於 p1 同時測試，但本輪沒有程序證據可獨立確認占用者。
- Step 2 log 顯示使用篩選執行三個案例，與計畫要求執行整份 `tests/test_mcp.py` 有程序差異；後續全套通過紀錄已涵蓋該檔。
- 本輪 pytest 首次因預設輸出擷取需要暫存檔而受唯讀限制阻擋；改用 `-s -p no:cacheprovider` 後四項測試通過。Git 亦出現系統快取寫入警告，但查詢仍回傳結果。

審查結論：通過
