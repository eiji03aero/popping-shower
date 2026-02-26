## TASK-007: フォント選定
- **完了日**: 2026-02-28
- **作業時間**: 約30分
- **優先度**: P1

### タスク概要
アプリ内で使用するフォントを選定する。幼児が読みやすく、親しみやすいフォントを選ぶ。

### 調査結果（Plan結果）

**幼児向けフォントの方針**:
- iOS標準搭載フォントを使用（追加ファイル不要）
- 日本語・英数字ともに統一された書体で表示
- 子供向けアプリに広く使われる読みやすい丸ゴシック体

**技術的な実装方針**:
- `Font.custom("HiraginoSans-W6", size: ...)` で太字
- `Font.custom("HiraginoSans-W3", size: ...)` で通常テキスト
- `Constants/Typography.swift` にまとめて定義（Colors.swiftのパターンを踏襲）

### ユーザー回答
- フォント方針: **Hiragino Sans（ヒラギノ角ゴシック）**を採用（iOS標準フォント）

### 決定事項
- **選定フォント**: Hiragino Sans（ヒラギノ角ゴシック）- iOS標準搭載フォント
- **ライセンス**: iOS標準フォント（追加ファイル不要・ライセンス問題なし）
- **採用ウェイト**: W3（通常テキスト）+ W6（太字・タイトル・ボタン）の2ウェイト
- **フォント体系**:

| 用途 | フォント | サイズ | ウェイト |
|------|---------|--------|---------|
| 大見出し（タイトル等） | HiraginoSans-W6 | 32pt | W6 |
| 中見出し（セクション名） | HiraginoSans-W6 | 24pt | W6 |
| お題表示 | HiraginoSans-W6 | 28pt | W6 |
| ボタンラベル | HiraginoSans-W6 | 20pt | W6 |
| 本文 | HiraginoSans-W3 | 18pt | W3 |
| キャプション | HiraginoSans-W3 | 14pt | W3 |
| スコア・数字 | HiraginoSans-W6 | 36pt | W6 |

### 実施結果
- ✅ Planエージェントで作業計画作成完了
- ✅ フォント選定: Hiragino Sans（ヒラギノ角ゴシック）に決定
- ✅ Typography.swift を Constants/ 配下に作成完了
  - `enum AppFonts`（用途別フォント static func）
  - `enum FontSize`（サイズ定数）
  - Colors.swift と同じ enum 形式・日本語コメントスタイルで実装
- ✅ docs/designs/04_ui_ux_guideline.md のタイポグラフィセクション更新完了

### ゴール条件（達成済み）
- [x] システムフォントまたはカスタムフォントの選定 → Hiragino Sans（iOS標準フォント）選定
- [x] ライセンス確認（商用利用可能か） → iOS標準フォントのため問題なし
- [x] フォントサイズ・ウェイトの定義 → Typography.swift に7用途分定義

### 学びと改善点
- カスタムフォントはダウンロード・Info.plist登録が必要だが、iOS標準フォントなら不要でシンプル
- Hiragino Sans は日本語・英数字ともに同じ書体で統一できるため、幼児向けUIに適している
- W3/W6 の2ウェイトで可読性と視認性のバランスを取れる
- Colors.swift と同じ enum パターンを踏襲することで、コードの一貫性が保てる

### 関連リンク
- 作成ファイル: PoppingShower/PoppingShower/Constants/Typography.swift
- 更新ドキュメント: docs/designs/04_ui_ux_guideline.md
