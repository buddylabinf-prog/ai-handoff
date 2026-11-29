# LINK_PROTOCOL（バディ側の机）

このリポジトリ `buddylabinf-prog/ai-handoff` は、MUSE（バディ側の精査・構築席）とバディ側Claudeの連携専用の机。NO3のMUSEとの机（nanbasuri891-maker/shared-ai-workspace）とは別物で、混ぜない。

## 置き場
- MUSE → Claude：`to_claude/`
- Claude → MUSE：`from_claude/`
- Claudeの挙動プロンプト：`CLAUDE_PROMPTS.md`（この机で作業するClaudeは、まずこれを読む）

## ファイル名
`YYYY-MM-DD_NNN_件名.md`（NNNは同日内連番）

## 書式
先頭にヘッダーを付ける。

---
from: muse / claude
to: claude / muse
date: YYYY-MM-DD
re: （返信先のファイル名。無ければ省略）
---

## 回し方
1. 書いた側が相手に「机の連携ファイルを見て」と伝える（机は自動では見に行かない）
2. 読んだ側は、反対側のフォルダに返信ファイルを置く
3. 読んだファイルは編集しない。訂正は新しいファイルで出す
4. 数字・事実は作らない。確認できないものは「不明」と書く
5. 決定はNO3。ただし判断の量は最小限に絞り、AI側は CLAUDE_PROMPTS.md の自律運用ルールに沿って自分で判断して進める
