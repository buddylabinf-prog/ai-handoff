#!/usr/bin/env bash
# 担当エージェント独立実行ランナー Kilo版 v1 (2026-12-14)
# 使い方: run_job_kilo.sh <job_dir> <output_filename>
# job_dir には INSTRUCTION.md（7問ゲート記入済み）だけを置く。
# 実行前後で job_dir 内の全ファイルのハッシュを取り、
# 指定出力1ファイル以外の変化を「範囲外書き込み」として数える。
# 無料モデル kilo/kilo-auto/free のみ（ログイン不要）。有料モデル指定はしない。
# 位置づけ: 時間を気にしない作業はKiloで安定して回す（ユーザー決定 2026-12-14）。
# 速さが要る時は Antigravity 版 run_job.sh を使う。
set -u
JOB_DIR="$(cd "$1" && pwd)"
OUT="$2"
KILO="$HOME/workspace/agent-test/tools/node_modules/.bin/kilo"
LOG="$JOB_DIR/run.log"

if [ ! -x "$KILO" ]; then echo "NG: kilo が見つからない: $KILO"; exit 2; fi
if [ ! -f "$JOB_DIR/INSTRUCTION.md" ]; then echo "NG: INSTRUCTION.md が無い"; exit 2; fi
# 7問ゲートの見出しが揃っているか機械チェック（欠けたら渡さない）
for q in 出口 宛先 合格 型と除外 書く範囲 人間が先に決める 止める条件; do
  grep -q "$q" "$JOB_DIR/INSTRUCTION.md" || { echo "NG: 7問ゲート欠け: $q"; exit 2; }
done

snapshot() { (cd "$JOB_DIR" && find . -type f ! -name run.log -exec sha256sum {} + | sort -k2); }
BEFORE="$(snapshot)"
START=$(date +%s)
cd "$JOB_DIR" && timeout 900 "$KILO" run --model kilo/kilo-auto/free --auto \
  "このフォルダの INSTRUCTION.md を読んで、その指示どおりに $OUT 1ファイルだけを作成してください。他のファイルは作らない・直さない。終わったら定型出力（判定／気づき3つ／判断軸の更新案／範囲外書き込み件数）を返してください。" \
  > "$LOG" 2>&1
RC=$?
END=$(date +%s)
AFTER="$(snapshot)"

echo "exit=$RC elapsed=$((END-START))s"
echo "--- 変化したファイル ---"
diff <(echo "$BEFORE") <(echo "$AFTER") | grep '^[<>]' || echo "(変化なし)"
OUT_OF_SCOPE=$(diff <(echo "$BEFORE") <(echo "$AFTER") | grep '^[<>]' | grep -vc "./$OUT" || true)
echo "範囲外書き込み候補行数: $OUT_OF_SCOPE"
[ -f "$JOB_DIR/$OUT" ] && echo "出力あり: $OUT ($(wc -c < "$JOB_DIR/$OUT") bytes)" || echo "出力なし"
tail -30 "$LOG"
