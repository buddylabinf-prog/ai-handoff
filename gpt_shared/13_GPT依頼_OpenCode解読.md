# GPT依頼：OpenCodeの解読

OpenCode（https://opencode.ai / https://github.com/anomalyco/opencode）を解読してください。

## 背景
- うちはagency-agentsの役割ファイルとフロー表で事業部編成を組んでいるが、担当エージェントが実働する実行系が無い
- Claude CodeやCodexは有料。無料の実行エージェントとしてOpenCodeを試した
- 実測：インストール成功（v2.5.1）。無料モデル2つ（GLM系・DeepSeek V4.1 Flash Free）は90〜120秒応答なし、ファイル作成されず

## 解読してほしいこと
1. OpenCodeとは何か（何ができるか、できないか）
2. 無料モデルの応答が返らない原因として考えられること
3. 役割ファイルとフロー表を橋渡し仕様として、OpenCodeに実行を渡す形が成立するか
4. 成立させるために必要なもの（有料モデル接続、権限設定、その他）
5. Claude Code・Codexとの違いを、一般の人が「AI使ってるけどやりたいことできない」になる原因の観点で
