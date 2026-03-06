# TASK-023: パターン認識モードのレベル設計

## メタ情報
- **Task ID**: TASK-023
- **タスク名**: パターン認識モードのレベル設計
- **目的**: レベル2（3ステップ）・レベル3（4ステップ以上）のステージデータを追加し、パターンモードが複数ステージ・複数レベルで連続プレイできるようにする
- **優先度**: P1
- **担当者**: Claude
- **着手日**: 2026-03-04

---

## 調査結果

### 実装済み
| 項目 | 状態 |
|------|------|
| `Stage.patternLevel1Stages`（5ステージ: 2〜3ステップ） | 実装済み |
| `PatternGameViewModel`（タップ判定・スコア・音階） | 実装済み |
| `PatternModeView`（パターン表示・バブルUI・遷移） | 実装済み |
| `ResultView`（nextStage対応） | 実装済み |

### 未実装
| 項目 | 状態 |
|------|------|
| `Stage.patternLevel2Stages`（3ステップ・ワールド2） | 未実装 |
| `Stage.patternLevel3Stages`（4ステップ以上・ワールド3） | 未実装 |
| ステージ進行ロジック（レベル1→2→3へ自動進行） | 未実装 |

---

## 作業項目

- [x] `Stage.swift` にパターンモード レベル2ステージデータを追加（5ステージ、3ステップ、3色）
- [x] `Stage.swift` にパターンモード レベル3ステージデータを追加（5ステージ、4〜5ステップ、3〜4色）
- [x] `PatternModeView` に全レベルのステージ連結ロジックを追加（level1→2→3の自動進行）
- [x] `docs/designs/08_stage_level_design.md` にレベル2・3ステージデータを具体的に追記
- [x] `docs/designs/05_game_design.md` にパターンモードのレベル構成詳細を更新
- [x] 動作テスト（レベル1完了→レベル2→レベル3の自動進行確認）

---

## 実施内容

### 2026-03-04 - Stage.swift にレベル2ステージデータを追加

- `Stage.swift` に `patternLevel2Stages` static プロパティを追加（`extension Stage` 内）
- 5ステージ構成（world: 2、stageNumber: 1〜5）
- 各ステージは3ステップ・3色のパターン
- 使用色のバリエーション:
  - ステージ1: 赤→青→黄
  - ステージ2: 黄→赤→青
  - ステージ3: 青→緑→赤
  - ステージ4: 緑→黄→青
  - ステージ5: 赤→黄→緑
- `totalBubbles`: 9（パターン3ステップ × 3）
- `star2ScoreThreshold`: 80、`star3ScoreThreshold`: 200（レベル1より高難易度）

**更新ファイル**:
- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/Models/Stage.swift`

### 2026-03-04 - Stage.swift にレベル3ステージデータを追加

- `Stage.swift` に `patternLevel3Stages` static プロパティを追加（`extension Stage` 内）
- 5ステージ構成（world: 3、stageNumber: 1〜5）
- 各ステージは4〜5ステップ・3〜4色のパターン（バリエーション豊か）
- 使用色のバリエーション:
  - ステージ1: 赤→青→黄→赤（4ステップ・3色、折り返しパターン）
  - ステージ2: 青→緑→青→黄（4ステップ・3色、同じ色が途中で再登場するパターン）
  - ステージ3: 黄→赤→青→黄→赤（5ステップ・3色、繰り返し要素を含むパターン）
  - ステージ4: 赤→青→緑→紫（4ステップ・4色、新色 purple を導入）
  - ステージ5: 緑→オレンジ→青→緑→オレンジ（5ステップ・4色、新色 orange を使った複雑な繰り返し）
- `totalBubbles`: 4ステップは 12（4×3）、5ステップは 15（5×3）
- `star2ScoreThreshold`: 120、`star3ScoreThreshold`: 280（レベル2より高難易度）

**更新ファイル**:
- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/Models/Stage.swift`

### 2026-03-04 - PatternModeView にステージ連結ロジックを追加

- `PatternModeView` に `private static let allStages: [Stage]` を追加し、`patternLevel1Stages + patternLevel2Stages + patternLevel3Stages` を連結した全15ステージの配列を定義
- `init(stage:)` のデフォルト引数を `PatternModeView.allStages[0]` に変更し、外部から任意ステージで起動できる形を維持しつつデフォルトは先頭ステージになるよう整備
- `onNextStage` クロージャに `showResult = false` を追加し、結果画面を閉じてから次のステージをロードすることで画面スタックの二重表示を防止
- `ResultViewModel.findNextStage(after:)` の `.pattern` ケースを修正: `patternLevel1Stages` のみを参照していた箇所を `patternLevel1Stages + patternLevel2Stages + patternLevel3Stages` の連結配列に変更し、レベル1→2→3の自動進行を実現

