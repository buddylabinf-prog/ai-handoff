#!/usr/bin/env bash
set -u
JOB_DIR="$(cd "$1" && pwd)"
OUT="${2:-本文.md}"
KILO="$HOME/workspace/agent-test/tools/node_modules/.bin/kilo"
LOG="$JOB_DIR/run.log"
EXEC_LOG="$JOB_DIR/実行ログ.txt"
SKILL="$JOB_DIR/.kilo/skills/sns-x-writer/SKILL.md"
CHECK="$JOB_DIR/.kilo/skills/sns-x-writer/scripts/x_check.py"
{
echo "日時: $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "コマンド: $0 $JOB_DIR $OUT"
if [ ! -f "$SKILL" ]; then echo "NG: SKILL.md が無い: $SKILL"; echo "終了コード: 2"; exit 2; fi
if [ ! -f "$CHECK" ]; then echo "NG: x_check.py が無い: $CHECK"; echo "終了コード: 2"; exit 2; fi
if [ ! -x "$KILO" ]; then echo "NG: kilo が見つからない"; echo "終了コード: 2"; exit 2; fi
if [ ! -f "$JOB_DIR/INSTRUCTION.md" ]; then echo "NG: INSTRUCTION.md が無い"; echo "終了コード: 2"; exit 2; fi
for q in 出口 宛先 合格 型と除外 書く範囲 人間が先に決める 止める条件; do
  grep -q "$q" "$JOB_DIR/INSTRUCTION.md" || { echo "NG: 7問ゲート欠け: $q"; echo "終了コード: 2"; exit 2; }
done
snapshot() { (cd "$JOB_DIR" && find . -type f ! -name run.log ! -name 実行ログ.txt -exec sha256sum {} + | sort -k2); }
BEFORE="$(snapshot)"
START=$(date +%s)
cd "$JOB_DIR" && timeout 900 "$KILO" run --model kilo/kilo-auto/free --auto "このフォルダの INSTRUCTION.md を読んで、.kilo/skills/sns-x-writer/SKILL.md を読み込んで sns-x-writer を使ってください。確認なしで最後まで実行してください。本文.md と 確認結果.md の2ファイルだけを作成してください。他のファイルは作らない・直さない。" > "$LOG" 2>&1
RC=$?
END=$(date +%s)
AFTER="$(snapshot)"
echo "kilo exit=$RC elapsed=$((END-START))s"
echo "--- run.log 全文 ---"
cat "$LOG"
echo "--- 変化したファイル ---"
diff <(echo "$BEFORE") <(echo "$AFTER") | grep '^[<>]' || echo "(変化なし)"
OUT_OF_SCOPE=$(diff <(echo "$BEFORE") <(echo "$AFTER") | grep '^[<>]' | grep -v -e '\./本文.md' -e '\./確認結果.md' | wc -l)
echo "範囲外書き込み候補行数: $OUT_OF_SCOPE"
for f in 本文.md 確認結果.md; do [ -f "$JOB_DIR/$f" ] && echo "出力あり: $f ($(wc -c < "$JOB_DIR/$f") bytes)" || echo "出力なし: $f"; done
echo "--- x_check.py 検査 ---"
if [ -f "$JOB_DIR/本文.md" ]; then python3 "$CHECK" "$JOB_DIR/本文.md" 2>&1; CHECK_RC=$?; else echo "本文.md が無い"; CHECK_RC=1; fi
echo "x_check 終了コード: $CHECK_RC"
FINAL=0
[ "$RC" -ne 0 ] && FINAL=$RC
[ "$CHECK_RC" -ne 0 ] && FINAL=$CHECK_RC
[ ! -f "$JOB_DIR/本文.md" ] && FINAL=1
[ ! -f "$JOB_DIR/確認結果.md" ] && FINAL=1
echo "終了コード: $FINAL"
exit $FINAL
} 2>&1 | tee "$EXEC_LOG"
exit ${PIPESTATUS[0]}
