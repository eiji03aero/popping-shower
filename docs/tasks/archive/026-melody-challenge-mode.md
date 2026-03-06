# TASK-026: メロディチャレンジモードの実装

## 基本情報
- **Task ID**: TASK-026
- **タスク名**: メロディチャレンジモードの実装
- **目的**: お手本メロディを再現するモードを実装して、音階バブルモードの応用版を提供する
- **優先度**: P2
- **担当者**: Claude
- **着手日**: 2026-03-06

---

## 調査結果

### 現在の実装状態

**フリープレイモード（TASK-025 完了済み）**
- `Views/MusicModeView.swift` - 7音階バブルを固定配置して自由に鳴らせる画面
- `ViewModels/MusicFreePlayViewModel.swift` - フリープレイのゲームロジック（エンドレス復活ロジック付き）

**パターン認識モード（TASK-021/022/023 完了済み）**
- `ViewModels/PatternGameViewModel.swift` - シーケンス判定・音階フィードバック・完成メロディ再生
- `Views/PatternModeView.swift` - パターン表示UI（カラーサークル + 矢印 + 進捗）

**共通インフラ（使用可能）**
- `AudioService.playNote(note:)` - 単音再生
- `AudioService.playNoteSequence(notes:interval:completion:)` - 連続音階再生
- `Stage` モデル - `patternSequence: [BubbleColor]?` フィールドあり
- `ScoreCalculator.calculatePatternScore(missCount:)` - 流用可能

**音声ファイル定数（使用可能）**
- `SoundFiles.noteDo / noteRe / noteMi / noteFa / noteSo / noteLa / noteSi`
- `SoundFiles.bubblePopCorrect / bubblePopWrong / applause / sparkle`
- `SoundFiles.voiceGreat / voiceWellDone / voiceYay`

### 音階マッピング（MusicFreePlayViewModelと同じ）
- red=ド, orange=レ, yellow=ミ, green=ファ, cyan=ソ, blue=ラ, purple=シ

---

## 作業項目

- [x] `Stage` モデルに音楽チャレンジ用ステージデータを追加する
- [x] `MelodyChallengeViewModel` を新規作成する
- [x] `MelodyChallengeView` を新規作成する
- [x] `MusicSelectView` を追加してサブモード選択画面を実装する
- [x] `ResultViewModel.findNextStage` を音楽モードに対応させる
- [x] `docs/designs/05_game_design.md` を更新する
- [x] `docs/designs/08_stage_level_design.md` を更新する

---

## 設計方針

### ステージデータ
`patternSequence: [BubbleColor]` を音階シーケンスとして流用する。

**レベル1（3音）**:
- `music_1_1`: ド→レ→ミ (`[.red, .orange, .yellow]`)
- `music_1_2`: ド→ミ→ソ (`[.red, .yellow, .cyan]`)
- `music_1_3`: レ→ミ→ファ (`[.orange, .yellow, .green]`)

**レベル2（5音）**:
- `music_2_1`: ド→レ→ミ→ファ→ソ (`[.red, .orange, .yellow, .green, .cyan]`)
- `music_2_2`: チューリップ風: ド→レ→ミ→ド→ミ (`[.red, .orange, .yellow, .red, .yellow]`)

**レベル3（7音）**:
- `music_3_1`: 全音階 ド→レ→ミ→ファ→ソ→ラ→シ (`[.red, .orange, .yellow, .green, .cyan, .blue, .purple]`)
- `music_3_2`: きらきら星風: ド→ド→ソ→ソ→ラ→ラ→ソ (`[.red, .red, .cyan, .cyan, .blue, .blue, .cyan]`)

### MelodyChallengeViewModel
- `PatternGameViewModel` を参考に、7音階バブル固定配置
- ゲーム開始時にお手本メロディを自動再生
- 不正解時はミスカウント増加のみ（幼児向けのため優しい設計 = ステップリセットなし）
- `replayMelody()` メソッドでお手本の再再生が可能
- お手本再生中（`isPlayingMelody`）はタップ無効化

### ナビゲーション
音楽モードボタン → `MusicSelectView`（「自由にあそぶ」「メロディチャレンジ」選択）→ 各モード

---

## 実施内容

### 2026-03-06 - Stageモデルに音楽チャレンジ用ステージデータを追加

- `GameMode.swift` を確認し、`.music` ケースがすでに存在することを確認（追加不要）
- `Stage.swift` に音楽チャレンジモード用の3レベル・7ステージのデータを追加
  - `musicLevel1Stages`: レベル1（3音）- 3ステージ（ド・レ・ミ / ド・ミ・ソ / レ・ミ・ファ）
  - `musicLevel2Stages`: レベル2（5音）- 2ステージ（ド〜ソ / チューリップ）
  - `musicLevel3Stages`: レベル3（7音）- 2ステージ（全音階 / きらきら星）