**更新ファイル**:
- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/Views/PatternModeView.swift`
- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/ViewModels/ResultViewModel.swift`

### 2026-03-04 - docs/designs/05_game_design.md を更新

- パターン認識モードのスター判定ロジックセクションを更新
  - レベル別スコア閾値テーブルを追加（level1: star2=50, star3=150 / level2: star2=80, star3=200 / level3: star2=120, star3=280）
  - レベル1ステージ一覧に使用色数カラムを追加
  - レベル2ステージ一覧（pattern_2_1〜pattern_2_5）を新規追加
  - レベル3ステージ一覧（pattern_3_1〜pattern_3_5）を新規追加（パターン特徴の説明含む）
- 難易度設定のレベル2・3セクションを実装値に更新
  - star2ScoreThreshold / star3ScoreThreshold / totalBubbles を具体的に記載
  - 制限時間が「なし（MVP）」であることを明記
- ステージ構成セクションのパターンモード説明を全15ステージ詳細に更新
  - 連続進行ロジック（allStages連結配列）の説明を追記
  - レベル間自動進行の仕組みとレベル3完了後の動作を記載
- 更新履歴テーブルに 2026-03-04 の記録を追加

### 2026-03-04 - 動作テスト

- テスト種別: コードレビューによる静的テスト（実機テスト不可のため）
- 全4ファイルを読み込み、3つのチェック項目を全て確認した

**チェック1: ステージデータの整合性**
- `patternLevel1Stages`（5ステージ）: 全ステージのpatternSequence・availableColors・totalBubbles整合 ✓
- `patternLevel2Stages`（5ステージ、3ステップ）: 全ステージ3ステップ・totalBubbles=9（3色×3） ✓
- `patternLevel3Stages`（5ステージ、4〜5ステップ）: 4ステップはtotalBubbles=12、5ステップはtotalBubbles=15 ✓
- `.purple` と `.orange` が `BubbleColor` enum に定義済みであることを確認 ✓

**チェック2: ステージ連結ロジック**
- `PatternModeView.allStages`: `patternLevel1Stages + patternLevel2Stages + patternLevel3Stages` で15ステージ連結 ✓
- `ResultViewModel.findNextStage` の `.pattern` ケース: 全15ステージ参照 ✓
- pattern_3_5（インデックス14）の次: `nextIndex=15 >= stages.count(15)` → `nil` 返却 ✓（全クリア検知正常）

**チェック3: 型の整合性**
- `Stage.patternSequence: [BubbleColor]?` プロパティ存在確認 ✓
- `PatternGameViewModel.handleTap`: `guard let sequence = stage.patternSequence else { return }` でnilガード ✓
- `noteForStepIndex`: マッピング最大インデックス6（7音階）、最大ステップ数5（インデックス0〜4）は範囲内 ✓

**結果**: 問題なし。全チェック項目をパスしたのだ。

### 2026-03-04 - docs/designs/08_stage_level_design.md を更新

- パターン認識モード ワールド2（レベル2）のステージデータ（pattern_2_1〜pattern_2_5）を具体的に記載
  - 3ステップ・3色のパターン5種類を全てJSON形式で記載
  - 使用色の組み合わせ: 赤青黄、黄赤青、青緑赤、緑黄青、赤黄緑
  - `totalBubbles: 9`、`star2ScoreThreshold: 80`、`star3ScoreThreshold: 200`
- パターン認識モード ワールド3（レベル3）のステージデータ（pattern_3_1〜pattern_3_5）を具体的に記載
  - ステージ3-1: 赤→青→黄→赤（4ステップ・3色・折り返しパターン、totalBubbles: 12）
  - ステージ3-2: 青→緑→青→黄（4ステップ・3色・途中折り返しパターン、totalBubbles: 12）
  - ステージ3-3: 黄→赤→青→黄→赤（5ステップ・3色・繰り返しパターン、totalBubbles: 15）
  - ステージ3-4: 赤→青→緑→紫（4ステップ・4色・新色purple導入、totalBubbles: 12）
  - ステージ3-5: 緑→オレンジ→青→緑→オレンジ（5ステップ・4色・新色orange使用、totalBubbles: 15）
  - `star2ScoreThreshold: 120`、`star3ScoreThreshold: 280`
- ワールド1のステージ1-3〜1-5の仮置きテキストも実装データに基づき具体的なJSONに置き換え
  - ステージ1-3: 赤→青→赤（3ステップ・2色）
  - ステージ1-4: 赤→青→黄（3ステップ・3色拡張）
  - ステージ1-5: 青→黄→赤（3ステップ・3色バリエーション）
- 更新履歴テーブルに 2026-03-04 の記録を追加

---

## 関連ドキュメント
- `docs/designs/05_game_design.md`
- `docs/designs/08_stage_level_design.md`

## 更新履歴
| 日付 | 内容 |
|------|------|
| 2026-03-04 | タスク作成 |
