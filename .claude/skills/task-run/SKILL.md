---
name: task-run
description: タスクのライフサイクル全体を回すオーケストレーター。task-startで計画を立て、各作業項目をサブエージェントで実行し、task-completeでアーカイブするのだ。
user-invokable: true
---

# task-run

タスクのライフサイクル全体を自動で回すオーケストレータースキルなのだ！

## 役割

以下のフロー全体を管理するのだ：

1. **task-start スキル**を呼び出してタスク計画を立てる
2. docs/tasks/active/[number]-[slug].md の作業項目を1つずつ**サブエージェント**で実行（コンテキスト節約）
3. 全項目完了後、**task-complete スキル**を呼び出してアーカイブ

---

## 処理フロー

### ステップ1: タスク計画（task-start）

Skill tool で task-start スキルを呼び出すのだ：

```
Skill("task-start", args="{args}")
```

- **argsにキーワードや概要が渡された場合**: task-start が backlog.md から該当タスクを検索して選択する
- **argsが空または未指定の場合**: task-start が backlog.md の先頭タスクを選択する
- task-start スキルが docs/tasks/active/[number]-[slug].md を作成し、ユーザー承認を取る
- ユーザーが承認したら、ステップ2に進む

### ステップ2: 作業項目の実行（サブエージェント）

docs/tasks/active/[number]-[slug].md を読み取って、未完了の作業項目（`- [ ]` で始まる行）を全て取得するのだ。

各未完了項目について、**Task tool** でサブエージェントを起動して実行するのだ：

```
Task(
  subagent_type="general-purpose",
  description="作業項目の実行: {作業項目名}",
  prompt="""
プロジェクトルート: /Users/eijiosakabe/Projects/popping-shower

以下の作業項目を実行するのだ：
{作業項目の内容}

**タスクファイルのパス**: /Users/eijiosakabe/Projects/popping-shower/docs/tasks/active/[number]-[slug].md

作業が完了したら、必ずタスクファイルのチェックマークを更新するのだ：
- 変更前: `- [ ] {作業項目の内容}`
- 変更後: `- [x] {作業項目の内容}`

また、タスクファイルの「実施内容」セクションに以下の形式で詳細を追記するのだ：
```
## 実施内容

### {今日の日付} - {作業項目の内容}
- 実施した内容の詳細
- 作成・更新したファイルのリスト
```

**CLAUDE.md のドキュメント更新ルール**:
コードを実装した場合は、必ず関連する docs/designs/ 配下のドキュメントも更新するのだ。
更新対象の判断基準：
- ゲームロジック実装 → docs/designs/05_game_design.md
- 画面実装 → docs/designs/03_screen_design.md
- データモデル実装 → docs/designs/02_data_design.md
- エフェクト実装 → docs/designs/07_effect_spec.md
- サウンド実装 → docs/designs/06_sound_spec.md
- 技術基盤変更 → docs/designs/01_technical_design.md
- テスト実施 → docs/designs/09_test_spec.md
各ドキュメントの末尾にある「更新履歴」テーブルも必ず更新するのだ。
  """
)
```

**重要**:
- 作業項目は**1つずつ順番に**実行するのだ（並行実行しない）
- 各サブエージェントが完了してから次の項目に進むのだ
- サブエージェントがエラーを報告したら、ユーザーに確認を求めてから次に進むのだ

### ステップ3: 完了処理（task-complete）

全ての作業項目が完了したら、Skill tool で task-complete スキルを呼び出すのだ：

```
Skill("task-complete")
```

- task-complete スキルが完了チェック・アーカイブ処理・やる夫AA表示を行う

---

## エラーハンドリング

**サブエージェントがエラーを報告した場合**:
```markdown
⚠️ 作業項目「{作業項目名}」でエラーが発生したのだ

エラー内容: {エラーの詳細}

どうするのだ？
1. 修正して再実行
2. この項目をスキップして次に進む
3. タスクを中断する
```

**docs/tasks/active/ にファイルが存在しない場合（ステップ2開始時）**:
```markdown
❌ エラー: docs/tasks/active/ にタスクファイルが見つからないのだ

task-start スキルが正常に完了しなかった可能性があるのだ。
もう一度 `/task-run` を実行するのだ。
```

---

## 注意事項

- 各サブエージェントはメインコンテキストとは独立したコンテキストで動く
- サブエージェントへの prompt には必ずプロジェクトルートの絶対パスを含めるのだ
- task-start と task-complete はメインコンテキスト内でインラインで実行される
- ユーザーの承認なしに次のステップに進まないのだ
