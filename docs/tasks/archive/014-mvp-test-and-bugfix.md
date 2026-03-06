# TASK-014: MVPテストとバグ修正

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-014 |
| **タスク名** | MVPテストとバグ修正 |
| **目的** | MVP版（色と数モード）の全機能をコードレビューで検証し、発見したバグを修正してリリース可能な状態にする |
| **優先度** | P0 |
| **担当者** | Claude |
| **着手日** | 2026-03-01 |

---

## 背景・概要

色と数モードのコア実装（TASK-009〜013）は完了したが、コードレビューにより複数の重大なバグが発見された。

- ★3スコアが全ステージで取得不可能（スコア閾値の設定ミス）
- 「次のステージへ」ボタンが機能しない（遷移ロジック未実装）
- 「もう一度」後のゲームリセットが機能しない
- CollisionDetector がデッドコード（未使用）
- BubbleGenerator のサイズ計算が二重計算で不正確

これらを修正してMVP版を完成させるのだ。

---

## 調査結果（Plan Agent より）

### 発見されたバグ

| バグID | 重大度 | 内容 | 対象ファイル |
|--------|--------|------|-------------|
| BUG-001 | ✅調査済み | AppRoute.result の ResultView() 引数なし呼び出しを確認 | PoppingShowerApp.swift |
| BUG-002 | 重大 | 「次のステージへ」ボタンが dismiss するだけで遷移しない | ResultView.swift |
| BUG-003 | 重大 | 「もう一度」後のリセットロジックが機能しない（onAppear の条件が常にfalse） | ColorNumberModeView.swift |
| BUG-004 | 軽微 | StorageService のハイスコート更新でresult.scoreを参照（updated.scoreの方が意図に合う可能性） | StorageService.swift |
| BUG-005 | 情報 | CollisionDetector がデッドコード（GameViewModelで未使用） | GameViewModel.swift |
| BUG-006 | 重大 | 全ステージで★3スコア取得が理論上不可能（閾値がスコア上限を超えている） | Stage.swift / ScoreCalculator.swift |
| BUG-007 | 重要 | BubbleGenerator のサイズ二重計算で重複チェックが不正確 | BubbleGenerator.swift |

### ★3スコア問題の詳細

現在の計算式: `score = correctCount * 10 + (noMiss ? 50 : 0)`

| ステージID | targetCount | ノーミス最大スコア | star3Threshold | ★3取得可否 |
|-----------|------------|----------------|----------------|-----------|
| color_1_1 | 2 | 70 | 100 | 不可能！ |
| color_1_2 | 3 | 80 | 120 | 不可能！ |
| color_1_3 | 3 | 80 | 140 | 不可能！ |
| color_1_4 | 2 | 70 | 100 | 不可能！ |
| color_1_5 | 3 | 80 | 120 | 不可能！ |

---

## 作業項目

- [x] **[BUG-006] 全ステージの star2Threshold / star3Threshold を修正する（Stage.swift）**
  - ノーミス最大スコアを計算し、★2は「ノーミス時の60%以上」★3は「ノーミスクリア（noMiss=true）」という方針で閾値を見直す
  - または ScoreCalculator の calculateStars を「ノーミスなら★3、ミス1回以内なら★2、それ以外★1」という単純ロジックに変更する

- [x] **[BUG-002] ResultView の「次のステージへ」ボタンに遷移処理を実装する（ResultView.swift）**
  - `viewModel.nextStage` を親（ColorNumberModeView）に通知して次ステージを開始する
  - NavigationStack のパスをコールバックで操作する、またはNavigationLinkとして実装し直す

- [x] **[BUG-003] ColorNumberModeView の「もう一度」後のリセットロジックを修正する（ColorNumberModeView.swift）**
  - `onAppear` の `if showResult { ... }` は常にfalseになるため正しいトリガーを使用する
  - `onChange(of: showResult)` を使う or ResultViewModel からコールバックで通知する

- [x] **[BUG-007] BubbleGenerator のサイズ計算の二重計算を修正する（BubbleGenerator.swift）**
  - 位置決定ループとバブル生成ループでサイズが一致するよう修正する

- [x] **音声ファイルが Bundle に含まれているか確認する（project.pbxproj）**
  - `PBXResourcesBuildPhase` セクションに `applause.mp3`, `bubble_pop_correct.mp3`, `bubble_pop_wrong.mp3`, `sparkle.mp3` が含まれているか確認する

- [x] **`docs/designs/09_test_spec.md` を更新してテスト結果を記録する**
  - 発見したバグと修正内容を記録する
  - MVPテストの結果を記録する

- [x] **`docs/designs/05_game_design.md` を更新してスコア・スター計算の修正を反映する**
  - 修正後のスター判定ロジックと閾値を記載する

---

## 詳細設計メモ（Plan Agent より）

