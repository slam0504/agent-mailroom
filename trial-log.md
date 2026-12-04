# 試跑紀錄

## 2026-12-01 dev-bat-version
- 整合者／4.1：主 checkout（`agent-mailroom`，`main`）的 `.venv` 正被日常 Mailroom 服務與 MCP bridge 使用，切換分支會改變新啟動 bridge 載入的程式，所以另開整合 worktree `../agent-mailroom-integ`，主 checkout 維持 `main`。
- 階段執行者／4.1 規劃書：規劃書完成條件 2 要求拒絕 `3.2.11-rc.dev` 等版本，但這些本就高於門檻、依既有規則應接受；規劃書寫錯。執行者改以 `3.2.9-*` 驗證拒絕、`3.2.11-*` 驗證接受並回報，整合者接受，送審時一併告知審查者。
- 審查者／4.4：`codex exec -s read-only` 下 `uv run pytest` 無法建立 uv 快取鎖，全量測試未能在審查端重現；審查者改以既有 venv 跑相關 45 例（`-s` 避開輸出擷取暫存檔）。全量測試由 4.6 整合驗證補上。
- 環境準備（8.1）：p1 worktree `uv sync` 約 1.7 秒。
- 整合者／4.6：squash `6861b11`，4.6 整合驗證通過（573 passed），`chore(verify)` `5bbc84f` 已推送。
- 整合者／4.7 步驟 1：`origin/main` 仍是 `0420517`，併入無變化；驗證失敗 1 項 `tests/test_identity.py::test_key_index_record_survives_concurrent_creation_from_separate_processes`（`sqlite3.OperationalError: database is locked`），未建立驗證紀錄、未推送。分支上完整執行 5 次失敗 3 次（含執行者 1 次）；單獨跑 test_identity.py 5 次全過；main 上完整執行 3 次全過。p1 未改 identity 相關程式，因果未定。停止，交使用者決定。
- 機器未設定 git user.email，本 topic 的 commit 作者是自動推得的 `eason@cengyichengdeMacBook-Pro.local`。
- 整合者／4.7 診斷：只跑 `test_bat_poc.py`＋`test_identity.py` 各 6 次，分支失敗 2 次、main（`0420517`）也失敗 2 次，都是同一個 identity 並行測試。main 亦可重現，本次未修改 identity 程式，原因待查；先前 main 完整執行 3 次全過，當時未重現該失敗。
- 使用者核定（選項 1）：重跑一次完整 4.7 驗證，不核准合併或推送 main；identity 並行初始化問題另開 topic（測試直接執行正式 `KeyIndex.record()`，視為可能影響實際並行操作的既有缺陷，原因待查）。
- 整合者／4.7 步驟 1 重跑：`origin/main` 仍是 `0420517`，併入無變化，受測 `5bbc84f`；`uv run pytest -q` 573 passed、ruff check、ruff format --check 單次執行全過（未重跑、未跳過、未 xfail）。驗證紀錄 `3a21a00` 已推送，訊息保留先前失敗與既有不穩定說明。
- 整合者／4.7 步驟 2：合併前核對通過（`FINAL=3a21a00`、`Main-Base=0420517` 等於 `origin/main`；本機 main 無額外 commit）。步驟 3 待使用者確認。
- 作者設定：全域已設 `eason_tseng`；先前 commit 作者保持原樣，不改寫歷史。
- 整合者／4.7 步驟 3：使用者核准後，在同一次指令中重做步驟 2（另核對整合分支頂端仍為 `3a21a00`），再以 `--no-ff` 合併並推送 main。合併 commit `4775008`，父提交 `0420517`、`3a21a00`，讀回 `origin/main` 相符。分支清理與真實 dev BAT 連線驗收不在本次核准範圍。
- 措辭更正：依審查意見，第 11 行「與 p1 無關」改為「main 亦可重現，本次未修改 identity 程式，原因待查」。

