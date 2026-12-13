# mailroom-profile-source G5 自動化實機驗收與 G6 核准紀錄（2026-12-13）

- **驗收方式**：`g5-auto run --live --backend dtc`（自動化實機驗收，取代 2026-12-05 暫停之手工 r5 流程）
- **批次 ID**：`g5-dtc-20261213-r1`
- **受測版本**：
  - BAT：`main` @ `6719fbdb620c0e01bcbf4d3d91e926b88eb8cfa0`（PR #7 已合併 `feat/bat-profile-env` 與 `dev-test-channel`）
  - Mailroom：`feat/mailroom-profile-source` @ `d9aa33f529aece9a78ec09ecaf7a8edf34e6876c`
- **離線預檢（`--run-offline`）**：`OFFLINE_GATE: PASS`（447 檔，`tree_sha256=797fd75be71112e3aecbbea7eb7955f0d6c09f7f0e5041933d88df3db5e49b9b`，`OVERRIDES: none`）
- **授權預檢（`--authorized`）**：`PREFLIGHT: PASS`（`f0_run_dir=/Users/eason/playground/project/bat-mailroom/.scratch/g5-auto-feas/runs/20261213T193947-f0gate`，`OVERRIDES: none`）

## 實機驗收結果（round-1，耗時 4m15s）

- **產品驗收點（V1–V8a）**：`47/47 PASS`（`all_pass: true`）
- **費用**：`$0.119839 USD`（上限 `$1.00 USD`）
- **洩漏檢查**：`leak_hits=0`
- **隔離與清理讀回**：
  - `18875`／`19886` 埠 `free`、`~/.claude.json` local MCP 移除並讀回 `absent OK`、`dev-test-channel.json` 移除、日常 BAT 與日常 Mailroom 均無變動（`bat_ok: true`、`mailroom_ok: true`）。
  - `cleanup_ok=False` 唯一原因：`step6_readback` 當下掃到 2 個環境指向 run dir 的 PID（`12824`、`12840`）。事後以 `ps -o pid,ppid,lstart,args -p 12824,12840` 複查確認兩者皆已自行結束、無殘留程序。
- **證據路徑**（本機 `.scratch`）：
  - `/Users/eason/playground/project/bat-mailroom/.scratch/g5-auto-feas/runs/g5-dtc-20261213-r1/summary.json`
  - `/Users/eason/playground/project/bat-mailroom/.scratch/g5-auto-feas/runs/g5-dtc-20261213-r1/round-1/t0-verdict.json`
  - `/Users/eason/playground/project/bat-mailroom/.scratch/g5-auto-feas/runs/g5-dtc-20261213-r1/round-1/evidence/cleanup.json`

## 使用者核定（2026-12-13）

- 使用者核定接受本次 47/47 實機驗收結果（殘留 PID 已複查結束），授權書重設回 `PENDING_USER_APPROVAL`，核准進入 G6：將 `feat/mailroom-profile-source` 合併回 `main`、推送並清理已合併之 worktree 與本地／遠端分支。

## G6 結案紀錄（2026-12-13）

- 合併前整合驗證 commit：`e2d1b2e`（`pytest -q` 586 passed、`ruff check` 與 `ruff format --check` 全數通過）
- `main` 合併 commit：`4dd2d6c`（已推送 `origin/main`）
- 4.8 清理完成：已移除 `agent-mailroom-pse-integ`、`agent-mailroom-pse-p1`、`agent-mailroom-pse-p2` worktrees，並刪除對應 3 個本地與遠端分支；保留 `main` 與 `workflow-records`。