### BUG-006 修正方針
**案A（推奨）**: ScoreCalculator の calculateStars を以下のシンプルなロジックに変更する
- ★3: noMiss == true（ノーミスクリア）
- ★2: score >= stage.star2Threshold（ミスあり高スコア）
- ★1: それ以外

**案B**: 各ステージの閾値をノーミス最大スコア以下に修正する
- star3Threshold = ノーミス最大スコア（70 or 80）
- star2Threshold = star3Threshold * 0.6

### BUG-002 修正方針
ResultView に `onNextStage: (Stage) -> Void` コールバックを追加して、ColorNumberModeView が受け取り次ステージに切り替える設計

### BUG-003 修正方針
`onChange(of: showResult) { newValue in if !newValue { viewModel.resetGame() } }` で対応

---

## 実施内容

### [BUG-006] スター閾値修正（2026-03-01）

**問題**: 全ステージでノーミス最大スコアが 70〜80 なのに、`star3ScoreThreshold` が 100〜140 に設定されており、★3が理論上取得不可能だった。

**修正内容**:

1. **`ScoreCalculator.swift` の `calculateStars` を変更**
   - 旧: `noMiss && score >= star3Threshold` で★3
   - 新: `noMiss == true` で★3（ノーミスクリアで無条件に★3）
   - `star3Threshold` 引数を削除してシグネチャをシンプル化

2. **`Stage.swift` の各ステージ閾値を修正**
   | ステージID | targetCount | star2ScoreThreshold（旧→新） | star3ScoreThreshold（参照用） |
   |-----------|------------|--------------------------|---------------------------|
   | color_1_1 | 2 | 50 → 15 | 70 |
   | color_1_2 | 3 | 60 → 20 | 80 |
   | color_1_3 | 3 | 70 → 20 | 80 |
   | color_1_4 | 2 | 50 → 15 | 70 |
   | color_1_5 | 3 | 60 → 20 | 80 |

3. **`GameViewModel.swift` の呼び出し箇所を修正**
   - `calculateStars` の `star3Threshold` 引数を削除

**修正後のスター判定ロジック**:
- ★3: ノーミスクリア（`noMiss == true`）
- ★2: ミスありで `score >= star2Threshold`（targetCount=2 は15点以上、targetCount=3 は20点以上）
- ★1: それ以外

---

### [BUG-002] / [BUG-003] ResultView ↔ ColorNumberModeView 連携修正（2026-03-01）

**問題**:
- BUG-002: ResultView の「次のステージへ」ボタンが `dismiss()` を呼ぶだけで、次ステージへ遷移しなかった
- BUG-003: `ColorNumberModeView.onAppear` の `if showResult { ... }` 条件が常に false になるため、ResultView から dismiss して戻ってきたときに `resetGame()` が呼ばれなかった

**修正内容**:

1. **`ResultView.swift` にコールバックを追加**
   - `onPlayAgain: () -> Void` プロパティを追加（デフォルト値: `{}`）
   - `onNextStage: (Stage) -> Void` プロパティを追加（デフォルト値: `{ _ in }`）
   - `init` にコールバック引数を追加（既存の `#Preview` との後方互換性を保つためデフォルト値あり）
   - 「もう一度」ボタン: `dismiss()` → `onPlayAgain(); dismiss()` に変更
   - 「次のステージへ」ボタン: `dismiss()` → `onNextStage(nextStage); dismiss()` に変更
     - 合わせて `if viewModel.nextStage != nil` → `if let nextStage = viewModel.nextStage` にリファクタリング

2. **`ColorNumberModeView.swift` を修正**
   - `navigationDestination` の `ResultView` に `onPlayAgain` と `onNextStage` コールバックを渡すよう変更
   - `onPlayAgain`: `viewModel.resetGame()` を呼ぶ
   - `onNextStage`: `viewModel.loadStage(nextStage)` を呼ぶ
   - BUG-003の原因だった `onAppear` の `if showResult { ... }` ブロックを削除（コールバック方式に置き換えたため不要）

3. **`GameViewModel.swift` に `loadStage` メソッドを追加**
   - `private let stage: Stage` → `private var stage: Stage` に変更（書き換え可能にするため）
   - `loadStage(_ newStage: Stage)` メソッドを追加: stage を更新して `resetGame()` を呼ぶ

**動作フロー（修正後）**:
- ゲームクリア → ResultView に遷移
- 「もう一度」押下 → `onPlayAgain()` で `viewModel.resetGame()` 実行 → `dismiss()` → ColorNumberModeView に戻る → `GeometryReader.onAppear` で `startGame()` が再呼び出しされる
- 「次のステージへ」押下 → `onNextStage(nextStage)` で `viewModel.loadStage(nextStage)` 実行 → `dismiss()` → ColorNumberModeView に戻る → `GeometryReader.onAppear` で新ステージの `startGame()` が呼ばれる
- 「もどる」押下 → `dismiss()` のみ → ModeSelectView に戻る

