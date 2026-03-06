# ゲームデザインドキュメント（Game Design Document）

## 概要
Popping Showerのゲームルール、バランス、進行の詳細仕様

---

## ゲームの基本ルール

### 共通ルール
- バブルをタップして割る
- 正しいバブルを割ると得点
- 間違ったバブルを割っても減点なし（優しい設計）
- ステージクリアでスター獲得

### 操作方法
- **タップ**: バブルを割る
- **ポーズボタン**: ゲーム一時停止

---

## モード別ルール

### 1. 色と数の認識モード

#### ゲームフロー
1. お題表示「○色のバブルを△個割ってね」
2. 複数色のバブルが出現
3. プレイヤーが指定色のバブルをタップ
4. カウント表示更新
5. 目標達成でクリア

#### ルール詳細
- **正解**: 指定された色のバブルを割る
- **不正解**: 違う色のバブルを割る（減点なし、優しい音）
- **クリア条件**: 指定された個数を割る
- **失敗条件**: なし（時間制限も最初はなし）

#### 難易度設定

**レベル1（やさしい）**
```
使用色数: 2色
目標個数: 2〜3個
総バブル数: 5〜8個
制限時間: なし
出現速度: 一度に全て出現
```

**レベル2（ふつう）**
```
使用色数: 3色
目標個数: 3〜5個
総バブル数: 8〜12個
制限時間: 60秒
出現速度: 一度に全て出現
```

**レベル3（むずかしい）**
```
使用色数: 4色以上
目標個数: 5〜8個
総バブル数: 12〜20個
制限時間: 45秒
出現速度: 徐々に追加出現
```

---

### 2. パターン認識モード

#### ゲームフロー
1. 画面上部にパターン表示（例: 赤→青→黄）
2. バブルが出現
3. 順番通りにバブルをタップ
4. 正解ごとに音階が鳴る（ド→レ→ミ）
5. パターン完成でクリア

#### ルール詳細
- **正解**: パターン通りの順番でタップ → 次のステップへ進む
- **不正解**: 順番を間違える → `missCount` をインクリメント、ステップはリセットしない（優しい音）
- **クリア条件**: パターンを最後まで完成（`currentStepIndex >= sequence.count`）
- **失敗条件**: なし

#### 音階フィードバック（TASK-022実装済み）

- 正解タップ時: バブル破裂音 + ステップ対応の音階（ド→レ→ミ→…）を同時再生
- パターン完成時: 完成メロディ（音階シーケンス全体を0.45秒間隔で再生）→ 拍手 → 結果画面
- ステップ番号と音階の対応: 0→ド, 1→レ, 2→ミ, 3→ファ, 4→ソ, 5→ラ, 6→シ

#### ゲームロジック実装詳細（TASK-021）
```swift
// PatternGameViewModel.handleTap(bubble:)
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

**注意**: 不正解でもステップはリセットされない（幼児向けの優しい設計）

#### パターン進行
```
例: [赤→青→黄]の場合

