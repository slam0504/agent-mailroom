# 交接紀錄：mailroom-profile-source-p2-env-instructions

- **目前狀態**：審查通過（review-p2-r1.md）；G3 已 squash 進整合分支（`0c06f83`，chore(verify) `d9aa33f`，586 passed）（整合者 2026-12-04 更新；以下為階段完成時資訊：分支：`feat/mailroom-profile-source-p2-env-instructions`，最新 SHA：`e90fb1598afee910066c2f4989007c56022cc84c`，已推送、遠端相符）
- **基準起點**：`mailroom-profile-source-base-v1`（`61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5`）
- **相關連結**：規劃書 tag `mailroom-profile-source-plan-v1` ｜ 執行計畫 r6（SHA-256 d9595dc5…70c4，開工核對相符）Task 4 ｜ 審查紀錄：`review-p2-r1.md`（通過，受審 SHA `e90fb15`）

## 1. 已做的決定
- instructions 以 r6 固定文字取代，僅為符合 ruff E501（100 字）在空白處換行，用字不變；斷言用語（`never assume profile_id default`）未被換行切開。
- docstring（create_room／join_room／reconnect_member／recover_session）與 `prompt.py` 補上 BAT_PROFILE_ID／BAT_AGENT_SESSION_ID 來源說明；`prompt.py` 兩行拆開以符合 E501。
- `models.py` 只把 `profile_id` 改成 `Field(default="default", description=...)`，預設不變（Q1 甲）。
- docs 範例值改 `"<BAT_PROFILE_ID 的值>"`（3 處）；`:72` 改述省略為 default 的相容說明；`:43` 補 printenv 提示與 Codex terminal 目前無這兩個變數；README 的 v0.5 段補來源說明。
- 既有 instructions 測試未因新文字失敗，未放寬任何既有斷言。

## 2. 已驗證／未驗證
- **Step 0 起點核對**（原文：`/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g2/mr-p2/step0-start.txt`）：
  - (a) `git rev-parse HEAD`＝`61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5`＝`mailroom-profile-source-base-v1^{commit}` → 相符
  - (b) `git merge-base --is-ancestor 7835baca… HEAD` exit 0
  - (c) commit 清單：`61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5`、`aa9a1b45b94552b2d952fb906b44216e79a45b71`；檔案：`docs/plans/2026-12-04-mailroom-profile-source-contract.md`、`docs/plans/2026-12-04-mailroom-profile-source.md` → 與 G1 紀錄相符
- **Step 0 基準**：第一次全套 pytest `536 passed, 40 errors`，錯誤原文 `OSError: [Errno 48] Address already in use`（`tests/conftest.py:61`，固定測試埠 18765）；原因是 p1 worktree 同時跑 pytest 搶同一埠，非程式問題。p1 閒置後重跑：`576 passed, 1 warning in 156.61s`（與 F20 的 576 相符）；`ruff check` All checks passed；`ruff format --check` 46 files already formatted。
- **Step 2**（`step2.txt`）：`2 failed, 1 passed`。`test_instructions_point_to_bat_env`：`AssertionError: assert 'BAT_PROFILE_ID' in '...'`；`test_bat_registration_schema_describes_profile_source`：`KeyError: 'description'`；`test_omitted_profile_id_stays_default` PASS。兩個失敗皆因新功能未實作，與預期一致。
- **Step 4**：全套 `579 passed, 1 warning`（576＋3，符合）；`ruff check` 通過；`ruff format --check` 通過（46 files）。中間兩次因 p1 同時跑 pytest 造成埠衝突（26 errors，同一 OSError），閒置後重跑通過；另有一次 ruff E501 3 處，已換行修正後全過。
- **未驗證**：（Codex 審查：r1 通過，整合者 2026-12-04 更新）真實 BAT 環境下 agent 讀 env 的實機行為（屬 G5）；Q1 相容性僅以單元測試確認預設值，未跑 HTTP API 端到端。

## 3. 下一步
1. 整合者以 `codex exec -s read-only` 審查受審 SHA `e90fb1598afee910066c2f4989007c56022cc84c`。
2. 跑全套 pytest 時需與 p1 錯開（固定埠 18765，須序列執行）。

## 4. 環境設定
- worktree：`/Users/eason/playground/project/agent-mailroom-pse-p2`；`uv sync` 建 `.venv`（約 0.41 秒，使用 uv 快取）；用 `.venv/bin/pytest`、`.venv/bin/ruff`。無 secret。
- log：`/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g2/mr-p2/`
