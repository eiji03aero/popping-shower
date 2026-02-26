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

#### ステージ1-3〜1-5
```
同様のパターンで2ステップのバリエーション
```

---

### ワールド2: 3ステップパターン（ふつう）

#### ステージ2-1
```json
{
  "id": "pattern_2_1",
  "world": 2,
  "stage": 1,
  "level": 2,
  "title": "赤→青→黄",
  "pattern": ["red", "blue", "yellow"],
  "notes": ["C", "D", "E"],
  "totalBubbles": 9,
  "colors": ["red", "blue", "yellow"],
  "timeLimit": 60,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:2",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ2-2
```json
{
  "id": "pattern_2_2",
  "world": 2,
  "stage": 2,
  "level": 2,
  "title": "黄→赤→青",
  "pattern": ["yellow", "red", "blue"],
  "notes": ["E", "C", "D"],
  "totalBubbles": 9,
  "colors": ["red", "blue", "yellow"],
  "timeLimit": 60,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:2",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ2-3〜2-5
```
3ステップのバリエーション
```

---

### ワールド3: 4ステップパターン（むずかしい）

#### ステージ3-1
```json
{
  "id": "pattern_3_1",
  "world": 3,
  "stage": 1,
  "level": 3,
  "title": "赤→青→赤→黄",
  "pattern": ["red", "blue", "red", "yellow"],
  "notes": ["C", "D", "C", "E"],
  "totalBubbles": 12,
  "colors": ["red", "blue", "yellow"],
  "timeLimit": 45,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:3",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ3-2〜3-5
```
4〜5ステップの複雑なパターン
同じ色が複数回登場するパターンも含む
```

---

## 音階バブルモード

### ワールド1: 3音メロディ（やさしい）

#### ステージ1-1: ドレミ
```json
{
  "id": "music_1_1",
  "world": 1,
  "stage": 1,
  "level": 1,
  "title": "ドレミ",
  "melody": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "E", "duration": 0.5}
  ],
  "availableNotes": ["C", "D", "E", "F", "G"],
  "totalBubbles": 7,
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:2",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ1-2: ミレド
```json
{
  "id": "music_1_2",
  "world": 1,
  "stage": 2,
  "level": 1,
  "title": "ミレド",
  "melody": [
    {"pitch": "E", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "C", "duration": 0.5}
  ],
  "availableNotes": ["C", "D", "E", "F", "G"],
  "totalBubbles": 7,
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:2",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ1-3: ドミソ
```json
{
  "id": "music_1_3",
  "world": 1,
  "stage": 3,
  "level": 1,
  "title": "ドミソ",
  "melody": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "E", "duration": 0.5},
    {"pitch": "G", "duration": 0.5}
  ],
  "availableNotes": ["C", "D", "E", "F", "G"],
  "totalBubbles": 7,
  "timeLimit": null,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:2",
    "star3": "maxMistakes:0"
  }
}
```

---

### ワールド2: 5音メロディ（ふつう）

#### ステージ2-1: チューリップ
```json
{
  "id": "music_2_1",
  "world": 2,
  "stage": 1,
  "level": 2,
  "title": "チューリップ",
  "melody": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "E", "duration": 0.5},
    {"pitch": "C", "duration": 0.5},
    {"pitch": "E", "duration": 0.5}
  ],
  "availableNotes": ["C", "D", "E", "F", "G"],
  "totalBubbles": 9,
  "timeLimit": 60,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:3",
    "star3": "maxMistakes:0"
  }
}
```

#### ステージ2-2〜2-5
```
5音の簡単な童謡のフレーズ
```

---

### ワールド3: 7音メロディ（むずかしい）

#### ステージ3-1: きらきら星
```json
{
  "id": "music_3_1",
  "world": 3,
  "stage": 1,
  "level": 3,
  "title": "きらきら星",
  "melody": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "C", "duration": 0.5},
    {"pitch": "G", "duration": 0.5},
    {"pitch": "G", "duration": 0.5},
    {"pitch": "A", "duration": 0.5},
    {"pitch": "A", "duration": 0.5},
    {"pitch": "G", "duration": 1.0}
  ],
  "availableNotes": ["C", "D", "E", "F", "G", "A", "B"],
  "totalBubbles": 12,
  "timeLimit": 45,
  "starThresholds": {
    "star1": 0,
    "star2": "maxMistakes:4",
    "star3": "maxMistakes:0"
  }
}
```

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
| YYYY-MM-DD | 初版作成 | - |