ステップ1: 赤をタップ → 「ド♪」
ステップ2: 青をタップ → 「レ♪」
ステップ3: 黄をタップ → 「ミ♪」＋完成メロディ
```

#### 難易度設定

**レベル1（やさしい）**
```
パターン長: 2ステップ
色数: 2色
音階: ド→レ
制限時間: なし
```

**レベル2（ふつう）（TASK-023実装済み）**
```
パターン長: 3ステップ
色数: 3〜4色
音階: ド→レ→ミ
制限時間: なし（MVP）
star2ScoreThreshold: 80
star3ScoreThreshold: 200
totalBubbles: 9
```

**レベル3（むずかしい）（TASK-023実装済み）**
```
パターン長: 4〜5ステップ
色数: 3〜4色
音階: ド→レ→ミ→ファ（4ステップ）またはド→レ→ミ→ファ→ソ（5ステップ）
制限時間: なし（MVP）
複雑なパターン（折り返し・同色再登場・繰り返し要素）
star2ScoreThreshold: 120
star3ScoreThreshold: 280
totalBubbles: 12（4ステップ）または 15（5ステップ）
```

---

### 3. 音階バブルモード

#### サブモードA: フリープレイ（実装済み・TASK-025）

**ゲームフロー**
1. 7つの音階バブル（ド・レ・ミ・ファ・ソ・ラ・シ）が常に画面に表示される
2. タップすると「その音階の音が鳴る」→「バブルが割れる」→「すぐ復活する（エンドレス）」
3. 時間制限なし
4. スコアなし（純粋に音遊び）
5. 終了は戻るボタンのみ

**ルール詳細**
- スコア評価なし
- 自由に音を鳴らして遊ぶモード
- 終了は自分で決める（戻るボタン）
- お題なし・失敗なし

**音階とカラーのマッピング（実装済み）**

| 音階 | 音名 | カラー | ラベル |
|------|------|--------|--------|
| note_do | ド | 赤（.red） | ド |
| note_re | レ | オレンジ（.orange） | レ |
| note_mi | ミ | 黄（.yellow） | ミ |
| note_fa | ファ | 緑（.green） | ファ |
| note_so | ソ | シアン（.cyan） | ソ |
| note_la | ラ | 青（.blue） | ラ |
| note_si | シ | 紫（.purple） | シ |

**バブル配置（実装済み）**
```
上段（y=30%）: ド・レ・ミ（横3等分）
中段（y=55%）: ファ・ソ（横2等分）
下段（y=75%）: ラ・シ（横2等分）
```

**バブル復活ロジック（実装済み）**
```swift
// handleTap(bubble:) の処理フロー
1. bubble.state == .visible 以外は無視
2. audioService.playNote(note:) で音を鳴らす
3. withAnimation(.easeOut) で .popping 状態に遷移
4. GameConstants.bubblePopDuration 後に .hidden に設定
5. 0.2秒後に withAnimation(.easeIn) で .visible に復活（エンドレス）
```
- pop後（`GameConstants.bubblePopDuration` = 200ms）: `.popping` → `.hidden`
- hidden後（0.2秒）: `.hidden` → `.visible`（easeIn アニメーションで出現）
- `.id("\(bubble.id)-\(bubble.state)")` により View が再生成されて出現アニメーションが発火する

#### サブモードB: メロディチャレンジ（実装済み・TASK-026）

**ゲーム概要**
お手本メロディを聴いて、7音階バブルを正しい順番でタップしてメロディを再現するゲーム。

**ゲームフロー**
1. ゲーム開始時にお手本メロディが自動再生される（1.0秒遅延後）
2. お手本再生中はバブルが半透明になり、タップ無効化
3. メロディ再生完了後、ユーザーが音階バブルをタップ
4. 正解 → 次のステップへ進む
5. 不正解 → ミスカウント増加のみ（ステップリセットなし・幼児向け優しい設計）
6. 全ステップ完了 → 完成メロディ再生 → 拍手 → 結果画面

**判定ロジック（TASK-026実装）**
```swift
// MelodyChallengeViewModel.handleTap(bubble:)
func handleTap(bubble: Bubble) {
    guard !isPlayingMelody else { return }   // お手本再生中はタップ無効
    let expectedColor = melodySequence[currentStepIndex]
    if bubble.color == expectedColor {
        // 正解: 音再生 + popアニメーション + スコア加算 + ステップ進める
        currentStepIndex += 1
        if currentStepIndex >= melodySequence.count { completeMelody() }
    } else {
        // 不正解: ミスカウント増加のみ（ステップはリセットしない）
        missCount += 1
    }
}
```

**お手本再生中の制限**
- `isPlayingMelody == true` の間はタップ処理を即 `return` で無効化
- バブルは `opacity(0.5)` で半透明表示し、操作不可を視覚的に伝える
- 「もういちど」ボタンで `replayMelody()` を呼び出し、いつでも再再生可能（`isPlayingMelody == false` のときのみ有効）

**スコア計算**
- `ScoreCalculator.calculatePatternScore(missCount:)` を流用（パターンモードと同じ）
- 正解タップごとに `+10点`（`score += 10`）
- クリア時に `calculatePatternScore(missCount:)` を加算
  - 基本点: 50点
  - ノーミスボーナス: +100点（missCount == 0）

**スター判定**
| スター数 | 条件 |
|---------|------|
| ★3 | ノーミスクリア（`missCount == 0`） |
| ★2 | ミスありで `score >= star2ScoreThreshold` |
| ★1 | それ以外 |

**レベル構成（TASK-026実装済み）**
- レベル1（3音）: 3ステージ（star2: 50、star3: 150）
- レベル2（5音）: 2ステージ（star2: 80、star3: 200）
- レベル3（7音）: 2ステージ（star2: 120、star3: 280）

**ゲームロジック実装（TASK-026）**
```swift
// 音階マッピング（MusicFreePlayViewModelと共通）
red=ド, orange=レ, yellow=ミ, green=ファ, cyan=ソ, blue=ラ, purple=シ

