# mailroom-profile-source G3 整合紀錄（4.5＋4.6，2026-12-04）

- 核准：使用者 2026-12-04 核定 G3（範圍：兩 topic 階段 squash、整合驗證、建立並推送 chore(verify)；完成後停下送審）。
- 開工核對：`origin/feat/mailroom-profile-source`＝base `61ce4bb`；p1 遠端頂端＝`3ca4e3a`（review-p1-r2 通過）、p2＝`e90fb15`（review-p2-r1 通過）；`main`／`origin/main`＝`7835bac`；整合 worktree 乾淨；p1、p2 改動檔案無重疊。
- 環境準備：`uv sync` 約 1 秒（evidence/g3/mr-env-prep.log）。pytest 依核定序列執行：先 p1 後 p2，期間不與其他 worktree 或 cargo 同時執行；每次執行前確認埠 18765 無人監聽（port-before.txt）。
- 執行方式：每階段一支腳本（evidence/g3/scripts/mr-p<N>.sh）一次呼叫完成 4.5 步驟 1–2 與 4.6 步驟 1–2；`<驗證指令>`＝`mr_verify`：埠檢查 → `.venv/bin/pytest` → `ruff check` → `ruff format --check`，全部 exit 0 後核對 passed 數與無 failed／error。

| 階段 | squash（受測 SHA） | Reviewed-SHA | chore(verify) | pytest | ruff |
|---|---|---|---|---|---|
| p1 | `be76c7688c249b094e07dfa073f12f5566c4238e` | `3ca4e3a` | `46322db01fba454c4aaf68738e5658a57513d811` | 583 passed, 1 warning（576＋7） | check／format 通過 |
| p2 | `0c06f8386e33ae888de343036681bb0b14306d7b` | `e90fb15` | `d9aa33f529aece9a78ec09ecaf7a8edf34e6876c` | 586 passed, 1 warning（576＋7＋3） | check／format 通過 |

- 事後讀回：本機、`origin/feat/mailroom-profile-source`、`ls-remote` 皆為 `d9aa33f`；兩個 chore(verify) 相對父 commit 0 個檔案變更、tree 相同；trailer 解析正確；相對 base 9 個檔案 +118／−24。
- 未驗證：實機驗收（G5）、與 BAT 的實際整合、HTTP API 端到端相容性。
- 證據：evidence/g3/。
