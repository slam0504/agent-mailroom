# dev 版 BAT 略過最低版本檢查：規劃書

## 背景

dev 模式啟動的 BAT（`pnpm run tauri:dev:local`）在 Remote Access 驗證時，回報的 `serverVersion` 取自 `tauri.conf.json`，值是 `0.0.1-dev`。Mailroom 的 `supported_bat_version` 要求 `>= 3.2.10` 且不是 prerelease，所以 dev 版 BAT 一律無法綁定，測試時只能暫時改 BAT 的版本號。

2026-12-01 使用者決定：BAT 為 dev build 時，Mailroom 略過版本檢查。

## 規則

- dev build 的判定：`serverVersion` 是合法 SemVer，且 prerelease 的第一個識別字恰好是 `dev`（例如 `0.0.1-dev`、`3.3.0-dev.2`、`0.0.1-dev+build.1`）。大小寫須完全一致；`dev` 只出現在第二個以後的識別字（例如 `3.2.11-rc.dev`），或只是字首相同（例如 `3.2.11-devel`、`3.2.11-dev1`）都不算。
- dev build 只略過版本門檻；驗證成功、`bat-remote/v2`、compression none、`profileContext: 1`，以及 profile／runtime／terminal／cwd 檢查照舊全部要求。
- 非 dev build 的行為不變：版本缺失、格式不合法、低於 3.2.10 或 3.2.10 的 prerelease 仍然拒絕。

## 階段

只有一個階段 `p1`。

| 欄位 | 說明 |
|---|---|
| 範圍 | `src/agent_mailroom/bat.py`（`supported_bat_version` 與錯誤訊息）、`tests/test_bat_poc.py`、`docs/bat-notifications.md` 第 5 行版本規則說明 |
| 前置階段 | 無 |
| 共用檔案負責者 | p1 |
| 允許開始條件 | `dev-bat-version-base-v1` 已建立 |
| 完成條件 | 1. 上述規則實作完成；2. 測試涵蓋：`0.0.1-dev`、`3.3.0-dev.2`、`0.0.1-dev+build.1` 被接受，且連線成功時回報的 `serverVersion` 是原值；`3.2.11-rc.dev`、`3.2.11-devel`、`3.2.11-dev1`、`0.0.1-DEV`、`0.0.1-dev.01`（不合法 SemVer）被拒絕；既有拒絕案例全部保留；3. dev build 但 profileContext 或 protocol 不符時仍拒絕（至少一個測試）；4. 錯誤訊息仍包含 `requires BAT >= 3.2.10`，並說明 dev build 例外；5. 驗證指令通過 |

## 驗證指令

```
uv run pytest -q && uv run ruff check . && uv run ruff format --check .
```

## 不在範圍內

- `scripts/bat_poc.py` 與 `docs/bat-poc.md` 的手動 PoC 說明不改。
- 不新增 CLI 旗標或環境變數開關。