// completeMelody() の処理フロー
1. ScoreCalculator.calculatePatternScore(missCount:) でスコア計算
2. calculateStars(score:star2Threshold:noMiss:) でスター数決定
3. 完成メロディ（melodySequence全体）を再生（isPlayingMelody = true）
4. 再生完了後 → 拍手（applause）
5. 0.5秒後に gameState = .completed → 結果画面遷移
```

#### 難易度設定

**レベル1（やさしい）**
```
音数: 3音
音階範囲: ド〜ファ（使用色: red/orange/yellow/green/cyan のうち3音）
ステージ数: 3ステージ
制限時間: なし
star2ScoreThreshold: 50
star3ScoreThreshold: 150
```

**レベル2（ふつう）**
```
音数: 5音
音階範囲: ド〜ソ（使用色: red/orange/yellow/green/cyan）
ステージ数: 2ステージ
制限時間: なし
star2ScoreThreshold: 80
star3ScoreThreshold: 200
```

**レベル3（むずかしい）**
```
音数: 7音
音階範囲: ド〜シ（1オクターブ・全7音）
ステージ数: 2ステージ
制限時間: なし
star2ScoreThreshold: 120
star3ScoreThreshold: 280
```

---

## スコアリングシステム

### スコア計算

#### 色と数モード（実装済み）
```
基本点: 10点/バブル（GameConstants.correctScore）
減点: 0（幼児向け設計、GameConstants.missScore = 0）
ボーナス:
- ノーミス: +50点（GameConstants.noMissBonus）
- 時間ボーナス: 残り時間 × 1点（時間制限ステージ用）
```

#### パターンモード（実装済み・TASK-021）
```
基本点: 50点/パターン完成（ScoreCalculator.calculatePatternScore()）
ボーナス:
- ノーミス: +100点（missCount == 0）
- 時間ボーナス: 未実装（MVP対象外）
```
実装: `ScoreCalculator.calculatePatternScore(missCount:)`
```swift
func calculatePatternScore(missCount: Int) -> Int {
    let baseScore = 50
    let noMissBonus = (missCount == 0) ? 100 : 0
    return baseScore + noMissBonus
}
```

#### 音階モード（メロディチャレンジ）
```
基本点: 100点/メロディ完成
ボーナス:
- 一発成功: +150点
- 時間ボーナス: 残り時間 × 3点
```

---

## スター評価システム

### 評価基準

#### 基本方針
- スター1つ: クリアできた（最低保証）
- スター2つ: 良い成績
- スター3つ: パーフェクト

#### 具体的な基準

**色と数モード**（実装済み・TASK-014修正後）

### スター判定ロジック（TASK-014修正後）

| スター数 | 条件 |
|---------|------|
| ★3 | ノーミスクリア（`noMiss == true`） |
| ★2 | ミスありで `score >= star2ScoreThreshold` |
| ★1 | それ以外 |

**スコア計算式**: `score = correctCount × 10 + (noMiss ? 50 : 0)`

**star2ScoreThreshold の設定値**:
| ステージID | targetCount | star2ScoreThreshold |
|-----------|------------|---------------------|
| color_1_1 | 2 | 15 |
| color_1_2 | 3 | 20 |
| color_1_3 | 3 | 20 |
| color_1_4 | 2 | 15 |
| color_1_5 | 3 | 20 |

**パターンモード**（実装済み・TASK-021 / TASK-023）

### スター判定ロジック（TASK-021実装）

| スター数 | 条件 |
|---------|------|
| ★3 | ノーミスクリア（`missCount == 0`） |
| ★2 | ミスありで `score >= star2ScoreThreshold`（レベルによって異なる） |
| ★1 | それ以外 |

**スコア計算式**: `score = 50（完成点） + (noMiss ? 100 : 0)（ノーミスボーナス）`

**レベル別スコア閾値**:
| レベル | star2ScoreThreshold | star3ScoreThreshold | 備考 |
|--------|--------------------|--------------------|------|
| レベル1（2〜3ステップ） | 50 | 150 | パターン完成基本点のみで★2到達 |
| レベル2（3ステップ・3〜4色） | 80 | 200 | ある程度ミスを抑える必要あり |
| レベル3（4〜5ステップ・3〜4色） | 120 | 280 | 高難易度・ノーミスに近い精度が必要 |

**レベル1ステージ一覧（world: 1）**:
| ステージID | パターン | ステップ数 | 使用色数 |
|-----------|---------|-----------|---------|
| pattern_1_1 | 赤→青 | 2ステップ | 2色 |
| pattern_1_2 | 青→赤 | 2ステップ | 2色 |
| pattern_1_3 | 赤→青→赤 | 3ステップ | 2色（同色折り返し） |
| pattern_1_4 | 赤→青→黄 | 3ステップ | 3色 |
| pattern_1_5 | 青→黄→赤 | 3ステップ | 3色 |

**レベル2ステージ一覧（world: 2 / TASK-023追加）**:
| ステージID | パターン | ステップ数 | 使用色数 |
|-----------|---------|-----------|---------|
| pattern_2_1 | 赤→青→黄 | 3ステップ | 3色 |
| pattern_2_2 | 黄→赤→青 | 3ステップ | 3色 |
| pattern_2_3 | 青→緑→赤 | 3ステップ | 3色 |
| pattern_2_4 | 緑→黄→青 | 3ステップ | 3色 |
| pattern_2_5 | 赤→黄→緑 | 3ステップ | 3色 |

**レベル3ステージ一覧（world: 3 / TASK-023追加）**:
| ステージID | パターン | ステップ数 | 使用色数 | 特徴 |
|-----------|---------|-----------|---------|-----|
| pattern_3_1 | 赤→青→黄→赤 | 4ステップ | 3色 | 折り返しパターン |
| pattern_3_2 | 青→緑→青→黄 | 4ステップ | 3色 | 同じ色が途中再登場 |
| pattern_3_3 | 黄→赤→青→黄→赤 | 5ステップ | 3色 | 繰り返し要素を含む |
| pattern_3_4 | 赤→青→緑→紫 | 4ステップ | 4色 | 新色（purple）導入 |
| pattern_3_5 | 緑→オレンジ→青→緑→オレンジ | 5ステップ | 4色 | 新色（orange）・複雑な繰り返し |

**音階モード（メロディチャレンジ・TASK-026実装済み）**

| スター数 | 条件 |
|---------|------|
| ★3 | ノーミスクリア（`missCount == 0`） |
| ★2 | ミスありで `score >= star2ScoreThreshold`（レベルによって異なる） |
| ★1 | それ以外 |

**スコア計算式**: `score = 各正解タップ × 10 + calculatePatternScore(missCount:)`
（`calculatePatternScore` = 基本点50 + ノーミスボーナス100）

**レベル別スコア閾値（TASK-026実装済み）**:
| レベル | star2ScoreThreshold | star3ScoreThreshold | 備考 |
|--------|--------------------|--------------------|------|
| レベル1（3音・3ステージ） | 50 | 150 | ノーミスで★3（30+150=180点） |
| レベル2（5音・2ステージ） | 80 | 200 | ノーミスで★3（50+150=200点） |
| レベル3（7音・2ステージ） | 120 | 280 | ノーミスで★3（70+150=220点） |

---

## ステージ進行

### ステージ構成

#### 色と数モード
```
ワールド1（2色）: 5ステージ
ワールド2（3色）: 5ステージ
ワールド3（4色）: 5ステージ
合計: 15ステージ
```

#### パターンモード（TASK-023実装済み）
```
レベル1（2〜3ステップ・2〜3色）: 5ステージ（world: 1）
レベル2（3ステップ・3〜4色）  : 5ステージ（world: 2）
レベル3（4〜5ステップ・3〜4色）: 5ステージ（world: 3）
合計: 15ステージ
```

**連続進行ロジック（PatternModeView.allStages）**:
- `Stage.patternLevel1Stages + Stage.patternLevel2Stages + Stage.patternLevel3Stages` を連結した全15ステージ配列
- `ResultViewModel.findNextStage(after:)` が連結配列内で現在のステージを検索し、次のステージを返す
- レベル1最終ステージ（pattern_1_5）クリア後、自動的にレベル2先頭（pattern_2_1）へ進む
- レベル2最終ステージ（pattern_2_5）クリア後、自動的にレベル3先頭（pattern_3_1）へ進む
- レベル3最終ステージ（pattern_3_5）クリア後は次ステージなし（「次へ」ボタン非表示）

#### 音階モード（メロディチャレンジ・TASK-026実装済み）
```
レベル1（3音）: 3ステージ（world: 1）
レベル2（5音）: 2ステージ（world: 2）
レベル3（7音）: 2ステージ（world: 3）
合計: 7ステージ（MVP）
```

**連続進行ロジック（ResultViewModel対応済み・TASK-026）**:
- `Stage.musicLevel1Stages + Stage.musicLevel2Stages + Stage.musicLevel3Stages` を連結した全ステージ配列
- `ResultViewModel.findNextStage(after:)` が `.music` ケースを明示的に処理
- レベル1最終ステージ（music_1_3）クリア後、自動的にレベル2先頭（music_2_1）へ進む
- レベル2最終ステージ（music_2_2）クリア後、自動的にレベル3先頭（music_3_1）へ進む
- レベル3最終ステージ（music_3_2）クリア後は次ステージなし（「次へ」ボタン非表示）

### 解放条件
- 最初: 各モードのワールド1のみプレイ可能
- ワールド2: ワールド1を3ステージクリア
- ワールド3: ワールド2を3ステージクリア

---

## ゲームバランス

### 難易度曲線
```
最初: 非常に簡単（成功体験）
  ↓
