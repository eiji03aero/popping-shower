# TASK-009: 色と数モード コアゲームロジック実装（MVP）

## 基本情報

| 項目 | 内容 |
|------|------|
| Task ID | TASK-009 |
| タスク名 | 色と数モード コアゲームロジック実装（MVP） |
| フェーズ | フェーズ1: MVP開発 |
| 優先度 | P0 |
| 担当者 | Claude |
| 着手日 | 2026-02-28 |

## 目的

現在スタブ（空実装）のみの各ファイルを実際に動作するコードに置き換え、色と数モードのレベル1（2色・2〜3個）をエンドツーエンドで遊べる状態にする。

この実装により、フェーズ1 MVP の中核となる「タップして割るゲーム体験」を完成させる。

## 関連バックログタスク

- バブルクラス/コンポーネントの作成
- バブル生成ロジックの実装
- タップ検知とバブル破壊処理
- ゲームロジックの実装（色と数）
- レベル1の実装（2色、2〜3個）

## 関連ドキュメント

- `docs/designs/05_game_design.md`
- `docs/designs/02_data_design.md`
- `docs/designs/07_effect_spec.md`
- `docs/designs/08_stage_level_design.md`

## 作業項目

- [x] `GameConstants.swift` に不足している定数を追加する
- [x] `GameMode.swift` に表示名・アイコンを補完する
- [x] `Models/Bubble.swift` を実装する（BubbleColor enum, BubbleState enum, Bubble struct）
- [x] `Models/Stage.swift` とレベル1ステージデータを実装する
- [x] `Services/GameEngine/BubbleGenerator.swift` を実装する（ランダム配置・重複チェック）
- [x] `Services/GameEngine/ScoreCalculator.swift` を実装する（スコア・スター計算）
- [x] `Services/GameEngine/CollisionDetector.swift` を実装する（円形当たり判定）
- [x] `ViewModels/GameViewModel.swift` を実装する（ゲーム状態管理・タップ処理）
- [x] `Components/BubbleView.swift` を実装する（グラデーション円・アニメーション）
- [x] `Views/ColorNumberModeView.swift` を実装する（お題・バブルエリア・フィードバック）
- [x] 関連ドキュメント（docs/designs/）を更新する

## 技術的設計

### アーキテクチャ

SwiftUI + MVVM（SpriteKit 不使用）
- バブル配置: ZStack + `.position(bubble.position)`（`GeometryReader` から絶対座標）
- タップ検知: `BubbleView` 自体の `onTapGesture`
- アニメーション: `Bubble.scale` / `Bubble.opacity` を `withAnimation` で変更

### 実装順序（依存関係）

```
GameConstants.swift
    ↓
GameMode.swift
    ↓
Bubble.swift (BubbleColor, BubbleState, Bubble)
    ↓
Stage.swift (Stage struct + レベル1ステージデータ)
    ↓
BubbleGenerator.swift / ScoreCalculator.swift / CollisionDetector.swift
    ↓
GameViewModel.swift
    ↓
BubbleView.swift
    ↓
ColorNumberModeView.swift
    ↓
docs/ ドキュメント更新
```

### 各実装の要点

#### Bubble.swift
```swift
enum BubbleColor: String, CaseIterable, Codable {
    case red, blue, yellow, green, cyan, purple, pink, orange
    var color: Color { ... }        // AppColors.bubble* を参照
    var displayName: String { ... } // 「あか」「あお」等
}

enum BubbleState { case visible, popping, hidden }

struct Bubble: Identifiable {
    let id: UUID
    let color: BubbleColor
    var position: CGPoint
    let size: CGFloat        // GameConstants.bubbleSize ± ランダム
    var state: BubbleState
    var scale: CGFloat       // アニメーション用（初期値: 0 → 1）
    var opacity: Double      // アニメーション用（初期値: 0 → 1）
}
```

#### Stage.swift
```swift
struct Stage: Identifiable, Codable {
    let id: String                    // "color_1_1" 形式
    let world: Int
    let stageNumber: Int
    let mode: GameMode
    let title: String
    let targetColor: BubbleColor
    let targetCount: Int
    let availableColors: [BubbleColor]
    let totalBubbles: Int
    let timeLimit: Int?               // nil = 無制限
    let star2ScoreThreshold: Int
    let star3ScoreThreshold: Int
}

// レベル1ステージデータ（静的定義）
extension Stage {
    static let colorNumberLevel1Stages: [Stage] = [
        // ステージ 1-1: 赤を2個（全5個中）
        // ステージ 1-2: 青を2個（全5個中）
        // ステージ 1-3: 赤を3個（全6個中）
        // ステージ 1-4: 黄を2個（全5個中）
        // ステージ 1-5: 緑を3個（全6個中）
    ]
}
```

#### ScoreCalculator.swift
- 正解1つ: +10点（`GameConstants.correctScore`）
- ノーミスボーナス: +50点
- 減点なし（幼児向け設計）
- ★1: クリアで必ず獲得
- ★2: score >= `stage.star2ScoreThreshold`
- ★3: score >= `stage.star3ScoreThreshold` かつノーミス

#### ColorNumberModeView.swift レイアウト
```
VStack {
  // ヘッダー（戻るボタン + スコア）
  // お題エリア（文言 + 目標色サンプル + カウンター）
  // フィードバックメッセージ（アニメーション付き）
  // バブルゲームエリア（GeometryReader + ZStack でバブル配置）
  // クリア表示（gameState == .completed 時のオーバーレイ）
}
```

## 実施内容

### 2026-02-28 - 色と数モード コアゲームロジック実装
- GameConstants: bubbleSizeVariance, bubbleMinSpacing, bubbleEdgePadding, missScore=0, noMissBonus を追加
- GameMode: displayName, description, icon を実装
- Bubble: BubbleColor（8色）, BubbleState, Bubble struct を実装
- Stage: id/world/stageNumber/mode/title/targetColor/targetCount/availableColors/totalBubbles/timeLimit/star閾値 を実装、レベル1ステージ5つを定義
- BubbleGenerator: 色分布に基づくランダム配置、重複チェック
- ScoreCalculator: 正解10点、ノーミス+50、スター1〜3の閾値判定
- CollisionDetector: 円形当たり判定（将来の座標タップ用に保持）
- GameViewModel: ゲーム状態、バブル管理、タップ処理、クリア判定
- BubbleView: グラデーション円、出現/破裂アニメーション、onTap
- ColorNumberModeView: ヘッダー、お題、フィードバック、バブルエリア、クリアオーバーレイ

## 完了条件

- [ ] シミュレーターでビルドが通る
- [ ] ModeSelectView → ColorNumberModeView への遷移が正常に動作する
- [ ] バブルがランダム配置で表示される
- [ ] 目標色のバブルをタップすると破裂アニメーションが動作する
- [ ] 目標数に達するとクリア表示になる
- [ ] 不正解のバブルをタップしても割れない

## 更新履歴

| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-02-28 | タスク作成 | Claude |