- 設計方針: `patternSequence: [BubbleColor]?` フィールドを音階シーケンスとして流用
- 音階バブルは常に7個表示するため `totalBubbles: 7` に統一
- `availableColors` は全7音階 `[.red, .orange, .yellow, .green, .cyan, .blue, .purple]` を設定

**作成・更新したファイル**:
- `PoppingShower/PoppingShower/Models/Stage.swift` - 音楽チャレンジ用ステージデータを追加

### 2026-03-06 - MelodyChallengeViewModelを新規作成

- 事前調査として以下の6ファイルを精読し、実装パターンを把握した
  - `MusicFreePlayViewModel.swift`: noteMap・7音階バブル固定配置・復活ロジックを確認
  - `PatternGameViewModel.swift`: シーケンス判定・missCount・completePattern・noteForStepIndexを確認
  - `Stage.swift`: musicLevel1/2/3Stages の patternSequence 構造を確認
  - `AudioService.swift`: playNote・playNoteSequence・completionコールバックAPIを確認
  - `GameMode.swift`: GameStateの定義（playing/paused/completed）を確認
  - `ScoreCalculator.swift`: calculatePatternScore・calculateStarsの引数・戻り値を確認
- `PoppingShower/PoppingShower/ViewModels/MelodyChallengeViewModel.swift` を新規作成
  - MusicFreePlayViewModelの同じ noteMap と7音階固定配置レイアウトを流用
  - PatternGameViewModelのシーケンス判定・popBubble・showFeedback・completePatternを参考に実装
  - gameState / bubbles / score / missCount / feedbackMessage / finalStars / currentStepIndex / isPlayingMelody を @Published で管理
  - startGame(): バブル生成後1.0秒遅延でお手本メロディを自動再生
  - replayMelody(): 再生中でなければお手本を再再生
  - handleTap(): isPlayingMelody中はreturn・正解→音+pop+スコア+stepIndex++→完了判定・不正解→missCount++(ステップリセットなし)
  - completeMelody(): ScoreCalculator.calculatePatternScoreを流用→stars計算→完成メロディ再生→applause→gameState=.completed
  - noteForColor(): BubbleColorから音階ファイル名を返すプライベートメソッドを追加
- Xcodeプロジェクトは `PBXFileSystemSynchronizedRootGroup` を使用しているため、project.pbxproj への手動追加は不要（ファイル作成のみで自動認識される）

**作成・更新したファイル**:
- `PoppingShower/PoppingShower/ViewModels/MelodyChallengeViewModel.swift` - 新規作成

### 2026-03-06 - MelodyChallengeViewを新規作成

- 事前調査として以下の6ファイルを精読し、実装パターンを把握した
  - `PatternModeView.swift`: UI構造・進捗表示・SparkleEffect overlay・ResultView遷移パターンを確認
  - `MusicModeView.swift`: 7音階バブルUI・音名ラベル付きBubbleView・GeometryReader内のonAppearパターンを確認
  - `MelodyChallengeViewModel.swift`: 公開プロパティ（gameState / bubbles / score / missCount / feedbackMessage / finalStars / currentStepIndex / isPlayingMelody / stage / melodySequence / totalSteps / stageTitle）とメソッド（startGame / replayMelody / handleTap / noteLabel）を確認
  - `BubbleView.swift`: `label: String?` オプション引数でonTap + ラベル付き表示が可能なことを確認
  - `ResultView.swift`: `init(stage:score:stars:onPlayAgain:onNextStage:)` のシグネチャを確認
  - `SparkleEffectView.swift`: 引数なしで直接配置できること・`allowsHitTesting(false)` が必要なことを確認
- `PoppingShower/PoppingShower/Views/MelodyChallengeView.swift` を新規作成
  - `@StateObject private var viewModel: MelodyChallengeViewModel` で保持
  - `init(stage: Stage)` で stage を受け取り viewModel を初期化（デフォルト値: musicLevel1Stages[0]）
  - ヘッダー: 戻るボタン・スコア表示・「もういちど」リプレイボタン（isPlayingMelody中は無効化・半透明）
  - お題エリア: 説明テキスト・進捗ドット（完了=緑/現在=青/未完=グレー）・ステップカウンタ表示
  - フィードバック: feedbackMessageがnilの場合もスペース文字でレイアウト高さを確保
  - バブルエリア: MusicModeViewと同じGeometryReader+ZStackパターン・isPlayingMelody中は opacity(0.5) で半透明表示
  - クリア遷移: `.onChange(of: viewModel.gameState)` でcompletedを検知 → 1.0秒後にshowResult=true → navigationDestinationでResultView遷移
  - クリアoverlay: `viewModel.gameState == .completed && !showResult` の間、SparkleEffectViewをoverlayで表示

**作成・更新したファイル**:
- `PoppingShower/PoppingShower/Views/MelodyChallengeView.swift` - 新規作成

### 2026-03-06 - MusicSelectViewを実装してナビゲーション接続