中盤: 徐々に難しく（学習曲線）
  ↓
後半: 適度な挑戦（達成感）
```

### 幼児向け配慮
- **失敗なし設計**: 何度でも挑戦可能
- **ポジティブフィードバック**: 間違えても怒らない
- **適度な長さ**: 1プレイ1〜2分
- **飽きない工夫**: バリエーション豊富

---

## バブル挙動

### 出現パターン
```
パターンA: 一斉出現
- 全バブルが同時に出現
- レベル1〜2で使用

パターンB: 順次出現
- 一定間隔で追加出現
- レベル3で使用
- 間隔: 3秒ごと
```

### 配置
```
ランダム配置:
- 画面内のランダム位置
- 重なり防止
- 端から十分な余白
```

### 動き（オプション）
```
ふわふわアニメーション:
- ゆっくり上下移動
- 振幅: ±10pt
- 周期: 2〜3秒
- レベル3で有効化（難易度アップ）
```

---

## 特殊演出

### パーフェクトクリア
- 全てノーミスでクリア
- 特別なエフェクト
- ボーナススコア

### 連続クリア
- 3ステージ連続クリア
- 「すごいね！」メッセージ
- 特別なアニメーション

---

## クリア画面のボイス再生タイミング

クリア画面（ResultView）のアニメーションシーケンス中に、スター数に応じてボイスを再生する。

### ボイス再生仕様（実装済み・TASK-020）

| タイミング | 条件 | 再生ボイス | ファイル名 |
|-----------|------|-----------|-----------|
| ★2 表示時 | `finalStars >= 2` | `voiceGreat`（すごいね！） | `voice_great.mp3` |
| ★3 表示時 | `finalStars >= 3` | `voiceWellDone`（よくできたね！） | `voice_well_done.mp3` |
| 褒めメッセージ表示時 | 常に | `voiceYay`（やったー！） | `voice_yay.mp3` |

### 注意事項
- ★1（ミスあり）の場合はボイスなし（効果音 `correct.mp3` のみ再生）
- ★2・★3 の場合も効果音 `correct.mp3` は同時に再生される（ボイスと競合しない）
- ボイス再生は `AudioService.shared.playVoice()` を使用（`playSound()` とは別チャンネル）

### 実装箇所
- `ResultViewModel.startAnimationSequence()` 内
- `AudioService.shared.playVoice(named: SoundFiles.voiceGreat/voiceWellDone/voiceYay)` の呼び出し

---

## チュートリアル（オプション）

### 初回プレイ時
```
1. 簡単な説明表示
2. 実際にタップさせる
3. クリア体験
4. 褒める
```

### スキップ可能
- 2回目以降は自動スキップ
- 設定から再表示可能

---

---

## ステージ進捗保存ロジック

### 概要
クリア時に StageResult を upsert 方式で保存し、ベストスコアとプレイ回数を管理する。

### 保存タイミング
```
ResultViewModel.onAppear()
  → saveProgress()
    → StorageService.saveStageResult(_:for:)
      → UserData.colorNumberProgress を更新して保存
