# データ設計書（Data Specification）

## 概要
Popping Showerで扱うデータ構造と永続化の仕様

---

## データモデル

### 1. ユーザー設定（UserSettings）
```typescript
interface UserSettings {
  parentPhotos: ParentPhoto[];      // 両親の写真
  soundVolume: number;               // 音量 (0.0 - 1.0)
  selectedDifficulty: Difficulty;    // 難易度
  createdAt: Date;
  updatedAt: Date;
}
```

### 2. 両親写真（ParentPhoto）
```typescript
interface ParentPhoto {
  id: string;                        // 一意なID
  imageUri: string;                  // 画像のURI
  parentType: 'father' | 'mother';   // パパ or ママ
  createdAt: Date;
}
```

### 3. ゲーム進捗（GameProgress）
```typescript
interface GameProgress {
  colorNumberMode: ModeProgress;     // 色と数モードの進捗
  patternMode: ModeProgress;         // パターンモードの進捗
  musicMode: ModeProgress;           // 音階モードの進捗
  updatedAt: Date;
}
```

### 4. モード進捗（ModeProgress）
```typescript
interface ModeProgress {
  stages: StageResult[];             // 各ステージの結果
  currentStageIndex: number;         // 現在のステージ
  highScore: number;                 // 最高スコア
}
```

### 5. ステージ結果（StageResult）
```typescript
interface StageResult {
  stageId: string;                   // ステージID
  stars: number;                     // 獲得スター数 (0-3)
  score: number;                     // スコア
  cleared: boolean;                  // クリア済みか
  playCount: number;                 // プレイ回数
  bestTime: number;                  // 最短クリア時間（秒）
  lastPlayedAt: Date;
}
```

### 6. ステージ定義（StageDefinition）

**実装済み: Stage struct（色と数モード）**
```swift
struct Stage {
  id: String                    // "color_1_1" 形式
  world: Int
  stageNumber: Int
  mode: GameMode
  title: String
  targetColor: BubbleColor
  targetCount: Int
  availableColors: [BubbleColor]
  totalBubbles: Int
  timeLimit: Int?                // nil = 無制限
  star2ScoreThreshold: Int
  star3ScoreThreshold: Int
}
// レベル1: Stage.colorNumberLevel1Stages（5ステージ）
```

```typescript
// 色と数モード（型定義参考）
interface ColorNumberStage {
  id: string;
  level: number;                     // レベル (1-3)
  targetColor: string;               // 対象の色
  targetCount: number;               // 対象の個数
  totalBubbles: number;              // 総バブル数
  colors: string[];                  // 使用する色の配列
  timeLimit?: number;                // 制限時間（秒、オプション）
}

// パターンモード
interface PatternStage {
  id: string;
  level: number;
  pattern: string[];                 // パターン配列 ['red', 'blue', 'yellow']
  notes: string[];                   // 対応する音階 ['C', 'D', 'E']
  timeLimit?: number;
}

// 音階モード
interface MusicStage {
  id: string;
  level: number;
  melody: Note[];                    // メロディ定義
  timeLimit?: number;
}

interface Note {
  pitch: string;                     // 音階 ('C', 'D', 'E', etc.)
  duration: number;                  // 長さ（秒）
}
```

---

## ローカルストレージ構造

### AsyncStorage / UserDefaults のキー設計
```
Keys:
- user_settings          : UserSettings (JSON)
- game_progress          : GameProgress (JSON)
- parent_photos          : ParentPhoto[] (JSON)
- stage_definitions      : StageDefinition[] (JSON) ※アプリ内定義の可能性あり
```

### データサイズ見積もり
- UserSettings: ~1KB
- GameProgress: ~10KB
- ParentPhotos: ~100KB/枚 × 最大10枚 = ~1MB
- 合計想定: ~2MB以内

---

## 画像データの保存形式

### 写真の保存
- **フォーマット**: JPEG
- **解像度**: 最大 1024x1024 にリサイズ
- **圧縮率**: 80%
- **保存場所**: アプリのドキュメントディレクトリ
- **ファイル名**: `parent_photo_{id}.jpg`

### デフォルト画像
- 写真未登録時に表示する画像
- アセットに含める
- かわいいイラスト（動物やキャラクター）

---

## ステージ・レベルデータ

### 色と数モード - ステージ定義例
```json
[
  {
    "id": "color_number_1_1",
    "level": 1,
    "targetColor": "red",
    "targetCount": 2,
    "totalBubbles": 5,
    "colors": ["red", "blue"],
    "timeLimit": 30
  },
  {
    "id": "color_number_1_2",
    "level": 1,
    "targetColor": "blue",
    "targetCount": 3,
    "totalBubbles": 6,
    "colors": ["red", "blue"],
    "timeLimit": 30
  }
]
```

### パターンモード - ステージ定義例
```json
[
  {
    "id": "pattern_1_1",
    "level": 1,
    "pattern": ["red", "blue"],
    "notes": ["C", "D"],
    "timeLimit": 30
  },
  {
    "id": "pattern_1_2",
    "level": 1,
    "pattern": ["red", "blue", "yellow"],
    "notes": ["C", "D", "E"],
    "timeLimit": 40
  }
]
```

### 音階モード - メロディ定義例
```json
[
  {
    "id": "music_1_1",
    "level": 1,
    "melody": [
      {"pitch": "C", "duration": 0.5},
      {"pitch": "D", "duration": 0.5},
      {"pitch": "E", "duration": 0.5}
    ],
    "timeLimit": 30
  }
]
```

---

## データマイグレーション

### バージョン管理
```typescript
interface DataVersion {
  version: string;                   // "1.0.0"
  migratedAt: Date;
}
```

### マイグレーション方針
- アプリバージョンアップ時のデータ変換処理
- 互換性の維持
- ロールバック対策

---

## バックアップ・リストア

### 現状の方針
- [ ] iCloudバックアップに含める
- [ ] 手動エクスポート機能は不要
- [ ] データリセット機能を設定画面に用意

---

## データ検証

### 必須チェック
- [ ] 写真データの破損チェック
- [ ] JSON パースエラーのハンドリング
- [ ] デフォルト値の設定

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-02-28 | Stage/Bubble 実装に合わせ色と数モードのデータ構造を追記 | Claude |
| YYYY-MM-DD | 初版作成 | - |
