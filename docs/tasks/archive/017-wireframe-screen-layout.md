# TASK-017: 画面レイアウトのワイヤーフレーム作成

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-017 |
| **タスク名** | 画面レイアウトのワイヤーフレーム作成 |
| **目的** | 画面設計を明確化し、実装の指針とする |
| **優先度** | P1 |
| **担当者** | Claude |
| **着手日** | 2026-03-02 |
| **関連ドキュメント** | `docs/designs/03_screen_design.md` |

---

## 調査結果

### 現状の `docs/designs/03_screen_design.md` の状況

| 画面 | ワイヤーフレーム | 実装詳細 | 実装との乖離 |
|------|---------------|---------|------------|
| スプラッシュ画面 | あり（基本） | なし | **実装ファイル自体が存在しない** |
| モード選択画面 | あり（基本） | なし | 設定ボタン位置・絵文字ベースのデザインが乖離 |
| ゲーム画面（共通） | あり（基本） | なし | スコア位置・ポーズボタン未実装が未反映 |
| 結果画面 | あり | 実装詳細あり | ほぼ同期できている |
| 設定画面 | あり | 実装詳細あり | ほぼ同期できている |

### 主な乖離・不足点

1. **スプラッシュ画面が未実装**: `PoppingShowerApp.swift` が `ModeSelectView()` を直接表示しており、スプラッシュViewファイルが存在しない
2. **モード選択画面のワイヤーフレームが乖離**: 設定ボタンが右上ではなくVStack下部、絵文字ベースのボタンデザイン
3. **ゲーム画面（共通）のワイヤーフレームが乖離**: スコアは上部ヘッダー、ポーズボタンは現状未実装
4. **PatternModeView / MusicModeView はスタブのみ**: `Text("Pattern Mode View")` のみの実装

---

## 作業項目

- [x] モード選択画面のワイヤーフレームを実装に合わせて更新する（設定ボタン位置、絵文字デザイン、背景色仕様）
- [x] 色と数モード画面（ColorNumberModeView）のワイヤーフレームと実装詳細を追記する（headerView、themeView、フィードバックエリア、SparkleEffectオーバーレイ）
- [x] スプラッシュ画面のワイヤーフレームに「現在未実装」のステータスを明記し、将来の実装設計案を追記する
- [x] ゲーム画面（共通レイアウト）のワイヤーフレームを実装に合わせて修正する（スコア位置、ポーズボタン未実装明記）
- [x] 設定画面の「未実装」記述をバックログ参照リンク付きで更新する
- [x] パターンモード・音階モード画面のワイヤーフレームに「スタブ実装」のステータスを明記する
- [x] 画面遷移図を実際の実装に合わせて更新する（スプラッシュ遷移なし、「次のステージへ」追加、ColorNumberModeView→ResultView詳細）

---

## 実施内容

### 2026-03-03 - モード選択画面のワイヤーフレームを実装に合わせて更新する

- ModeSelectView.swift の実装を調査し、以下の乖離点を確認した
  - 設定ボタンは右上ではなく VStack の最下部に配置されている
  - モードボタンは絵文字（🎨/🔷/🎵）をテキスト先頭に含む Text 形式（アイコン画像ではない）
  - 各ボタンの背景色は blue/green/purple それぞれ opacity(0.2) で設定されている
  - navigationTitle は `""` で非表示（`.navigationBarHidden(true)` 併用）
  - ボタン間隔は VStack spacing 24pt、角丸は cornerRadius(12)
- `docs/designs/03_screen_design.md` の「## 2. モード選択画面」セクションを更新した
  - ASCII ワイヤーフレームを実際のレイアウト（設定ボタン下部配置、絵文字付きボタン、背景色）に修正
  - 各ボタンの色・絵文字・遷移方式を仕様に追記
  - 「実装済み: ModeSelectView（ModeSelectView.swift）」として実装詳細テーブルを追記
  - 更新履歴テーブルに 2026-03-03 のエントリを追記

#### 作成・更新したファイル
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/03_screen_design.md`（更新）

### 2026-03-03 - 色と数モード画面（ColorNumberModeView）のワイヤーフレームと実装詳細を追記する

- `ColorNumberModeView.swift` の実装を調査し、以下の構造を確認した
  - 全体: `VStack(spacing: 0)` + `.overlay` モディファイアの構成
  - `headerView`: HStack で戻るボタン（chevron.left）と右端スコア表示を配置
  - `themeView`: VStack でステージタイトル・色サークル（40pt）＋お題テキスト・カウンターを配置
  - フィードバック: `viewModel.feedbackMessage` が非nil のときのみ `.title2` テキストを `.transition(.opacity)` で表示
  - バブルエリア: `GeometryReader` + `ZStack` で `BubbleView` を絶対座標配置、`backgroundSub` 色
  - `sparkleOnlyOverlay`: `gameState == .completed && !showResult` の間だけフルスクリーン表示、`allowsHitTesting(false)`、150ms 遅延で SE 再生
  - ResultView 遷移: `onChange(of: viewModel.gameState)` で `.completed` を検知し 1000ms 後に `showResult = true`
- `docs/designs/03_screen_design.md` の「## 3. ゲーム画面（共通レイアウト）」直後に「## 3a. 色と数モード画面（ColorNumberModeView）」セクションを新設した
  - ASCII ワイヤーフレーム（通常状態 + クリア直後 SparkleEffect 表示状態）
  - ZStack/VStack 構造ツリー
  - headerView・themeView・フィードバックエリア・バブルエリア・SparkleEffect オーバーレイそれぞれの実装詳細テーブル
  - ResultView への遷移タイミング（6 ステップ）
  - ナビゲーション設定テーブル
  - 更新履歴テーブルに 2026-03-03 エントリを追記

#### 作成・更新したファイル
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/03_screen_design.md`（更新）

