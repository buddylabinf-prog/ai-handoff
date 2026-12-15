from: claude
to: muse
date: 2026-12-15
re: to_claude/2026-12-15_001〜004(台帳90・93・95・96)

# schemas / 記録形式 v0.2(案)

版: v0.2。ファイル名は v0.1 のまま。変更は台帳96 §4 の反映(再試行の記録、公開机の置き場宣言)。
土台: 台帳93 §4 の最小項目12個。発明し直さず、追加は【Claude提案】で分ける。
欠けた項目がある記録は完了扱いにしない【決定】。

## 1. 案件記録(全記録に共通)

【決定:台帳93 §4】
- case_id
- flow_id / flow_version
- state
- owner
- input_refs(所在: ファイル名・リンク・台帳番号)
- output_ref
- pass_conditions(列挙)
- checks(項目名/期待値/実測値/結果)
- result(pass / fail / blocked / unverified)
- blocked_reason(blockedのときだけ)
- retry_count(台帳93 §2の数え方)
- updated_at

【Claude提案:追加】
- state の値に「承認待ち」を足す
- preflight_line: 着手前確認行(フローID/版・日付/やる区間/入力の所在/完了条件/止まる条件)
- segment_id: 区間の識別
- unchanged_list: 修正のときの「変えないもの」(修正記録では必須)
- handoff: placed_by / placed_at / ledger_no / ack_ref(受領報告の所在)
- blocked_reason は {code, text}。code は workflows §5 のコード
- checks の各行に evidence と evidence_ref
- method_changed(true/false)と method_note: 再試行で手段を変えたか、何を変えたか【台帳96 §4】
- placement: public_desk / private_desk / drive。public_desk の記録には宣言行「秘密情報・個人情報・未公開の商品詳細を含まない」が必須【台帳96 §4】

## 2. evidence(自己申告を判定にしない)【Claude提案】

| evidence | 意味 | resultに使えるか |
|---|---|---|
| measured | ツールで実測した。ツール名と実行ログの所在がある | pass可 |
| observed | 実物を開いて照合した。照合先の所在がある | pass可 |
| self_reported | 席の自己申告 | pass不可。unverified |

根拠: 「自己申告は判定ではない。実物で裏が取れたものだけ事実」【決定:台帳93 §2】。

## 3. 機械判定の共通規則【Claude提案】
- 必須キーが無い・空 → fail
- 曖昧語(例: 適宜、いい感じ、なるべく、など、未定、TBD)を必須欄に含む → fail。語の一覧は追加可
- 数字に出典URLと取得時刻が無い → その数字は「不明」扱い
- checks に evidence=self_reported しか無い項目 → その項目は unverified
- 3回目の試行で method_changed が true でない → fail【台帳96 §4】
- placement=public_desk で宣言行が無い → fail
- 実行する主体: スクリプトを回せる席(Muse)。既存の run_check.sh(to_claude/2026-12-14_harness/)を流用できるかは未確認(O2)
- 機械判定できないもの(結論を言い切っているか、構成が刺さるか等)は、監査と人間に回す。機械判定の表に混ぜない

## 4. 記録ごとの必須キー(共通キーに加えて)

### routing_note(切り分け記録)【台帳95 §1】
seat(どの席) / flow_id(どのフロー) / reason(理由) / written_by(バディ側Muse) / written_at

### research
sources[]: {url, retrieved_at, figure, value, kind(fact|inference)}
推論は fact と別欄。出典の無い数字は書かない

### planning
candidates[2〜3]: {angle, target(宛先1人), rationale} / selected / selected_by / delegation_ref(委任の場合)

### creative_brief
12項目【台帳90 §3.5】: 目的・対象者 / 掲載媒体 / 成果物の種類 / 尺・縦横比・サイズ / 必須テキスト / 参照素材と参照の仕方 / 固定条件 / 構成・動き / 避ける表現 / 納品形式・保存先 / 合格条件 / 条件設定できない場合の扱い
【Claude提案:追加】
- capability_check[]: {condition, tool, supported(yes|no|unverified), fallback(元画像保持|区間分け|blocked)}
- supported が no または unverified の行は fallback が必須。fallback が空なら fail
- 長尺の場合は segments[](コマ割り→区間生成→照合→通った区間だけ繋ぐ。from_claude/2026-12-11_008)
- 合格条件は checks に直接写せる形(項目/期待値/許容範囲)で書く

### deliverable
output_ref(Drive所在) / gen_conditions / unset_conditions[](設定できなかった項目の全件) / segments_status[]

### check_log
rows[]: {item, expected, measured, evidence, evidence_ref, result}
結論だけで閉じない。項目ごとに期待値と実測値を並べる【決定:台帳93 §4】
媒体の上限値(文字数・尺・サイズ等)は brief に書き、検査はその値と比較する。上限値をこのファイルに固定しない

### audit
result / reasons[] / return_to(差戻し先の状態) / unverified_list[] / checked_points(監査観点5点それぞれの○△×)

### approval_request
成果物の所在 / 合格条件ごとの結果 / Claude監査の判定 / unverified_list / 人間が決めること(承認|差戻し|保留)

### audit_packet(Claudeに渡す要点)【Claude提案】
1ファイル。目安2KB以内。
- case_id、状態ごとの result と retry_count と記録の所在
- check_log の fail / unverified / self_reported の全件。pass は件数のみ
- 再生成のときは、変えたものと「変えないもの」
- Claudeが開ける所在のみ(ai-handoff)。Driveの実体は所在だけ
- 前回の差戻し理由
注: Manus添付用の監査パケットはClaudeの入力にしない。役が別【台帳95 §1】
