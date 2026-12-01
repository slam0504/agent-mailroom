本輪需修正診斷措辭；功能實作未發現阻擋問題，但功能 commit 的敘述仍超出保存證據。

- 基準 SHA：`060cc84d8cd00ed0e7ff50448936ef107b1e31b1`
- 受審 SHA：`ec06c219c94635b7df17aeb23c1bda8b6e7c0eaf`
- 審查範圍：基準版規劃書、兩個變更檔案、兩筆 commit 訊息、交接紀錄及指定的六份證據。
- 本機 HEAD 與既有遠端追蹤參照均等於受審 SHA；基準為共同祖先。未 fetch、未修改檔案、未執行 git 寫入。

**問題清單**

1. **[P2] 功能 commit 的「會立即回報」仍未限縮至實測觀察。**  
   `abc6f8deca327dd52717145de01b0544117c336a` 寫道：「多個 bridge 程序同時首次寫入時，PRAGMA journal_mode=WAL 會立即回報 database is locked」。[重現輸出](/Users/eason/playground/project/agent-mailroom-records/key-index-init-lock/evidence/repro-base.txt:1)只保存例外次數與發生位置；[腳本](/Users/eason/playground/project/agent-mailroom-records/key-index-init-lock/evidence/repro200.py:10)沒有量測等待時間，不能據此支持未加條件的「會立即」。

   建議以後續 commit 明確澄清：「本專案並行首次寫入測試曾於 `PRAGMA journal_mode=WAL` 出現 `database is locked`；保存輸出未量測等待時間，不據此推論 busy 等待機制一律失效。」保留既有歷史即可，無須改寫 commit。最後版[程式註解](/Users/eason/playground/project/agent-mailroom-kil-p1/src/agent_mailroom/identity.py:86)已限縮為本專案觀察，並明示 WAL 仍可能回傳忙碌錯誤，這部分符合要求。

2. **[P3，非阻擋] 交接紀錄的下一步仍指定舊 SHA。**  
   [交接紀錄](/Users/eason/playground/project/agent-mailroom-records/key-index-init-lock/handoff-p1.md)頂端正確記載 `ec06c219…`，但「下一步」仍要求送審 `abc6f8de…`。本輪依使用者指定的完整 SHA 審查，未受影響；請同步修正，避免後續誤用。

**規劃書逐項核對**

| 規則／完成條件 | 審查結果 |
|---|---|
| 共用鎖檔與鎖範圍 | 符合。使用同目錄 `key_index.sqlite3.lock`；鎖涵蓋建檔、WAL、建表及 `_connect()` 關閉連線，`mkdir` 在取鎖前。 |
| 延遲建立 | 符合。建構式未新增磁碟寫入；新增鎖僅在 `_ensure_created()` 建立，notification-only 路徑未變更。 |
| 缺表修復 | 符合。每次 `record()` 仍執行 `CREATE TABLE IF NOT EXISTS`，既有修復測試保留。 |
| 權限 | 符合。目錄建立使用 `0o700`、資料庫使用 `0o600`，新增 FileLock 明確設定 `mode=0o600`，並新增 POSIX 權限測試。 |
| 5 秒逾時 | 符合。類別常數 `_INIT_LOCK_TIMEOUT = 5` 傳入 FileLock；初始化層沒有吞錯或額外重試。 |
| bridge 回報 Timeout | 符合。本次直接檢查已安裝 filelock 3.32.6，確認 `Timeout` 繼承 `OSError`；[record_binding](/Users/eason/playground/project/agent-mailroom-kil-p1/src/agent_mailroom/bridge.py:151)既有 `except (OSError, sqlite3.Error)` 會交由 `log_index_error` 寫入 stderr。 |
| 其他操作及 INSERT 不加鎖 | 符合。INSERT 在 `_ensure_created()` 返回後執行；其他方法未變更。 |
| 既有測試保留 | 符合。原測試未刪除，新增三個測試。 |
| 新增測試驗證意圖 | 靜態審查符合，詳見下述限制。 |
| 200 輪逐筆查回 | 腳本符合；保存輸出記載修正後 200 輪零失敗。 |
| 完整驗證指令 | 功能 commit 有完整通過紀錄；受審版另有 identity 與 ruff 通過紀錄。 |

新增[等待測試](/Users/eason/playground/project/agent-mailroom-kil-p1/tests/test_identity.py:363)由另一程序持鎖，確認 `record()` 尚未完成、資料庫尚未建立，釋鎖後成功查回；[逾時測試](/Users/eason/playground/project/agent-mailroom-kil-p1/tests/test_identity.py:387)確認拋出 `Timeout`、沒有對照，釋鎖後可恢復。移除鎖時，前者通常會提前完成而失敗，後者不會得到預期例外。因此測試確實針對鎖的意圖。交接宣稱的移除鎖反向驗證未附獨立輸出，本次未將它視為已重現結果。

**驗證結果**

- 本次直接執行：
  - `ruff check --no-cache .`：通過。
  - `ruff format --check --no-cache .`：通過，44 個檔案。
  - `git diff --check`：通過。
  - 比較 `abc6f8de…` 與受審版兩檔的 AST（可執行語法結構）：相同，確認最後一筆 commit 僅改註解。
- 保存證據：
  - `verify-p1.txt`：功能 commit 完整 pytest **576 passed**；ruff check、format 均 exit 0。
  - `test-identity-p1.txt`：**24 passed**。
  - `verify-p1-r2.txt`：受審內容 identity **24 passed**；ruff 均 exit 0。
  - pytest 紀錄有一項 Starlette／AnyIO 棄用警告，沒有測試失敗。

重現腳本第 25–41 行使用八個程序工作者，每輪建立新目錄，等待八次 `record()` 結果後，**仍逐一執行八次 `lookup()`**，核對筆數、`member_name`、`terminal_id`、`session_key`；沒有只檢查程序成功。它以程序池並行提交，沒有同步起跑屏障，但基準輸出確實捕捉到競態：

- 基準：200 輪中 137 輪失敗，475 個例外、475 筆查回失敗，位置均為 WAL PRAGMA。
- 修正後：200 輪零失敗、零例外、零查回失敗。

兩份輸出未自行記錄 SHA；版本歸屬依交接紀錄，無法單憑輸出獨立證明。

**未驗證項目與試跑觀察**

本次 pytest 在啟動捕捉輸出時，因唯讀沙箱沒有可用暫存目錄而中止，尚未執行測試；未獨立重跑完整套件、200 輪重現、移除鎖反向驗證或 bridge 實際逾時回報。真實 BAT 連線不在規劃範圍；非 POSIX 行為也未驗證。

既有虛擬環境可直接執行 ruff 與 Python，無須安裝。git 發出無法建立 `/tmp/xcrun_db-*` 快取的警告，但指定 SHA 的讀取、差異與祖先核對均有返回結果。這些限制應由整合者轉記試跑紀錄。

審查結論：需修正