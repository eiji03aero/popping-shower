---
name: task-start
description: タスクを開始する。docs/tasks/backlog.mdからタスクを選択して、Plan agentで作業計画を立て、docs/tasks/active/[number]-[slug].mdを作成するのだ。
user-invokable: false
argument-hint: "[task-id or leave empty for menu]"
---

# task-start

タスク開始処理を全自動化するスキルなのだ！

## 役割

タスクを開始するための全フローを実行するのだ：
1. コードベース調査（必要に応じてExplore agent起動）
2. 作業計画立案（Plan agent起動 - 必須）
3. docs/tasks/active/[number]-[slug].md作成（タスクID自動採番）
4. ユーザー承認待ち

## 入力

- タスク名（文字列）
- タスク詳細情報（docs/tasks/backlog.mdから取得 or ユーザー入力）

## 処理フロー

### 1. コードベース調査判断

タスク内容から、Explore agentが必要かどうかを判断するのだ。

**Exploreが必要な例**:
- 「既存の〇〇機能を修正」
- 「〇〇の実装を参考に」
- 「現在の〇〇の構造を確認して」

**Exploreが不要な例**:
- 「新規で〇〇を作成」
- 「ドキュメントを更新」
- 「技術選定」

必要と判断したら、Explore agentを起動してコードベースを調査するのだ。

### 2. 作業計画立案（必須）

**必ず**Plan agentを起動して、以下を明確にするのだ：

- タスクを達成するための具体的な手順
- 必要なファイル、技術、ライブラリ
- 更新すべきドキュメント（docs/designs/配下）
- 不明点や質問事項
- 実装方針の選択肢（複数ある場合）

Plan agentは、以下の形式で作業項目リストを返すのだ：

```
## 作業項目

1. 〇〇ファイルを作成
2. △△を実装
3. □□ドキュメントを更新
4. テストを実行
```

### 3. タスクID採番

docs/tasks/archive/ 内のファイル一覧を確認して、最大番号+1を次のタスクIDとするのだ。

```bash
# 例: docs/tasks/archive/ の最大番号が 008 の場合
次のタスクID = 009
```

スラッグはタスク名から英語のkebab-caseで生成するのだ（例: `009-bubble-physics`）。

### 4. docs/tasks/active/[number]-[slug].md作成

以下の情報を埋めて `docs/tasks/active/[number]-[slug].md` を作成するのだ：

- **Task ID**: 採番したID（例: TASK-009）
- **タスク名**: docs/tasks/backlog.mdから転記
- **目的**: docs/tasks/backlog.mdから転記
- **優先度**: docs/tasks/backlog.mdから転記
- **担当者**: Claude
- **着手日**: 今日の日付

**調査結果セクション**:
- Explore agentの調査結果（実施した場合）
- Plan agentの作業計画

**作業項目セクション**:
Plan agentが返した作業項目リストをチェックボックス形式で記載：

```markdown
## 作業項目

- [ ] 〇〇ファイルを作成
- [ ] △△を実装
- [ ] □□ドキュメントを更新
- [ ] テストを実行
```

### 5. ユーザー承認待ち

作成したタスクファイルの内容をユーザーに提示するのだ：

```markdown
タスク開始準備が完了したのだ！

**タスクID**: TASK-009
**タスク名**: 〇〇機能の実装
**ファイル**: docs/tasks/active/009-feature-name.md

## 作業計画

1. 〇〇ファイルを作成
2. △△を実装
3. □□ドキュメントを更新
4. テストを実行

## 不明点・質問

- 〇〇について、AとBどちらの方針で進めるのだ？

この計画でOKなのだ？
```

ユーザーが承認したら、スキルの呼び出し元に処理を戻すのだ。

## 出力

- タスクファイルのパス（docs/tasks/active/[number]-[slug].md）
- タスクID
- 作業計画サマリー（作業項目リスト）

## 注意事項

- Plan agentの起動は**必須**なのだ
- Explore agentは**必要に応じて**起動するのだ
- タスクIDの採番ミスに注意するのだ（docs/tasks/archive/ を必ず確認）
- タスクファイルの作業項目は、必ずチェックボックス形式で記載するのだ
- ユーザーの承認を受けずに次のステップに進まないのだ
