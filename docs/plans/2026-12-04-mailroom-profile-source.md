# Mailroom 改讀 BAT profile 身分（mailroom-profile-source）：規劃書

## 依據

- 實作計畫第 6 版（已核定為執行計畫）：`/Users/eason/playground/project/bat-mailroom/workflow-audit-20261112/data/profile-id-binding-impl-plan-draft-20261204-r6.md`，SHA-256 `d9595dc5ab8a0b7d8882b7c5b534ba7cc8df4e959ffcc7de77a4413d687d70c4`。各 Task 的步驟、測試名稱、固定文字與判定以該檔為準；本規劃書只列階段分工。
- 共用契約：`docs/plans/2026-12-04-mailroom-profile-source-contract.md`（與 BAT topic `bat-profile-env` 相同）。
- G0 基準：`main`＝`origin/main`＝`7835baca4e2c259b8e7fbb8fe957221d28b7edad`（2026-12-04 核對）。

## 目標

工具說明改為要求 agent 讀取自己 terminal 環境的 `BAT_PROFILE_ID`／`BAT_AGENT_SESSION_ID`；目標驗證錯誤拆分，明確指出 terminal 不在所送的 profile。

## 階段

p1、p2 可平行，皆從 `mailroom-profile-source-base-v1` 建立。

| 欄位 | p1（計畫 Task 3，錯誤訊息） | p2（計畫 Task 4，工具說明） |
|---|---|---|
| 分支／worktree | `feat/mailroom-profile-source-p1-target-errors`／`../agent-mailroom-pse-p1` | `feat/mailroom-profile-source-p2-env-instructions`／`../agent-mailroom-pse-p2` |
| 範圍 | `src/agent_mailroom/bat.py`（`open_profile`、`target`）、`tests/test_bat_poc.py`、`tests/test_dynamic_registration.py` | `src/agent_mailroom/bridge.py`（instructions 與 docstring）、`src/agent_mailroom/models.py`（`profile_id` Field 描述）、`src/agent_mailroom/prompt.py`、`docs/bat-notifications.md`、`README.md`、`tests/test_mcp.py` |
| 前置階段 | 無 | 無（依共用契約，不需等 p1） |
| 共用檔案負責者 | p1 | p2（兩階段檔案不重疊） |
| 允許開始條件 | `mailroom-profile-source-base-v1` 已建立，且通過計畫 §1「階段起點核對」 | 同 p1 |
| 完成條件 | 計畫 Task 3 Step 0–5 全部達成：Step 0 基準 0 failed、ruff exit 0；Step 4 通過數＝Step 0 實測數＋新增測試數；已推送；交接紀錄已寫 | 計畫 Task 4 Step 0–5 全部達成，同 p1 判定；省略 `profile_id` 仍為 `default`（Q1 甲）；已推送；交接紀錄已寫 |

## 驗證指令

```
.venv/bin/pytest && .venv/bin/ruff check && .venv/bin/ruff format --check
```

判定：0 failed、ruff 兩條 exit 0。

## 合併

合回 `main`，且必須在 BAT topic `bat-profile-env` 通過 4.6 之後（否則工具說明會指向尚不存在的變數）。兩個 topic 都通過 4.6 後先做跨 repo 整體審查（計畫 §8 G4），實機驗收（G5）通過後才合回 `main`（G6）。每一關都須另行核准。

## 不在範圍內

- 省略 `profile_id` 的預設值變更（Q1 甲：維持 `default`）。
- 既有 binding、key_index 資料遷移。
- agy runtime 支援與 Codex terminal 的身分變數。
