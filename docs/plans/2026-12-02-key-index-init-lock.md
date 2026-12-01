# KeyIndex 並行初始化序列化：規劃書

## 背景

`KeyIndex._ensure_created()`（`src/agent_mailroom/identity.py`）在每次 `record()` 前執行 `PRAGMA journal_mode=WAL` 與 `CREATE TABLE IF NOT EXISTS`，但沒有把這兩步在程序之間序列化。多個 bridge 程序同時對一個尚未初始化的 `key_index.sqlite3` 首次寫入時，可能出現 `sqlite3.OperationalError: database is locked`。

- 2026-12-01 dev-bat-version 的 4.7 驗證中，`tests/test_identity.py::test_key_index_record_survives_concurrent_creation_from_separate_processes` 間歇失敗；main 上也可重現。dev-bat-version-p1 未修改 identity 相關程式。
- 提供的實測結果（本次未重跑）：8 程序 × 200 輪，160 輪失敗，失敗位置為 `PRAGMA journal_mode=WAL`。
- 診斷限縮：`timeout=5` 在本次競態未等待；預先切成 WAL 的本次測試無失敗。依 SQLite 官方說明，busy 等待機制不保證每次鎖競爭都會啟用，WAL 模式仍可能回傳忙碌錯誤；以上只描述本次觀察，不推論為一般保證。本機 SQLite 3.50.4。
- 影響：bridge 的 `record_binding` 會攔下索引寫入錯誤並只寫 stderr，註冊仍成功，但缺少 terminal ID 對照，之後 `recover_session` 無法依 terminal ID 找回 session_key。

2026-12-02 使用者核定：以 FileLock 序列化初始化。

## 規則

- 所有程序使用同一個鎖檔：與資料庫同目錄的 `key_index.sqlite3.lock`。
- 鎖的範圍：`_ensure_created()` 中從建立資料庫檔案、`PRAGMA journal_mode=WAL`、`CREATE TABLE IF NOT EXISTS`，到該連線關閉為止。目錄必須先存在才能建立鎖檔，`mkdir` 可在取鎖前。
- 逾時：明確設定 5 秒（類別常數，方便測試覆寫）。逾時時 `record()` 拋出 `filelock.Timeout`（屬於 `OSError`），由 bridge 既有的 `log_index_error` 回報到 stderr；不吞掉錯誤、不重試。
- 保留：延遲建立（建構式與 notification-only 路徑不得建立目錄、資料庫或鎖檔）、缺表修復（每次 `record()` 仍執行 `CREATE TABLE IF NOT EXISTS`）、資料庫檔 0o600、目錄 0o700。鎖檔權限設為 0o600。
- `touch`／`lookup`／`delete_row`／`purge` 與 `record()` 的 INSERT 不加鎖（不在本次範圍）。

## 階段

只有一個階段 `p1`。

| 欄位 | 說明 |
|---|---|
| 範圍 | `src/agent_mailroom/identity.py`（`KeyIndex._ensure_created` 與相關常數）、`tests/test_identity.py` |
| 前置階段 | 無 |
| 共用檔案負責者 | p1 |
| 允許開始條件 | `key-index-init-lock-base-v1` 已建立 |
| 完成條件 | 見下方 |

完成條件：

1. 依「規則」實作完成；既有 `test_identity.py` 測試（含並行建立測試與延遲建立／權限測試）全部保留且通過。
2. 新增測試（放在 `tests/test_identity.py`）：
   a. 另一個程序或另一個鎖持有者持有 `key_index.sqlite3.lock` 時，`record()` 會等待、不會完成寫入；釋鎖後在逾時內完成，並可用 `lookup()` 查回。
   b. 持鎖超過逾時時（測試可把逾時覆寫成短時間），`record()` 拋出 `filelock.Timeout`，且未寫入對照；釋鎖後再次 `record()` 成功並可查回。
   c. 鎖檔權限為 0o600（posix）。
   測試必須針對意圖：若移除鎖，a、b 會失敗。
3. 200 輪重現測試：以 8 個獨立程序、每輪新目錄同時首次 `record()`，每輪 8 筆對照都要能以 `lookup()` 正確查回（`member_name`、`terminal_id`、`session_key` 相符）。修正後 200 輪 0 失敗。修正前在 base 上用同一支腳本跑一次作為對照（預期有失敗，用來證明腳本能抓到問題；結果照實記錄，不作為通過條件）。腳本與輸出保存供審查，不提交進 repo。
4. 驗證指令通過，完整輸出保存供審查。

## 驗證指令

```
uv run pytest -q && uv run ruff check . && uv run ruff format --check .
```

## 不在範圍內

- 4.8 分支清理（dev-bat-version 與本 topic）。
- 真實 dev BAT 連線驗收。
- bridge 錯誤處理與其他 `KeyIndex` 方法的鎖。
