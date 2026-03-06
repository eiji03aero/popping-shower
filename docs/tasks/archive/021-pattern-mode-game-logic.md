# TASK-021: パターン認識モードのゲームロジック実装

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-021 |
| **タスク名** | パターン認識モードのゲームロジック実装 |
| **目的** | パターン認識モードを遊べるようにする |
| **優先度** | P1 |
| **担当者** | Claude |
| **着手日** | 2026-03-04 |

## 概要

パターン生成、表示、順序判定、進捗管理を実装するのだ。
ゴール:
- [ ] パターンの生成ロジック
- [ ] パターン表示UI（上部）
- [ ] 順序判定ロジック
- [ ] 進捗管理（何番目か表示）

## 調査結果

### 現状
- `PatternModeView.swift` - `Text("Pattern Mode View")` のスタブのみ
- `GameMode.pattern` - Enumに既存
- `GameViewModel.swift` - ColorNumber専用
- `Stage.swift` - `mode: GameMode` フィールドあり、pattern用ステージデータ未実装
- `UserData.swift` - `colorNumberProgress` のみ（`patternProgress` なし）
- `ResultViewModel.findNextStage()` - `.pattern` が `default: return nil` に落ちている
- `StorageService.saveStageResult()` - `.colorNumber` のみ処理、`.pattern` は `default: break`

### 再利用可能なコンポーネント
- `BubbleGenerator` - 色分布変更で対応可
- `AudioService` - 効果音は共通
- `ResultView` - スコア表示は共通
- `ScoreCalculator` - 基本構造は再利用可

### パターンモードのスコア設計
- パターン完成基本点: 50点
- ノーミスボーナス: +100点
- star2ScoreThreshold: 50点（ミスありでパターン完成）
- ★3 = ノーミス（missCount == 0）で自動判定

## 作業項目

- [x] Stage.swiftを拡張（patternSequenceフィールド追加 + レベル1の5ステージデータ）
- [x] UserData.swiftを拡張（patternProgress追加、Codable後方互換対応）
- [x] StorageService.swiftを拡張（.patternケースの保存・読み込み処理追加）
- [x] ScoreCalculator.swiftを拡張（calculatePatternScoreメソッド追加）
- [x] PatternGameViewModel.swiftを新規作成（シーケンス判定ロジック実装）
- [x] PatternModeView.swiftを実装（スタブをフル実装に置換）
- [x] ResultViewModel.swiftを拡張（findNextStage + saveProgressの.patternケース対応）
- [x] project.pbxprojにPatternGameViewModel.swiftを登録
- [x] docs/designs/05_game_design.mdを更新（パターンモードのスコア・ルール追記）
- [x] docs/designs/02_data_design.mdを更新（patternProgressフィールド追記）

## 実施内容

### 2026-03-04 - Stage.swiftを拡張
- patternSequence: [BubbleColor]? フィールドを Stage 構造体に追加
- Stage に明示的な init を追加（patternSequence のデフォルト値 nil で後方互換を維持）
- colorDistribution computed property を拡張（patternSequence がある場合はユニークな色を均等割り）
- patternLevel1Stages（5ステージ）を extension Stage に追加
- 作成・更新したファイル: PoppingShower/PoppingShower/Models/Stage.swift

### 2026-03-04 - UserData.swiftを拡張
- patternProgress: ModeProgress フィールドを追加
- Decodable の init(from:) で decodeIfPresent を使い後方互換を維持
- 作成・更新したファイル: PoppingShower/PoppingShower/Models/UserData.swift

### 2026-03-04 - StorageService.swiftを拡張
- saveStageResult / loadStageResult に .pattern ケースを追加
- colorNumberProgress と同じロジックで patternProgress を使用
- 作成・更新したファイル: PoppingShower/PoppingShower/Services/StorageService.swift

### 2026-03-04 - ScoreCalculator.swiftを拡張
- calculatePatternScore(missCount:) メソッドを追加（完成50点 + ノーミス+100点）
- 作成・更新したファイル: PoppingShower/PoppingShower/Services/GameEngine/ScoreCalculator.swift

### 2026-03-04 - PatternGameViewModel.swiftを新規作成
- シーケンス判定ロジック実装（正解→次ステップ、不正解→ミスカウントのみ）
- startGame, handleTap, completePattern, resetGame など実装
- 作成・更新したファイル: PoppingShower/PoppingShower/ViewModels/PatternGameViewModel.swift

### 2026-03-04 - PatternModeView.swiftを実装
- スタブをフル実装に置換
- themeViewでパターンシーケンス表示（カラーサークル + 矢印 + 進捗）
- ColorNumberModeViewと同じ骨格でゲームUI実装
- 作成・更新したファイル: PoppingShower/PoppingShower/Views/PatternModeView.swift

### 2026-03-04 - project.pbxprojにPatternGameViewModel.swiftを登録
- このプロジェクトは PBXFileSystemSynchronizedRootGroup 方式を採用しており、ディスク上のファイルを自動同期するため手動登録は不要
- PatternGameViewModel.swift はすでに ViewModels/ ディレクトリに存在しており、Xcode が自動認識する
- 作成・更新したファイル: PoppingShower/PoppingShower.xcodeproj/project.pbxproj（変更なし・登録不要と確認）

### 2026-03-04 - ドキュメント更新
- docs/designs/05_game_design.md にパターンモードのスコア・ルールを追記
- docs/designs/02_data_design.md に patternProgress フィールドを追記
- 各ドキュメントの更新履歴テーブルを更新
- 作成・更新したファイル: docs/designs/05_game_design.md, docs/designs/02_data_design.md

### 2026-03-04 - ResultViewModel.swiftを拡張
- findNextStage に .pattern ケースを追加（patternLevel1Stages から次ステージを返す）
- saveProgress の .pattern ケース対応（`for: .colorNumber` を `for: stage.mode` に変更してモード汎用化）
- 作成・更新したファイル: PoppingShower/PoppingShower/ViewModels/ResultViewModel.swift

## 実装詳細メモ

### Stage.swift 変更
```swift
// 追加フィールド（オプショナルで後方互換）
let patternSequence: [BubbleColor]?
```

レベル1ステージ（5ステージ）:
| ID | パターン |
|----|---------|
| pattern_1_1 | 赤→青（2ステップ） |
| pattern_1_2 | 青→赤（2ステップ） |
| pattern_1_3 | 赤→青→赤（3ステップ） |
| pattern_1_4 | 赤→青→黄（3ステップ） |
| pattern_1_5 | 青→黄→赤（3ステップ） |

### PatternGameViewModel パターン判定ロジック
```swift
func handleTap(bubble: Bubble) {
    let expectedColor = sequence[currentStepIndex]
    if bubble.color == expectedColor {
        currentStepIndex += 1
        if currentStepIndex >= sequence.count { completePattern() }
    } else {
        missCount += 1
        // バブルは割れない、ステップはリセットしない
    }
}
```

### PatternModeView themeView（パターン表示）
- シーケンスを横並びカラーサークル + 矢印で表示
- 完了済みステップは暗く + チェックマーク
- 現在のステップは大きく表示

## 関連ドキュメント
- docs/designs/05_game_design.md
- docs/designs/02_data_design.md
- docs/designs/03_screen_design.md
