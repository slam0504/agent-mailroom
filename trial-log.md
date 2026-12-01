# 試跑紀錄

## 2026-12-01 dev-bat-version
- 整合者／4.1：主 checkout（`agent-mailroom`，`main`）的 `.venv` 正被日常 Mailroom 服務與 MCP bridge 使用，切換分支會改變新啟動 bridge 載入的程式，所以另開整合 worktree `../agent-mailroom-integ`，主 checkout 維持 `main`。
- 階段執行者／4.1 規劃書：規劃書完成條件 2 要求拒絕 `3.2.11-rc.dev` 等版本，但這些本就高於門檻、依既有規則應接受；規劃書寫錯。執行者改以 `3.2.9-*` 驗證拒絕、`3.2.11-*` 驗證接受並回報，整合者接受，送審時一併告知審查者。
- 審查者／4.4：`codex exec -s read-only` 下 `uv run pytest` 無法建立 uv 快取鎖，全量測試未能在審查端重現；審查者改以既有 venv 跑相關 45 例（`-s` 避開輸出擷取暫存檔）。全量測試由 4.6 整合驗證補上。
- 環境準備（8.1）：p1 worktree `uv sync` 約 1.7 秒。