## 2026-12-02 key-index-init-lock
- 整合者／4.1、4.3：`../agent-mailroom-integ` 與 `../agent-mailroom-p1` 仍被 dev-bat-version 佔用（4.8 清理未核准），本 topic 改用 `../agent-mailroom-kil-integ` 與 `../agent-mailroom-kil-p1`。主 checkout 維持 `main`（日常服務使用中）。
- 整合者／4.1：`git worktree add -b feat/key-index-init-lock ... origin/main` 會自動把 upstream 設成 `origin/main`；隨後已 `--unset-upstream`，推送時改用 `-u origin feat/key-index-init-lock`。
- 環境準備（8.1）：p1 worktree `uv sync` 約 0.75 秒（有 uv cache）。完整 pytest 約 156 秒，超過 Bash 工具預設 120 秒逾時，執行者改背景執行。
- 整合者／4.4：p1 首版註解與 commit 訊息措辭超出證據（使用者核定需限縮）；註解由原執行者以 SendMessage 小修正（ec06c21），commit 訊息由 r1 審查指出、新 subagent 以空 commit 更正（0e99924）。
- 審查者／4.4：r1 在唯讀沙箱下 pytest 因無暫存目錄中止，改跑 ruff、AST 比對；r2 here-document 被沙箱擋下，改用 `python3 -B -c`。git 回報無法建立 `/tmp/xcrun_db-*` 快取，不影響核對。全量測試由 4.6 補上。
- 審查者／4.4：反向驗證（移除鎖時新測試失敗）只有執行者描述，沒有獨立保存輸出；200 輪輸出未記錄 SHA，版本歸屬依交接紀錄。
- 整合者／4.5–4.6：squash `9706f5b`，`uv run pytest -q` 576 passed、ruff check／format 通過，驗證紀錄 `524924a` 已推送。
- 整合者／4.7 步驟 1–2：`origin/main` 仍為 `4775008`，併入無變化；576 passed、ruff 通過，驗證紀錄 `c0aed63`（Main-Base `4775008`）已推送；步驟 2 核對通過。步驟 3 待使用者核定。
- 整合者：在整合分支頂端 `c0aed63` 重跑 200 輪 8 程序重現（輸出記錄 HEAD），0 失敗、0 例外、0 查回失敗（evidence/repro-integ.txt）。第一次執行少帶 runs 目錄參數而 IndexError，補參數後重跑。
- 整合者／4.7 步驟 3：使用者核准後，在同一次指令中重做步驟 2 核對，再以 `--no-ff` 合併並推送 main。合併 commit `7835baca4e2c259b8e7fbb8fe957221d28b7edad`，第一父 `4775008f585365e34a493886e63091a6f09c835c`、第二父 `c0aed639103bb05cd65811c209fad4235a1711aa`。讀回：本機 main、`origin/main`、`git ls-remote` 遠端 main 均為 `7835baca`，主 checkout 工作樹乾淨；合併結果與 `c0aed63` 檔案樹相同；相對 `4775008` 為 3 個檔案、+193／−21，`git diff --check` 通過。「同一次指令執行、整段回傳 0、暫存腳本已刪除」為整合者執行回報，Git 狀態支持合併結果，但無法重建當時的指令執行過程。
- 使用者核定（4.7 步驟 3 讀回）：合併與推送通過，流程尚未收尾。合併後未重跑測試，依據為檔案樹與受測版本 `c0aed63` 相同；採用的驗證結果仍是 4.7 步驟 1 的 576 passed、ruff check／format 通過。4.8 分支與 worktree 清理本次不核准，維持現狀。仍未驗證：反向驗證（移除鎖時新測試失敗）無獨立保存輸出、bridge 實際逾時回報、真實 dev BAT 連線、非 POSIX 平台行為；不視為完成使用者驗收。
- 整合者／4.8（2026-12-02，使用者指示「接手 4.8 清理」）：在 `../agent-mailroom-kil-integ` 以草案 4.8 指令區塊同一次執行（`<repo>-p1` 換成實際路徑 `../agent-mailroom-kil-p1`），回傳 0。`Reviewed-SHA` 取自 squash `9706f5b` 為 `0e99924817bc0f7339f2d6580e8f2216be6a17bf`，驗證紀錄 `524924a` 存在，遠端與本機階段分支頂端皆等於它。已刪除遠端與本機 `feat/key-index-init-lock-p1-filelock`、移除 worktree `../agent-mailroom-kil-p1`（僅含 .venv、快取等 ignored 檔）。讀回：`ls-remote` 只剩 `feat/key-index-init-lock`（`c0aed63`）。草案 4.8 只涵蓋階段分支；整合分支 `feat/key-index-init-lock` 與 `../agent-mailroom-kil-integ` 未處理，草案未規定其刪除時機，待使用者決定。dev-bat-version 的分支／worktree 不在本次範圍。

## 2026-12-04 mailroom-profile-source G2（p1、p2）
- 整合者／4.3：依 r6 §6 使用 `../agent-mailroom-pse-integ`、`-pse-p1`、`-pse-p2`（草案預設名稱被其他 topic 佔用）。p1、p2 平行派工。
- 環境準備（8.1）：各 worktree `uv sync` 約 0.4–1 秒（uv cache 命中）。
- 階段執行者／4.3：`tests/conftest.py` 固定測試埠 18765，p1、p2 同時跑 pytest 互相撞埠（`Address already in use`）：p1 Step 0 549 passed／27 errors、Step 2 另有 28 errors；p2 Step 0 兩次 errors。各自等對方閒置後重跑。建議：同 repo 平行階段的 pytest 需序列執行，或日後另案讓測試埠可設定；是否修訂草案或計畫由人決定。
- 審查者／4.4：p1 r1 需修正——Step 2 含無關錯誤（埠衝突）卻沒有依 r6 §1 排除後重跑。新 subagent 以暫時 detached worktree（base src＋受審測試檔）事後重現：23 failed／154 passed／0 error，多出 8 個為 Step 3 後才更新 expected 的參數化案例；交接紀錄明標事後重現。r2 通過（受審 SHA 3ca4e3a 未變）。
- 審查者／4.4：p2 r1 通過（e90fb15）；觀察 Step 2 以篩選只跑 3 案，與 r6「跑整份 tests/test_mcp.py」有程序差異，全套結果已涵蓋。
- 審查者／4.4：唯讀沙箱下 pytest 需 `-s -p no:cacheprovider`；here-document 被擋，改用 `python3 -B -c`。全套 pytest 未由審查者重跑，採交接 log。

## 2026-12-04 mailroom-profile-source G3（整合者）
- 草案小節：4.5、4.6；skill 第 6 節調整 1、2。
- 發生什麼事：同 BAT，每階段一支腳本一次呼叫完成 4.5＋4.6，驗證末端核對 passed 數。依核定，pytest 序列執行並在 BAT cargo 編譯之前跑完，執行前確認埠 18765 無人監聽；兩次 pytest 均無埠衝突。所有核對一次通過。
- 環境準備（8.1）：`uv sync` 約 1 秒；每次全套 pytest 約 2 分 35 秒。
