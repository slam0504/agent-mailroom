# 試跑紀錄

## 2026-12-01 dev-bat-version
- 整合者／4.1：主 checkout（`agent-mailroom`，`main`）的 `.venv` 正被日常 Mailroom 服務與 MCP bridge 使用，切換分支會改變新啟動 bridge 載入的程式，所以另開整合 worktree `../agent-mailroom-integ`，主 checkout 維持 `main`。
- 階段執行者／4.1 規劃書：規劃書完成條件 2 要求拒絕 `3.2.11-rc.dev` 等版本，但這些本就高於門檻、依既有規則應接受；規劃書寫錯。執行者改以 `3.2.9-*` 驗證拒絕、`3.2.11-*` 驗證接受並回報，整合者接受，送審時一併告知審查者。
- 審查者／4.4：`codex exec -s read-only` 下 `uv run pytest` 無法建立 uv 快取鎖，全量測試未能在審查端重現；審查者改以既有 venv 跑相關 45 例（`-s` 避開輸出擷取暫存檔）。全量測試由 4.6 整合驗證補上。
- 環境準備（8.1）：p1 worktree `uv sync` 約 1.7 秒。
- 整合者／4.6：squash `6861b11`，4.6 整合驗證通過（573 passed），`chore(verify)` `5bbc84f` 已推送。
- 整合者／4.7 步驟 1：`origin/main` 仍是 `0420517`，併入無變化；驗證失敗 1 項 `tests/test_identity.py::test_key_index_record_survives_concurrent_creation_from_separate_processes`（`sqlite3.OperationalError: database is locked`），未建立驗證紀錄、未推送。分支上完整執行 5 次失敗 3 次（含執行者 1 次）；單獨跑 test_identity.py 5 次全過；main 上完整執行 3 次全過。p1 未改 identity 相關程式，因果未定。停止，交使用者決定。
- 機器未設定 git user.email，本 topic 的 commit 作者是自動推得的 `eason@cengyichengdeMacBook-Pro.local`。
- 整合者／4.7 診斷：只跑 `test_bat_poc.py`＋`test_identity.py` 各 6 次，分支失敗 2 次、main（`0420517`）也失敗 2 次，都是同一個 identity 並行測試。確認是 main 既有的不穩定測試，與 p1 無關；先前 main 完整執行 3 次全過屬偶然。