---

### 音声ファイルの Bundle 収録確認（2026-03-01）

**確認内容**:

1. **音声ファイルの実在確認**
   - `/PoppingShower/PoppingShower/Resources/Sounds/` フォルダに以下の4ファイルが存在することを確認
     - `applause.mp3` (238,646 bytes)
     - `bubble_pop_correct.mp3` (19,200 bytes)
     - `bubble_pop_wrong.mp3` (49,426 bytes)
     - `sparkle.mp3` (99,581 bytes)

2. **project.pbxproj の構造確認**
   - `PBXFileReference` セクションに音声ファイルへの個別参照はなし
   - `PBXResourcesBuildPhase.files` セクションも空

3. **結論: `PBXFileSystemSynchronizedRootGroup` により自動収録済み**

   このプロジェクトは Xcode 16+ の **`PBXFileSystemSynchronizedRootGroup`** 機能を使用している：
   ```
   8162571D2F4F525D002B2283 /* PoppingShower */ = {
       isa = PBXFileSystemSynchronizedRootGroup;
       path = PoppingShower;
       sourceTree = "<group>";
   };
   ```
   この機能により、`PoppingShower/` フォルダ内のすべてのファイルが自動的に Xcode プロジェクトに同期され Bundle に含まれる。従来の `PBXFileReference` / `PBXBuildFile` の個別追加は不要。

   **音声ファイルは project.pbxproj の編集なしで Bundle に収録される。**

---

### [BUG-007] BubbleGenerator サイズ二重計算修正（2026-03-01）

**問題**:
`BubbleGenerator.swift` で2つのループが独立したランダムサイズを生成していた。

1. **位置決定ループ（重複チェック）**: `let size = baseSize + CGFloat.random(in: -variance...variance)` でサイズを生成し重複チェックに使用するが、`positions: [CGPoint]` 配列には位置のみを保存してサイズを捨てていた
2. **バブル生成ループ**: 再度 `let size = baseSize + CGFloat.random(in: -variance...variance)` で**別のランダムサイズ**を生成して `Bubble` に渡していた
3. **`overlaps` 関数**: 既存バブルのサイズを実際の値ではなく `GameConstants.bubbleSize`（基準値固定）で近似していたため、バリエーションのあるサイズの重複チェックが不正確だった

この結果、重複チェックで使用したサイズと実際にバブルに割り当てられるサイズが異なり、重複判定が不正確になっていた。

**修正内容**:

1. **`positions: [CGPoint]` を `placements: [(position: CGPoint, size: CGFloat)]` に変更**
   - 位置とサイズを一緒に保存するタプル配列に変更
   - 位置決定ループでサイズを決定したらそのまま `placements` に追加

2. **バブル生成ループでは保存済みサイズを使用**
   - 旧: `let size = baseSize + CGFloat.random(...)` で再計算
   - 新: `let placement = placements[i]` の `placement.size` をそのまま使用

3. **`overlaps` 関数のシグネチャを変更**
   - 旧: `with existing: [CGPoint]` で既存バブルのサイズを `GameConstants.bubbleSize` で近似
   - 新: `with existing: [(position: CGPoint, size: CGFloat)]` で実際のサイズを使用
   - `existingRadius` を `GameConstants.bubbleSize / 2` から `existingPlacement.size / 2` に修正

**修正後のコード（要点）**:
```swift
// 位置とサイズを一緒に保存
var placements: [(position: CGPoint, size: CGFloat)] = []

// 位置決定ループ: サイズも一緒に保存
let size = baseSize + CGFloat.random(in: -variance...variance)
if !overlaps(candidate, size: size, with: placements, minSpacing: minSpacing) {
    placements.append((position: candidate, size: size))
}

// バブル生成ループ: 保存済みサイズを使用（再計算なし）
let placement = placements[i]
let bubble = Bubble(color: color, position: placement.position, size: placement.size, ...)
```

---

### ドキュメント更新（2026-03-01）

- `docs/designs/09_test_spec.md`: MVPテスト結果・バグ一覧・動作確認チェックリストを追記
- `docs/designs/05_game_design.md`: スター判定ロジックの修正内容（ノーミス=★3、star2Threshold新値）を追記

---

## 更新履歴

| 日付 | 内容 |
|------|------|
| 2026-03-01 | タスクファイル作成 |
| 2026-03-01 | BUG-002/BUG-003 修正: ResultView コールバック追加、ColorNumberModeView 連携修正、GameViewModel.loadStage 追加 |
| 2026-03-01 | 音声ファイル Bundle 収録確認: PBXFileSystemSynchronizedRootGroup により自動収録済みと確認 |
| 2026-03-01 | BUG-007 修正: BubbleGenerator のサイズ二重計算を排除、placements タプル配列で位置とサイズを一元管理 |
