# TASK-013: クリア画面の完全実装

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-013 |
| **タスク名** | クリア画面の完全実装 |
| **目的** | ResultView・ResultViewModelを完全実装し、ゲームクリア後の達成感演出とステージ進捗保存を実現する |
| **優先度** | P0 |
| **担当者** | Claude |
| **着手日** | 2026-03-01 |

---

## 背景・概要

色と数モード（ColorNumberModeView）のゲームロジック・音声・エフェクトは実装済みだが、
クリア後の遷移先である ResultView はテンプレートのみで未実装の状態なのだ。

本タスクでは ResultView を完全実装し、MVP版として最低限動作する状態にするのだ。

---

## 調査結果

### 実装済み（Explore Agent より）
- ColorNumberModeView: ゲームロジック、バブル、タップ検知、スコア計算、SparkleEffectオーバーレイ
- 設定画面: 写真選択・保存（PhotoService）、音量設定（AudioService / UserDefaults）
- StorageService: UserData の JSON 保存・読み込み（ステージ進捗は未対応）
- ScoreCalculator: スター計算ロジック実装済み

### 未実装（対応が必要）
- ResultView.swift: テンプレートのみ
- ResultViewModel.swift: 完全に未実装
- StageResult / ModeProgress: モデル定義なし
- StorageService.resetAllData(): TODO のまま
- ステージ進捗・スター履歴の保存: 未実装

---

## 実装方針（Plan Agent より）

### 技術的アプローチ
- ColorNumberModeView の clearOverlay を削除し、**NavigationDestination で ResultView に Push 遷移**する方式を採用
- ResultViewModel でアニメーションシーケンス（スター → 写真 → メッセージ → ボタン）を `Task.sleep` + `MainActor` で管理
- ステージ進捗は `StageResult` / `ModeProgress` 型を追加して `UserData` に保存

---

## 作業項目

- [x] `UserData` に `StageResult` / `ModeProgress` 型を追加（`Models/UserData.swift`）
- [x] `StorageService` にステージ進捗保存 API と `resetAllData()` を実装（`Services/StorageService.swift`）
- [x] `ResultViewModel` を完全実装（アニメーションシーケンス・写真ロード・進捗保存）
- [x] `ResultView` を完全実装（スター・写真・褒めメッセージ・ボタン）
- [x] `ColorNumberModeView` のクリア遷移を ResultView Push 遷移に変更
- [x] `docs/designs/02_data_design.md` 更新（StageResult/ModeProgress の追加）
- [x] `docs/designs/03_screen_design.md` 更新（ResultView の実装詳細を追記）
- [x] `docs/designs/05_game_design.md` 更新（ステージ進捗保存ロジックを追記）
- [x] `docs/designs/07_effect_spec.md` 更新（スター出現エフェクトのパラメータを追記）

---

## 詳細設計メモ（Plan Agent より）

### アニメーションシーケンス
```
0ms    → displayedStars = 0
400ms  → displayedStars = 1
600ms  → displayedStars = 2（finalStars >= 2 の場合）
800ms  → displayedStars = 3（finalStars >= 3 の場合）
1000ms → showPhoto = true（写真フェードイン）
1500ms → showMessage = true（褒めメッセージ）
2000ms → showButtons = true（ボタン表示）
```

### 写真フレームデザイン（スター数別）
- ★3: ゴールドフレーム（#FFC700）
- ★2: シルバーフレーム（#C0C0C0）
- ★1: アクセントカラー

### 褒めメッセージ（スター数別）
- ★3: 「かんぺき！すごいね！」
- ★2: 「よくできたね！」
- ★1: 「がんばったね！」

### ステージ進捗の保存ルール
- スター数は `max(既存, 新規)` でベストスコアを保持
- stageId でupsert（なければ追加、あれば更新）

---

## 実施内容

### 2026-03-01 - UserData に StageResult / ModeProgress 型を追加
- StageResult 構造体を追加（stageId, stars, score, cleared, playCount, lastPlayedAt）
- ModeProgress 構造体を追加（stages, currentStageIndex, highScore, static initial）
- UserData に colorNumberProgress: ModeProgress フィールドを追加（decodeIfPresent で後方互換）

### 2026-03-01 - StorageService にステージ進捗保存 API を実装
- saveStageResult(_:for:) を追加（upsert方式、スター・スコアはベストを保持）
- loadStageResult(stageId:for:) を追加
- resetAllData() の TODO を実装（UserData.default で上書き）

### 2026-03-01 - ResultViewModel を完全実装
- アニメーションシーケンス（スター→写真→メッセージ→ボタン）を Task.sleep + MainActor で実装
- saveProgress(): StageResult を StorageService 経由で保存
- loadRandomParentPhoto(): UserData から親の写真をランダム選択して表示
- findNextStage(): 次のステージを検索する静的メソッドを実装（Stage.colorNumberLevel1Stages を参照）
- onDisappear() でアニメーションタスクをキャンセル
- StorageService の case .colorAndNumber を case .colorNumber に修正（GameMode 定義との不一致を解消）

### 2026-03-01 - ResultView を完全実装
- スター出現アニメーション（interpolatingSpring）を実装
- 写真エリア（スター数に応じたフレームカラー）を実装
- 褒めメッセージ（スター数別）を実装
- ボタンエリア（もう一度・次のステージへ・もどる）を実装
- SparkleEffectView をスター2以上の場合に表示

### 2026-03-01 - ColorNumberModeView のクリア遷移を ResultView Push 遷移に変更
- clearOverlay を削除し .navigationDestination で ResultView に Push 遷移
- gameState == .completed を onChange で監視し 1 秒後に showResult = true
- GameViewModel に currentStage / finalStars のアクセサを追加（currentStage を追加、finalStars は既存）
- GameViewModel に resetGame() メソッドを追加
- dismiss 後のゲームリセット処理を onAppear に追加（showResult が true の場合にリセット）
- クリア直後の 1 秒間は sparkleOnlyOverlay（SparkleEffectView のみ）を表示してから遷移

### 2026-03-01 - 設計ドキュメントを更新
- 02_data_design.md: StageResult / ModeProgress / StorageService API を追記
- 03_screen_design.md: ResultView の実装詳細（アニメーション・写真・ボタン設計）を追記
- 05_game_design.md: ステージ進捗保存ロジック（StageResult upsert方式）を追記
- 07_effect_spec.md: スター出現エフェクト・写真フレームエフェクトのパラメータを追記

---

## 更新履歴

| 日付 | 内容 |
|------|------|
| 2026-03-01 | タスクファイル作成 |