```

### StageResult upsert ルール
```
1. stageId で ModeProgress.stages を検索
2. 既存レコードが存在する場合:
   - stars = max(既存.stars, 新規.stars)   // ベストスターを保持
   - score = max(既存.score, 新規.score)   // ベストスコアを保持
   - playCount = 既存.playCount + 1        // プレイ回数を累積
   - cleared = 既存.cleared || 新規.cleared
   - lastPlayedAt = 新規.lastPlayedAt
3. 既存レコードが存在しない場合:
   - playCount = 1 で新規追加
```

### ModeProgress.highScore の更新
- 保存時に `max(既存.highScore, 新規.score)` で常に最大値を保持
- 全ステージにわたるモード最高スコアとして機能

### 実装の対応関係
| ロジック | 実装箇所 |
|---------|---------|
| upsert処理 | StorageService.saveStageResult(_:for:) |
| ViewModel からの呼び出し | ResultViewModel.saveProgress() |
| onAppear での実行 | ResultViewModel.onAppear() |
| データモデル | UserData.swift: StageResult / ModeProgress |

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-06 | メロディチャレンジモードのゲームデザインを追記（TASK-026） | Claude |
| 2026-03-06 | フリープレイモード仕様を追記（音階×カラーマッピング・バブル配置・復活ロジック） | Claude |
| 2026-03-04 | TASK-023: パターン認識モードのレベル2・3構成と全ステージ進行ロジックを追記（TASK-023） | Claude |
| 2026-03-04 | TASK-022: パターン認識モードの音階フィードバック詳細を追記（正解タップ時・完成時・ステップ→音階マッピング） | Claude |
| 2026-03-04 | TASK-021: パターン認識モードの実装内容を追記（スコア計算式・スター判定・ゲームロジック・レベル1ステージ一覧） | Claude |
| 2026-03-04 | TASK-020: クリア画面のボイス再生タイミング仕様を追記（★2/★3/褒めメッセージ） | Claude |
| 2026-03-01 | TASK-014: スター判定ロジックを修正（ノーミス=★3、star2Threshold見直し） | Claude |
| 2026-03-01 | ステージ進捗保存ロジック（StageResult upsert方式）を追記 | Claude |
| 2026-02-28 | 色と数モードMVP実装に合わせスコア・スター基準を具体化 | Claude |
| YYYY-MM-DD | 初版作成 | - |
