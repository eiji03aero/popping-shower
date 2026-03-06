# ステージ・レベル設計書

## 概要
各モードの具体的なステージ構成とレベルデータ

---

## 色と数の認識モード

### ワールド1: 2色チャレンジ（やさしい）

#### ステージ1-1
```json
{
  "id": "color_1_1",
  "world": 1,
  "stage": 1,
  "level": 1,
  "title": "赤を見つけよう",
  "targetColor": "red",
  "targetCount": 2,
  "totalBubbles": 5,
  "colors": ["red", "blue"],
  "colorDistribution": {
    "red": 2,
    "blue": 3
  },
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": 50,
    "star3": 100
  }
}
```

#### ステージ1-2
```json
{
  "id": "color_1_2",
  "world": 1,
  "stage": 2,
  "level": 1,
  "title": "青を見つけよう",
  "targetColor": "blue",
  "targetCount": 3,
  "totalBubbles": 6,
  "colors": ["red", "blue"],
  "colorDistribution": {
    "red": 3,
    "blue": 3
  },
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": 60,
    "star3": 120
  }
}
```

#### ステージ1-3
```json
{
  "id": "color_1_3",
  "world": 1,
  "stage": 3,
  "level": 1,
  "title": "赤を3つ",
  "targetColor": "red",
  "targetCount": 3,
  "totalBubbles": 7,
  "colors": ["red", "blue"],
  "colorDistribution": {
    "red": 3,
    "blue": 4
  },
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": 70,
    "star3": 140
  }
}
```

#### ステージ1-4
```json
{
  "id": "color_1_4",
  "world": 1,
  "stage": 4,
  "level": 1,
  "title": "青を2つ",
  "targetColor": "blue",
  "targetCount": 2,
  "totalBubbles": 6,
  "colors": ["red", "blue"],
  "colorDistribution": {
    "red": 4,
    "blue": 2
  },
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": 50,
    "star3": 100
  }
}
```

#### ステージ1-5
```json
{
  "id": "color_1_5",
  "world": 1,
  "stage": 5,
  "level": 1,
  "title": "赤を4つ",
  "targetColor": "red",
  "targetCount": 4,
  "totalBubbles": 8,
  "colors": ["red", "blue"],
  "colorDistribution": {
    "red": 4,
    "blue": 4
  },
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": 80,
    "star3": 160
  }
}
```

---

### ワールド2: 3色チャレンジ（ふつう）

#### ステージ2-1
```json
{
  "id": "color_2_1",
  "world": 2,
  "stage": 1,
  "level": 2,
  "title": "黄色を見つけよう",
  "targetColor": "yellow",
  "targetCount": 3,
  "totalBubbles": 9,
  "colors": ["red", "blue", "yellow"],
  "colorDistribution": {
    "red": 3,
    "blue": 3,
    "yellow": 3
  },
  "timeLimit": 60,
  "starThresholds": {
    "star1": 0,
    "star2": 80,
    "star3": 150
  }
}
```

#### ステージ2-2〜2-5
```
同様のパターンで作成
- 対象色を変える
- 個数を3〜5個で変化
- 総バブル数を9〜12個
```

---

### ワールド3: 4色チャレンジ（むずかしい）

#### ステージ3-1
```json
{
  "id": "color_3_1",
  "world": 3,
  "stage": 1,
  "level": 3,
  "title": "緑を見つけよう",
  "targetColor": "green",
  "targetCount": 5,
  "totalBubbles": 15,
  "colors": ["red", "blue", "yellow", "green"],
  "colorDistribution": {
    "red": 4,
    "blue": 3,
    "yellow": 3,
    "green": 5
  },
  "timeLimit": 45,
  "appearPattern": "sequential",
  "initialBubbles": 8,
  "additionalInterval": 3,
  "starThresholds": {
    "star1": 0,
    "star2": 100,
    "star3": 200
  }
}
```

---

## パターン認識モード

### ワールド1: 2ステップパターン（やさしい）

