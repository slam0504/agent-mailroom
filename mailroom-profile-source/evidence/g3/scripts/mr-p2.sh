#!/bin/bash
# G3 mailroom-profile-source-p2：草案 4.5 步驟 1–2 接 4.6 步驟 1–2，同一次呼叫執行
source /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/scripts/bat-verify.sh; source /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/scripts/mr-verify.sh
cd /Users/eason/playground/project/agent-mailroom-pse-integ || exit 1
LOG=/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/mailroom-profile-source-p2
mkdir -p "$LOG"
MSG="$(git rev-parse --git-dir)/wf-commit-msg.txt"
cp /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/scripts/msg-mailroom-profile-source-p2.txt "$MSG" || exit 1

unset MERGED_SHA
git fetch origin
REVIEWED=e90fb1598afee910066c2f4989007c56022cc84c
STAGE=origin/feat/mailroom-profile-source-p2-env-instructions

# 4.5-1 閱讀完整歷程
git log --reverse origin/feat/mailroom-profile-source.."$REVIEWED"

# skill §6-2 訊息檔 trailer 核對
test -n "$REVIEWED" \
  && T=$(git interpret-trailers --parse "$MSG") \
  && test "$(printf '%s\n' "$T" | grep '^Phase:')" = 'Phase: mailroom-profile-source-p2' \
  && test "$(printf '%s\n' "$T" | grep '^Reviewed-SHA:')" = "Reviewed-SHA: $REVIEWED" \
  && test "$(printf '%s\n' "$T" | grep '^Refs:')" = 'Refs: mailroom-profile-source-plan-v1' \
  || { echo "STOP: 訊息檔 trailer 核對失敗"; exit 1; }

# 4.5-2
test "$(git rev-parse "$STAGE")" = "$REVIEWED" \
  && test -z "$(git status --porcelain)" \
  && git merge --squash "$REVIEWED" \
  && git commit -F "$MSG" \
  && MERGED_SHA=$(git rev-parse HEAD)
rm -f "$MSG"
echo "MERGED_SHA=${MERGED_SHA:-<unset>}"

# 4.6-1
unset VERIFY_SHA
test -n "${MERGED_SHA:-}" \
  && test "$(git rev-parse HEAD)" = "$MERGED_SHA" \
  && test -z "$(git status --porcelain)" \
  && VERIFY_SHA=$(git rev-parse HEAD) \
  && echo "OK：受測版本 $VERIFY_SHA"

# 4.6-2（驗證結果行由驗證函式產出的 summary 組成）
test -n "${VERIFY_SHA:-}" \
  && mr_verify "$LOG" 586 \
  && test "$(git rev-parse HEAD)" = "$VERIFY_SHA" \
  && git diff --quiet HEAD \
  && git commit --only --allow-empty \
       -m "chore(verify): mailroom-profile-source-p2 整合驗證通過" \
       -m "驗證結果：$(cat /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/scripts/verify-head-mailroom-profile-source-p2.txt)$(awk 'BEGIN{ORS="；"}1' "$LOG/summary.txt")log：/Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/mailroom-profile-source-p2/。$(cat /Users/eason/playground/project/bat-mailroom/.scratch/profile-id-r5/g3/scripts/verify-tail.txt)" \
       --trailer "Validated-SHA: $VERIFY_SHA" \
       --trailer "Refs: mailroom-profile-source-plan-v1" \
       --trailer "Phase: mailroom-profile-source-p2" \
  && test "$(git rev-parse 'HEAD^{tree}')" = "$(git rev-parse "$VERIFY_SHA^{tree}")" \
  && git push origin feat/mailroom-profile-source \
  && echo "G3-STAGE-DONE mailroom-profile-source-p2 merged=$MERGED_SHA verify=$(git rev-parse HEAD)"
rc=$?
echo "exit=$rc"; exit $rc
