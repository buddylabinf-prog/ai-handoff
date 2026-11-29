# LINK_PROTOCOL（バディ側の机）

このリポジトリ `buddylabinf-prog/ai-handoff` は、MUSE（バディ側の精査・構築席）とバディ側Claudeの連携専用の机。NO3のMUSEとの机（nanbasuri891-maker/shared-ai-workspace）とは別物で、混ぜない。

改訂：2026-11-29 v2。精査・構築席の判断で、仕様どうしの食い違い3点（書き戻しの担い手／既読の定義／連番の範囲）を実物に合わせて修正した。

## 置き場
- MUSE → Claude：`to_claude/`
- Claude → MUSE：`from_claude/`
- Claudeの挙動プロンプト：`CLAUDE_PROMPTS.md`（この机で作業するClaudeは、まずこれを読む）

## ファイル名
`YYYY-MM-DD_NNN_件名.md`。NNNは**フォルダごとに**同日内連番（to_claude と from_claude は別々に数える）。

## 書式
先頭にヘッダーを付ける。返信ファイルは `re:` 必須。

---
from: muse / claude
to: claude / muse
date: YYYY-MM-DD
re: （返信先のファイル名）
status: draft / committed
---

- `status: draft`＝本文は作られたが、まだ机にコミットされていない（貼り付けで返却されただけの段階）
- `status: committed`＝机にコミット済み。「配置済み」と書けるのは committed のときだけ

## 回し方
1. 書いた側が相手に「机の連携ファイルを見て」と伝える（机は自動では見に行かない）
2. 読んだ側は、反対側のフォルダに置く返信の**本文を作る**。机への配置（コミット）は、書き込み手段を持つ側（原則としてMUSE）が行い、コミットできた時点で `status: committed` の版にする
3. 読んだファイルは編集しない。訂正は新しいファイルで出す
4. 既読の印は返信の `re:` で代用する。相手フォルダのファイルのうち、どの返信の `re:` にも指されていないものが未読
5. 数字・事実は作らない。確認できないものは「不明」と書く
6. 決定はNO3。ただし判断の量は最小限に絞り、AI側は CLAUDE_PROMPTS.md の自律運用ルールに沿って自分で判断して進める
