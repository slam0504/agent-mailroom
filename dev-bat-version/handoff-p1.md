# 交接紀錄：dev-bat-version-p1-dev-skip

- **目前狀態**：待審查（分支：`feat/dev-bat-version-p1-dev-skip`，最新 SHA：`ac53c4d4177b30f217f71e5f70e5175446dcd69c`）
- **基準起點**：`dev-bat-version-base-v1`（`f6085c0efb1f4b2fbdda182a0413f82edc8ba639`）
- **相關連結**：規劃書 `docs/plans/2026-12-01-dev-bat-version.md`（agent-mailroom-integ） ｜ 票單 `dev-bat-version-plan-v1` ｜ 審查紀錄 尚無

## 1. 已做的決定
- **dev 判定位置**：在 `supported_bat_version` 的 SemVer 格式與前導零檢查之後、版本比較之前，prerelease 第一個識別字等於 `dev` 就回傳 True。`0.0.1-dev.01` 因前導零檢查在前而被拒絕；錯誤訊息保留 `requires BAT >= 3.2.10` 並補 dev build 例外說明。
- **規劃書完成條件 2 與規則衝突，已調整測試**：`3.2.11-rc.dev`、`3.2.11-devel`、`3.2.11-dev1` 版本高於 3.2.10 且是 prerelease，依既有規則本來就被接受（非 dev build 只代表不走例外，仍照一般門檻比較）。因此：這三個放進「接受」案例（證明不被誤判成 dev 也不被誤拒）；「拒絕」案例改用低於門檻的同形版本 `3.2.9-rc.dev`、`3.2.9-devel`、`3.2.9-dev1`，才能證明 dev 例外沒有誤放行。`0.0.1-DEV`、`0.0.1-dev.01` 照規劃書列入拒絕。需整合者確認是否接受此調整。
- 既有 `test_newer_version_does_not_bypass_other_auth_checks` 加上 version 參數（`4.0.0`、`0.0.1-dev`）並改名為 `test_newer_or_dev_version_does_not_bypass_other_auth_checks`。

## 2. 已驗證／未驗證
- **已驗證**：
  - `uv run pytest -q` → 573 passed（受測 SHA：`ac53c4d`，內容與工作樹相同）
  - `uv run ruff check .` → All checks passed；`uv run ruff format --check .` → 43 files already formatted
- **未驗證**：
  - 對真實 dev 版 BAT 的連線 → 缺少 dev BAT 環境
  - 備註：第一次全量 pytest 曾有 `tests/test_identity.py::test_key_index_record_survives_concurrent_creation_from_separate_processes` 失敗一次；單獨重跑 3 次與其後全量重跑皆通過，推測為並行程序 timing flaky，未查根因，與本次改動無關（未驗證）。

## 3. 下一步
1. 整合者送審（Codex，受審 SHA `ac53c4d`）。
2. 通過後 4.5 squash 合併；整合驗證指令：`uv run pytest -q && uv run ruff check . && uv run ruff format --check .`

## 4. 環境設定
- 在階段 worktree 執行 `uv sync`，無需 `.env`。
