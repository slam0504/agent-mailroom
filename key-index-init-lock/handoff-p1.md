# 交接紀錄：key-index-init-lock-p1-filelock

- **目前狀態**：待審查（分支：`feat/key-index-init-lock-p1-filelock`，最新 SHA：`0e99924817bc0f7339f2d6580e8f2216be6a17bf`（審查 r1 後新增的空 commit，只更正 `abc6f8de` 的 commit 訊息措辭；前一版 `ec06c219`、功能 commit 為 `abc6f8de`），已推送且等於 `origin/feat/key-index-init-lock-p1-filelock`）
- **基準起點**：`key-index-init-lock-base-v1`（`060cc84d8cd00ed0e7ff50448936ef107b1e31b1`）
- **相關連結**：規劃書 `docs/plans/2026-12-02-key-index-init-lock.md`（tag `key-index-init-lock-plan-v1`）｜ 票單 Refs：`key-index-init-lock-plan-v1` ｜ 審查紀錄：`review-p1-r1.md`

## 1. 已做的決定
- 鎖檔 `key_index.sqlite3.lock`（與資料庫同目錄，`mode=0o600`），鎖範圍涵蓋建檔、`PRAGMA journal_mode=WAL`、`CREATE TABLE IF NOT EXISTS` 到連線關閉；`mkdir` 在取鎖前。
- 逾時為類別常數 `KeyIndex._INIT_LOCK_TIMEOUT = 5`，逾時拋 `filelock.Timeout`（OSError），不吞、不重試；未改 bridge。
- 建構式與非 record 路徑不變，鎖檔只在 `_ensure_created` 建立；touch／lookup／delete_row／purge 與 INSERT 不加鎖。
- 整合者要求註解限縮診斷措辭：改為只描述本專案並行測試的觀察，不宣稱一律立即失敗或 WAL 不會忙碌（r2 commit）。
- 更新 `_ensure_created` 內已不正確的 race 註解（原「Not O_EXCL ... losing the race」改為說明鎖已序列化）。
- 測試的持鎖者用子程序（`sys.executable -c` + FileLock），不依賴 filelock 同程序行為。
- 範圍：`src/agent_mailroom/identity.py`、`tests/test_identity.py`；新增 3 個測試（a 等待後完成、b 逾時後恢復、c 鎖檔 0o600，c 為 posix 限定 skipif）。

- 審查 r1 問題 1（P2，`abc6f8de` 訊息「會立即回報」超出證據）：歷史不可改寫，改以空 commit `0e99924817bc0f7339f2d6580e8f2216be6a17bf` 更正措辭（trailer 已解析：Refs、Phase），未改任何檔案。
- 審查 r1 問題 2（P3，交接紀錄下一步仍指定舊 SHA）：已將下一步改為送審新 SHA。

## 2. 已驗證／未驗證
- **已驗證**（受測 SHA：`abc6f8de...`）：
  - `uv run pytest -q && uv run ruff check . && uv run ruff format --check .` → 全數通過（576 passed、ruff 皆 exit 0）；證據 `evidence/verify-p1.txt`
  - `uv run pytest -q tests/test_identity.py` → 24 passed；證據 `evidence/test-identity-p1.txt`
  - 200 輪（8 程序，`evidence/repro200.py`，主程序 lookup 驗證 member_name／terminal_id／session_key）：
    - base（改程式前）：137/200 輪失敗，475 例外、475 筆查回失敗，皆為 `OperationalError: database is locked` 於 `PRAGMA journal_mode=WAL`（`evidence/repro-base.txt`）
    - 修正後（commit `abc6f8de`）：0/200 輪失敗，0 例外、0 查回失敗（`evidence/repro-fix.txt`）
  - **反向驗證**：暫時將 `with lock:` 改為 `if True:` 後跑 `tests/test_identity.py`，4 個測試失敗（既有並行建立測試、新增 a、b、c），20 通過；已還原（工作樹乾淨、commit 為鎖存在版本）。
  - r1 後空 commit `0e99924`：`git diff ec06c219 HEAD --stat` 為空（無檔案變更），故不重跑測試；上列驗證結果沿用。
  - r2（只改註解，SHA `ec06c219c94635b7df17aeb23c1bda8b6e7c0eaf`）：`uv run ruff check . && uv run ruff format --check .` 與 `uv run pytest -q tests/test_identity.py`（24 passed）→ 通過；證據 `evidence/verify-p1-r2.txt`。完整 pytest 未重跑（只改註解，上列 576 passed 的受測 SHA 為 `abc6f8de`，r2 僅註解差異）。
- **未驗證**：
  - 真實 dev BAT 連線（規劃書不在範圍）。
  - Codex 端可能無法跑 uv（唯讀沙箱），審查者若無法執行須列為未驗證。
  - 非 posix 平台（Windows）鎖行為與權限測試未跑。

## 3. 下一步
1. 整合者送 Codex 審查 r2（第 2 輪），受審 SHA `0e99924817bc0f7339f2d6580e8f2216be6a17bf`（基準仍為 `060cc84d`）。
2. 審查通過後依 4.5 合併；驗證指令見上。

## 4. 環境設定
- `uv sync` 耗時約 0.75 秒（real；快取命中，已有 uv cache）。
- 無需 `.env`。注意：完整 pytest 約 156 秒。
- 與規劃書不一致：無。補充：200 輪 base 失敗率（137/200）低於規劃書提供的 160/200，屬機器差異，未作為通過條件。