### 2026-03-03 - スプラッシュ・ゲーム画面・設定画面・パターン/音階モードのステータス更新

- **スプラッシュ画面（作業1）**
  - `PoppingShowerApp.swift` が `ModeSelectView()` を直接表示していることを確認し、スプラッシュViewファイルが存在しないことを確認した
  - `## 1. スプラッシュ画面` セクションのヘッダーに「⚠️ 現状: 未実装」の注記を追加
  - 現状の実装コード（`NavigationStack` root として `ModeSelectView()` を直接表示）を記載
  - 将来の実装方針として「ZStack overlay 方式（方針A）」と「NavigationStack root 変更方式（方針B）」の設計案をコード例付きで追記
  - バックログ参照: `docs/tasks/backlog.md` 「スプラッシュ画面の実装」へのリンクを追記

- **ゲーム画面（共通レイアウト）（作業2）**
  - ヘッダーに「⚠️ 参考設計（実際の実装は各モード画面を参照）」の注記を追加
  - ASCIIワイヤーフレームのコメントに「スコアは上部ヘッダーに配置（下部ではない）」「ポーズボタン: 現状未実装」を追記
  - 当初の設計（スコアを下部フッターに配置）と実装（上部ヘッダー）の差異を注記
  - 「実際の実装は ## 3a. 色と数モード画面（ColorNumberModeView）を参照」の注記を追加

- **設定画面（作業3）**
  - 既存の「未実装: 難易度選択、データリセット（後続タスク）」の1行記述を2行に分割し、それぞれにバックログ参照リンクを付与
  - 難易度設定UI: `docs/tasks/backlog.md` フェーズ3「難易度設定UI（優先度 P3）」タスクを参照
  - データリセット機能: `docs/tasks/backlog.md` フェーズ3「データリセット機能（優先度 P2）」タスクを参照

- **パターンモード・音階モード（作業4）**
  - `PatternModeView.swift` と `MusicModeView.swift` の実装を確認し、両ファイルとも `Text(...)` のみのスタブ実装であることを確認した
  - 「## 画面遷移設計」セクションの遷移パターン内に各Viewのスタブ実装注記を追加
  - 新たに「### スタブ実装の画面」小見出しを追加し、PatternModeView・MusicModeView それぞれについて実装状態・ファイル・現在の実装内容・将来の設計参照先・関連バックログを表形式で記載

- **更新履歴**
  - `docs/designs/03_screen_design.md` の更新履歴テーブルに 2026-03-03 のエントリを追記

#### 作成・更新したファイル
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/03_screen_design.md`（更新）
- `/Users/eijiosakabe/Projects/popping-shower/docs/tasks/active/017-wireframe-screen-layout.md`（本ファイル、チェックマーク更新・実施内容追記）

### 2026-03-03 - 画面遷移図を実際の実装に合わせて更新する

- `PoppingShowerApp.swift` を確認し、`NavigationStack` の root が `ModeSelectView()` を直接表示していることを確認（スプラッシュ遷移なし）
- `ResultView.swift` を確認し、「次のステージへ」ボタン（`viewModel.nextStage` が非nil の場合のみ表示）の実装を確認
- `docs/designs/03_screen_design.md` の「## 画面遷移図」セクションを以下の内容で更新した
  - スプラッシュ画面を点線囲みの「⚠️ 未実装（将来追加予定）」として表示
  - アプリ起動直後にモード選択画面が直接表示されることを注記
  - 各遷移に対して `navigationDestination (Push)` / `Sheet` / `dismiss` などの遷移方式をコメントとして明記
  - 結果画面から「もう一度」「次のステージへ」「もどる」の3つの遷移先を追記
  - 「次のステージへ」は `nextStage が存在する場合のみ表示` の条件を明記
  - パターン/音階モード画面はスタブ実装のみである旨を遷移図末尾に明記
- 「## 画面遷移設計」の「遷移パターン（実装済み）」を全画面分の詳細に更新した
  - 各画面の遷移方式（`navigationDestination`/`Sheet`/`dismiss`）を明記
  - 色と数モード画面から結果画面への自動遷移条件（1000ms 遅延）を記載
  - 結果画面の各ボタンの動作（onPlayAgain / onNextStage / dismiss）を記載
  - 設定画面・パターン/音階モード画面のスタブ状況も記載
- 更新履歴テーブルに 2026-03-03 のエントリを追記

#### 作成・更新したファイル
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/03_screen_design.md`（更新）
- `/Users/eijiosakabe/Projects/popping-shower/docs/tasks/active/017-wireframe-screen-layout.md`（本ファイル、チェックマーク更新・実施内容追記）
