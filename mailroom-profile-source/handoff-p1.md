# mailroom-profile-source-p1 交接紀錄

## 目前狀態
- 分支 feat/mailroom-profile-source-p1-target-errors，頂端 SHA 3ca4e3a6ef1ed5769f5b81a910bb0d873506364e（已推送，遠端相符）；起點 tag mailroom-profile-source-base-v1 = 61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5
- worktree：/Users/eason/playground/project/agent-mailroom-pse-p1；計畫 r6（SHA-256 d9595dc5…70c4，開工已核對）Task 3 Step 0–5 完成；審查狀態（整合者 2026-12-04 更新）：第 1 輪需修正（Step 2 證據）、第 2 輪通過（受審 SHA `3ca4e3a`，review-p1-r2.md）；Step 2 以事後重現補證，不追認原始執行順序符合 r6；G3 已 squash 進整合分支（`be76c76`，chore(verify) `46322db`，583 passed）

## 階段起點核對（§1 a/b/c 原文）
```
(a) HEAD=61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5 base=61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5
(b) is-ancestor exit=0
(c) commits:
61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5
aa9a1b45b94552b2d952fb906b44216e79a45b71
files:
docs/plans/2026-12-04-mailroom-profile-source-contract.md
docs/plans/2026-12-04-mailroom-profile-source.md
```
與 G1 記錄一致（base=61ce4bb；commit 清單 61ce4bb、aa9a1b4；檔案清單兩份 docs/plans）。

## 已做的決定
- unknown runtime（presets 為 None）且 terminal 存在時，歸為「is not a {runtime} terminal」。
- 重複 terminal 測試以 monkeypatch probe.terminals 構造（Peer fixture 以 dict 存 terminal，無法放兩筆同 id）。
- 動態註冊新增案例用 profile default＋不存在的 terminal（若用不存在的 profile，會在 profile 階段失敗，到不了 target）。
- 偏差：既有 test_failed_validation_does_not_create_room_or_member 的 expected 字串（runtime／missing 兩列，原為 "runtime"）依新訊息改為 "is not a codex terminal"／"was not found in profile"；r6 未逐項列此案例，但舊文字被新訊息取代，不改則 8 個參數化案例失敗。notifications.py 未改。

## 已驗證／未驗證
- Step 0：第一次全套 549 passed／27 errors，原因 tests/conftest.py 固定埠 18765 被同時執行的 sibling worktree（agent-mailroom-pse-p2）pytest 佔用（OSError: Address already in use），非程式失敗；等 p2 結束後重跑：576 passed（與 F20 一致）。ruff check、ruff format --check 皆 exit 0。證據 step0-*.txt。
- Step 2：新／改案例 15 failed，原文皆為 Regex pattern did not match（Actual: 'Target must match the selected claude runtime in this profile.' 或 'Select an existing local BAT profile; remote aliases are unsupported.'）與 'during target: BAT terminal' 不在舊訊息內，判定為新功能未實作。另有 28 errors 為同一埠佔用。證據 step2-fail.txt。
### Step 2 事後重現（第 1 輪審查修正）
**以下為事後重現，非原始執行紀錄**；原始 step2-fail.txt 保留不動（15 failed, 134 passed, 28 errors，28 errors 為埠 18765 被占用）。
- base：mailroom-profile-source-base-v1 = 61ce4bbe7c9d55b4402aeef92cd454ea40e47ce5（detached 暫時 worktree，src/ 為 base）
- 測試檔來源：3ca4e3a6ef1ed5769f5b81a910bb0d873506364e 的 tests/test_bat_poc.py、tests/test_dynamic_registration.py
- 重建差異（git diff --stat HEAD）：只有這兩個測試檔（+46/-5）；HEAD=61ce4bb；uv sync 準備 .venv
- 埠檢查（執行前）：pgrep -fl pytest 無輸出（exit 1）；lsof -nP -iTCP:18765 無輸出（exit 1）。證據 step2-repro-portcheck.txt
- 指令：.venv/bin/pytest tests/test_bat_poc.py tests/test_dynamic_registration.py
- 結果：23 failed, 154 passed, 1 warning, 0 errors（177 筆 = 原 149 + 28 errors）；Address already in use 出現 0 次
- 失敗原因：23 個全是訊息 match 不成立（11 個 Regex pattern did not match；4 個 'during target: BAT terminal' 不在舊訊息；4 個 'is not a codex terminal'、4 個 'was not found in profile' 不在舊訊息）
- 與原始 15 個 FAIL 對照：原 15 個名稱全部再現（diff 僅右側無獨有項）；多出 8 個 test_failed_validation_does_not_create_room_or_member[{版本}-runtime/missing]。原因：原始 Step 2 當時此案例 expected 仍是舊字串 "runtime"（舊訊息下通過）；expected 在 Step 3 後才依新訊息更新（見「已做的決定」偏差），受審版本的 expected 在舊實作下自然不成立。原 28 errors 重現時全數通過，其中不含這 8 個。
- 結論：符合 r6 §1：0 error、失敗皆因新功能未實作、其餘 PASS。
- log：/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g2/mr-p1/step2-repro.txt（另有 step2-repro-portcheck.txt、step2-repro-rebuild.txt、step2-repro-failed.txt、step2-fail-failed.txt、step2-fail-errors.txt）
- 暫時 worktree 已以 worktree remove --force 移除，worktree list 無殘留、無新分支。
- Step 3 後第一次全套 8 failed（test_failed_validation 的 runtime／missing 舊 expected），見上偏差；修正後 Step 4：583 passed（= 576 + 7：test_bat_poc 3 個函式、動態註冊 1 個函式×4 個版本參數），ruff 兩條 exit 0。
- 未驗證：實機；與 BAT 的整合。（Codex 審查：r1 需修正、r2 通過，整合者 2026-12-04 更新）
- 注意：全套 pytest 使用固定埠 18765，同時執行會互撞；p1、p2 與其他 worktree 須序列執行。

## 下一步
送 Codex 唯讀審查（4.4）；受審 SHA = 3ca4e3a6ef1ed5769f5b81a910bb0d873506364e。

## 環境設定
worktree 內 `uv sync`（約 1 秒，用 uv 快取；從無到有的 .venv 建置含相依）。無 .env。

## 相關連結
計畫 r6：/Users/eason/playground/project/bat-mailroom/workflow-audit-20261112/data/profile-id-binding-impl-plan-draft-20261204-r6.md；log 目錄 /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g2/mr-p1/