#### ステージ1-1
```json
{
  "id": "pattern_1_1",
  "world": 1,
  "stage": 1,
  "level": 1,
  "title": "赤→青",
  "pattern": ["red", "blue"],
  "notes": ["C", "D"],
  "totalBubbles": 6,
  "colors": ["red", "blue"],
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:1",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ1-2
```json
{
  "id": "pattern_1_2",
  "world": 1,
  "stage": 2,
  "level": 1,
  "title": "青→赤",
  "pattern": ["blue", "red"],
  "notes": ["D", "C"],
  "totalBubbles": 6,
  "colors": ["red", "blue"],
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:1",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ1-3
```json
{
  "id": "pattern_1_3",
  "world": 1,
  "stage": 3,
  "level": 1,
  "title": "じゅんばんにタップ",
  "patternSequence": ["red", "blue", "red"],
  "availableColors": ["red", "blue"],
  "totalBubbles": 6,
  "colorDistribution": { "red": 3, "blue": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```
- 赤→青→赤 の3ステップ（先頭色が末尾に再登場するパターン）。

#### ステージ1-4
```json
{
  "id": "pattern_1_4",
  "world": 1,
  "stage": 4,
  "level": 1,
  "title": "じゅんばんにタップ",
  "patternSequence": ["red", "blue", "yellow"],
  "availableColors": ["red", "blue", "yellow"],
  "totalBubbles": 9,
  "colorDistribution": { "red": 3, "blue": 3, "yellow": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```
- 赤→青→黄 の3ステップ（3色への拡張ステージ）。

#### ステージ1-5
```json
{
  "id": "pattern_1_5",
  "world": 1,
  "stage": 5,
  "level": 1,
  "title": "じゅんばんにタップ",
  "patternSequence": ["blue", "yellow", "red"],
  "availableColors": ["blue", "yellow", "red"],
  "totalBubbles": 9,
  "colorDistribution": { "blue": 3, "yellow": 3, "red": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```
- 青→黄→赤 の3ステップ（3色バリエーション・ワールド1の締めくくり）。

---

### ワールド2: 3ステップパターン（ふつう）

特徴: 3色・3ステップの固定パターン。時間制限なし。star2: 80点以上、star3: 200点以上。

#### ステージ2-1
```json
{
  "id": "pattern_2_1",
  "world": 2,
  "stage": 1,
  "level": 2,
  "title": "みっつのじゅんばん",
  "patternSequence": ["red", "blue", "yellow"],
  "availableColors": ["red", "blue", "yellow"],
  "totalBubbles": 9,
  "colorDistribution": { "red": 3, "blue": 3, "yellow": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

#### ステージ2-2
```json
{
  "id": "pattern_2_2",
  "world": 2,
  "stage": 2,
  "level": 2,
  "title": "みっつのじゅんばん",
  "patternSequence": ["yellow", "red", "blue"],
  "availableColors": ["yellow", "red", "blue"],
  "totalBubbles": 9,
  "colorDistribution": { "yellow": 3, "red": 3, "blue": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

#### ステージ2-3
```json
{
  "id": "pattern_2_3",
  "world": 2,
  "stage": 3,
  "level": 2,
  "title": "みっつのじゅんばん",
  "patternSequence": ["blue", "green", "red"],
  "availableColors": ["blue", "green", "red"],
  "totalBubbles": 9,
  "colorDistribution": { "blue": 3, "green": 3, "red": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

#### ステージ2-4
```json
{
  "id": "pattern_2_4",
  "world": 2,
  "stage": 4,
  "level": 2,
  "title": "みっつのじゅんばん",
  "patternSequence": ["green", "yellow", "blue"],
  "availableColors": ["green", "yellow", "blue"],
  "totalBubbles": 9,
  "colorDistribution": { "green": 3, "yellow": 3, "blue": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

#### ステージ2-5
```json
{
  "id": "pattern_2_5",
  "world": 2,
  "stage": 5,
  "level": 2,
  "title": "みっつのじゅんばん",
  "patternSequence": ["red", "yellow", "green"],
  "availableColors": ["red", "yellow", "green"],
  "totalBubbles": 9,
  "colorDistribution": { "red": 3, "yellow": 3, "green": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

---

### ワールド3: 4〜5ステップパターン（むずかしい）

特徴: 3〜4色・4〜5ステップのパターン。同じ色が複数回登場する折り返し・繰り返しパターンを含む。時間制限なし。star2: 120点以上、star3: 280点以上。

#### ステージ3-1（4ステップ・3色・折り返し）
```json
{
  "id": "pattern_3_1",
  "world": 3,
  "stage": 1,
  "level": 3,
  "title": "ながいじゅんばん",
  "patternSequence": ["red", "blue", "yellow", "red"],
  "availableColors": ["red", "blue", "yellow"],
  "totalBubbles": 12,
  "colorDistribution": { "red": 4, "blue": 4, "yellow": 4 },
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- 赤→青→黄→赤 の折り返しパターン。先頭の色（赤）が末尾に再登場する。

#### ステージ3-2（4ステップ・3色・途中折り返し）
```json
{
  "id": "pattern_3_2",
  "world": 3,
  "stage": 2,
  "level": 3,
  "title": "ながいじゅんばん",
  "patternSequence": ["blue", "green", "blue", "yellow"],
  "availableColors": ["blue", "green", "yellow"],
  "totalBubbles": 12,
  "colorDistribution": { "blue": 4, "green": 4, "yellow": 4 },
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- 青→緑→青→黄 のパターン。同じ色（青）が途中で再登場する難しいパターン。

#### ステージ3-3（5ステップ・3色・繰り返し）
```json
{
  "id": "pattern_3_3",
  "world": 3,
  "stage": 3,
  "level": 3,
  "title": "ながいじゅんばん",
  "patternSequence": ["yellow", "red", "blue", "yellow", "red"],
  "availableColors": ["yellow", "red", "blue"],
  "totalBubbles": 15,
  "colorDistribution": { "yellow": 5, "red": 5, "blue": 5 },
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- 黄→赤→青→黄→赤 の5ステップ繰り返しパターン。最初の2色が末尾に再び登場する。

#### ステージ3-4（4ステップ・4色・新色導入）
```json
{
  "id": "pattern_3_4",
  "world": 3,
  "stage": 4,
  "level": 3,
  "title": "ながいじゅんばん",
  "patternSequence": ["red", "blue", "green", "purple"],
  "availableColors": ["red", "blue", "green", "purple"],
  "totalBubbles": 12,
  "colorDistribution": { "red": 3, "blue": 3, "green": 3, "purple": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- 赤→青→緑→紫 の4色新色導入パターン。初登場の紫（purple）を使用。

#### ステージ3-5（5ステップ・4色・複雑な繰り返し）
```json
{
  "id": "pattern_3_5",
  "world": 3,
  "stage": 5,
  "level": 3,
  "title": "ながいじゅんばん",
  "patternSequence": ["green", "orange", "blue", "green", "orange"],
  "availableColors": ["green", "orange", "blue", "yellow"],
  "totalBubbles": 15,
  "colorDistribution": { "green": 4, "orange": 4, "blue": 4, "yellow": 3 },
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- 緑→オレンジ→青→緑→オレンジ の5ステップ複雑繰り返し。新色オレンジ（orange）を使用し、最初の2色が末尾に再登場するパターン。

---

## 音階バブルモード（メロディチャレンジ）

実装済み（TASK-026）。`patternSequence: [BubbleColor]` を音階シーケンスとして流用。
バブルは7音階を固定配置（上段: ド・レ・ミ、中段: ファ・ソ、下段: ラ・シ）。

### 音階マッピング（BubbleColor → 音階）

| BubbleColor | 音階 | 音名（英語） | 音声ファイル |
|-------------|------|-------------|------------|
| .red | ド | C | note_do |
| .orange | レ | D | note_re |
| .yellow | ミ | E | note_mi |
| .green | ファ | F | note_fa |
| .cyan | ソ | G | note_so |
| .blue | ラ | A | note_la |
| .purple | シ | B | note_si |

---

### レベル1: 3音メロディ（やさしい）

特徴: 3音・時間制限なし。star2: 50点以上、star3: 150点以上（ノーミス = 30+150=180点）。

#### ステージ music_1_1: ド・レ・ミ
```json
{
  "id": "music_1_1",
  "world": 1,
  "stageNumber": 1,
  "mode": "music",
  "title": "ド・レ・ミ",
  "patternSequence": [".red", ".orange", ".yellow"],
  "melodyNotes": ["ド", "レ", "ミ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```

#### ステージ music_1_2: ド・ミ・ソ
```json
{
  "id": "music_1_2",
  "world": 1,
  "stageNumber": 2,
  "mode": "music",
  "title": "ド・ミ・ソ",
  "patternSequence": [".red", ".yellow", ".cyan"],
  "melodyNotes": ["ド", "ミ", "ソ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```

#### ステージ music_1_3: レ・ミ・ファ
```json
{
  "id": "music_1_3",
  "world": 1,
  "stageNumber": 3,
  "mode": "music",
  "title": "レ・ミ・ファ",
  "patternSequence": [".orange", ".yellow", ".green"],
  "melodyNotes": ["レ", "ミ", "ファ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 50,
  "star3ScoreThreshold": 150
}
```

---

### レベル2: 5音メロディ（ふつう）

特徴: 5音・時間制限なし。star2: 80点以上、star3: 200点以上（ノーミス = 50+150=200点）。

#### ステージ music_2_1: ド〜ソ
```json
{
  "id": "music_2_1",
  "world": 2,
  "stageNumber": 1,
  "mode": "music",
  "title": "ド〜ソ",
  "patternSequence": [".red", ".orange", ".yellow", ".green", ".cyan"],
  "melodyNotes": ["ド", "レ", "ミ", "ファ", "ソ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```

#### ステージ music_2_2: チューリップ
```json
{
  "id": "music_2_2",
  "world": 2,
  "stageNumber": 2,
  "mode": "music",
  "title": "チューリップ",
  "patternSequence": [".red", ".orange", ".yellow", ".red", ".yellow"],
  "melodyNotes": ["ド", "レ", "ミ", "ド", "ミ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 80,
  "star3ScoreThreshold": 200
}
```
- ド→レ→ミ→ド→ミ のパターン（チューリップ風）。同じ色が複数回登場する。

---

### レベル3: 7音メロディ（むずかしい）

特徴: 7音・時間制限なし。star2: 120点以上、star3: 280点以上（ノーミス = 70+150=220点）。

#### ステージ music_3_1: 全音階
```json
{
  "id": "music_3_1",
  "world": 3,
  "stageNumber": 1,
  "mode": "music",
  "title": "全音階",
  "patternSequence": [".red", ".orange", ".yellow", ".green", ".cyan", ".blue", ".purple"],
  "melodyNotes": ["ド", "レ", "ミ", "ファ", "ソ", "ラ", "シ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- ド→レ→ミ→ファ→ソ→ラ→シ の7音を順番通りに全部タップする。

#### ステージ music_3_2: きらきら星
```json
{
  "id": "music_3_2",
  "world": 3,
  "stageNumber": 2,
  "mode": "music",
  "title": "きらきら星",
  "patternSequence": [".red", ".red", ".cyan", ".cyan", ".blue", ".blue", ".cyan"],
  "melodyNotes": ["ド", "ド", "ソ", "ソ", "ラ", "ラ", "ソ"],
  "availableColors": ["全7音階"],
  "totalBubbles": 7,
  "timeLimit": null,
  "star2ScoreThreshold": 120,
  "star3ScoreThreshold": 280
}
```
- ド→ド→ソ→ソ→ラ→ラ→ソ のきらきら星風パターン。同じ音が連続するため難易度高め。

---

## 難易度曲線

### 学習曲線の設計
```
ワールド1（ステージ1-5）:
- 非常に簡単
- 基本操作の習得
- 必ず成功できる

ワールド2（ステージ6-10）:
- 徐々に難しく
- 少し考える必要あり
- 時間制限導入

ワールド3（ステージ11-15）:
- 適度な挑戦
- 集中力が必要
- やりごたえあり
```

---

## ステージ解放条件

### 基本ルール
```
ワールド1: 最初から全て開放
ワールド2: ワールド1を3ステージクリア
ワールド3: ワールド2を3ステージクリア
```

### リプレイ
- クリア済みステージは何度でもプレイ可能
- より高いスターを目指せる

---

## 今後の拡張

### 追加ステージ案
- [ ] ワールド4以降の追加
- [ ] 季節限定ステージ
- [ ] スペシャルチャレンジ

### データ追加方針
- JSONファイルで管理
- 動的にステージ追加可能
- アップデートで新ステージ配信

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-06 | 音階バブルモード（メロディチャレンジ）のレベル設計を追記（TASK-026） | Claude |
| 2026-03-04 | パターン認識モードのレベル2・3ステージデータを追記（TASK-023） | Claude |
| YYYY-MM-DD | 初版作成 | - |