- 事前調査として以下のファイルを精読し、実装パターンを把握した
  - `ModeSelectView.swift`: `AppRoute` enum を使った `NavigationLink(value:)` パターンを確認
  - `AppRoute.swift`: `AppRoute.musicMode` ケースが存在し、`PoppingShowerApp.swift` の `navigationDestination` で遷移先を管理していることを確認
  - `PoppingShowerApp.swift`: `.musicMode` → `MusicModeView()` に遷移していることを確認
  - `MusicModeView.swift`: ヘッダー（戻るボタン+タイトル+ダミー）のレイアウトパターンを確認
  - `MelodyChallengeView.swift`: `init(stage: Stage)` シグネチャと `Stage.musicLevel1Stages[0]` の使い方を確認
  - `ColorNumberModeView.swift` / `PatternModeView.swift`: 幼児向けUIの参考パターンを確認
- `PoppingShower/PoppingShower/Views/MusicSelectView.swift` を新規作成
  - `@Environment(\.dismiss)` で戻るボタンを実装
  - ヘッダー: 戻るボタン・タイトル・ダミー（均等レイアウト用）の3分割HStackパターンを採用
  - 「じゆうにあそぶ」ボタン: 紫系カラー → `NavigationLink(destination: MusicModeView())`
  - 「メロディチャレンジ」ボタン: オレンジ系カラー → `NavigationLink(destination: MelodyChallengeView(stage: Stage.musicLevel1Stages[0]))`
  - `modeButton(emoji:title:description:backgroundColor:borderColor:)` を抽出してコード重複を排除
  - 幼児向けの大きなボタン（縦幅たっぷり、emoji 56pt、角丸 20pt）
  - `.navigationBarBackButtonHidden(true)` で独自の戻るボタンに統一
- `PoppingShower/PoppingShower/App/PoppingShowerApp.swift` を更新
  - `AppRoute.musicMode` の遷移先を `MusicModeView()` → `MusicSelectView()` に変更
  - これにより「音楽モード」ボタンから先にサブモード選択が挟まるナビゲーション構造になった

**作成・更新したファイル**:
- `PoppingShower/PoppingShower/Views/MusicSelectView.swift` - 新規作成
- `PoppingShower/PoppingShower/App/PoppingShowerApp.swift` - `.musicMode` 遷移先を `MusicSelectView()` に変更

### 2026-03-06 - ResultViewModelをmusic mode対応に更新

- `ResultViewModel.swift` の `findNextStage(after:)` メソッドを調査し、`.music` ケースが `default: return nil` で処理されていたことを確認
- `default:` ケースを削除して `.music` 専用の明示的なケースを追加
- 実装内容: `Stage.musicLevel1Stages + Stage.musicLevel2Stages + Stage.musicLevel3Stages` を結合した全ステージリストから現在のステージIDを検索し、次のステージを返す
- パターンモードの実装（`case .pattern:`）と同じロジックを音楽モード用に適用
- `default:` が消えたことで `switch stage.mode` の全ケース（`.colorNumber` / `.pattern` / `.music`）が明示的に列挙され、将来的に `GameMode` に新しいケースが追加された際にコンパイルエラーで気づける構造になった

**更新したファイル**:
- `PoppingShower/PoppingShower/ViewModels/ResultViewModel.swift` - `.music` ケース追加、`default:` ケース削除

---

### 2026-03-06 - ドキュメントを更新

- `docs/designs/05_game_design.md` を更新
  - サブモードB（メロディチャレンジ）のゲーム概要・プレイ手順・判定ロジック・お手本再生中のタップ無効化仕様を詳細化
  - スコア計算（`ScoreCalculator.calculatePatternScore` 流用）・スター判定ロジックを追記
  - レベル構成（レベル1=3音/3ステージ、レベル2=5音/2ステージ、レベル3=7音/2ステージ）を確定
  - ステージ進行セクションの音階モードをTASK-026実装に合わせて更新（連続進行ロジック・ResultViewModel対応を記載）
  - 音階モードのスター判定テーブルをTASK-026実装内容に合わせて更新

- `docs/designs/08_stage_level_design.md` を更新
  - 旧来の仮設計データ（pitch/duration形式）を削除し、TASK-026実装に合わせた実際のステージデータに置き換え
  - 音階マッピングテーブル（BubbleColor → 音階）を追加
  - レベル1（3ステージ）・レベル2（2ステージ）・レベル3（2ステージ）の全ステージデータを記載
  - patternSequence（BubbleColor配列）と実際の音階の対応を明示

**更新したファイルのリスト**:
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/05_game_design.md`
- `/Users/eijiosakabe/Projects/popping-shower/docs/designs/08_stage_level_design.md`

---

## 更新履歴
| 日付 | 内容 |
|------|------|
| 2026-03-06 | ドキュメント（05_game_design.md・08_stage_level_design.md）を更新 |
| 2026-03-06 | タスクファイル作成 |
