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
  selectedDifficulty: Difficulty;    // 難易度（MVPでは未実装）
  createdAt: Date;
  updatedAt: Date;
}
```

**実装済み: UserData（UserData.swift）**
```swift
struct UserData: Codable {
  var parentPhotos: [ParentPhoto]             // 両親の写真
  var soundVolume: Double                     // 音量 (0.0 - 1.0)
  var colorNumberProgress: ModeProgress       // 色と数モードの進捗（decodeIfPresent で後方互換）
  var patternProgress: ModeProgress           // パターン認識モードの進捗（TASK-021追加、decodeIfPresent で後方互換）
  static let `default` = UserData(parentPhotos: [], soundVolume: 1.0, colorNumberProgress: .initial, patternProgress: .initial)
}
```

**後方互換の仕組み（TASK-021追加）**
- `patternProgress` は `Decodable` の `init(from:)` 内で `decodeIfPresent` を使用
- 既存の保存データに `patternProgress` キーが存在しない場合は `.initial`（空の進捗）がデフォルト値として使われる
- これにより、アプリアップデート後も既存ユーザーのデータが失われない

### 2. 両親写真（ParentPhoto）
```typescript
interface ParentPhoto {
  id: string;                        // 一意なID
  imageUri: string;                  // 画像のURI（Swift実装では imageFileName）
  parentType: 'father' | 'mother';   // パパ or ママ
  createdAt: Date;
}
```

**実装済み: ParentPhoto / ParentType（UserData.swift）**
```swift
enum ParentType: String, Codable, CaseIterable {
  case father = "father"
  case mother = "mother"
}

struct ParentPhoto: Codable, Equatable {
  let id: String
  let imageFileName: String        // ドキュメントディレクトリ内のファイル名（parent_photo_{id}.jpg）
  let parentType: ParentType
  let createdAt: Date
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

**実装済み: StageResult（UserData.swift）**
```swift
struct StageResult: Codable, Equatable {
  let stageId: String         // ステージID（例: "color_1_1"）
  var stars: Int              // 獲得スター数 (0-3)、ベストを保持
  var score: Int              // スコア、ベストを保持
  var cleared: Bool           // クリア済みか
  var playCount: Int          // プレイ回数（累積）
  var lastPlayedAt: Date      // 最終プレイ日時
}
```

**実装済み: ModeProgress（UserData.swift）**
```swift
struct ModeProgress: Codable, Equatable {
  var stages: [StageResult]         // 各ステージの結果（stageId をキーに upsert）
  var currentStageIndex: Int        // 現在のステージインデックス
  var highScore: Int                // 最高スコア（常に最大値を保持）

  static let initial = ModeProgress(stages: [], currentStageIndex: 0, highScore: 0)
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

**実装済み: StorageService（StorageService.swift）**
- `Keys.userSettings = "user_settings"` で UserData を JSON エンコードして保存
- `saveUserData(_:)`: JSONEncoder で UserData をエンコードし UserDefaults に保存
- `loadUserData()`: UserDefaults から取得し JSONDecoder でデコード。データなし・失敗時は `UserData.default` を返す
- `saveStageResult(_:for:)`: upsert方式でステージ結果を保存。stageId をキーに検索し、存在する場合は stars・score を `max()` でベストを保持、playCount を +1。存在しない場合は新規追加
  - 対応モード: `.colorNumber`（`colorNumberProgress`）、`.pattern`（`patternProgress`）（TASK-021追加）
- `loadStageResult(stageId:for:)`: stageId で ModeProgress.stages を検索して該当の StageResult を返す。存在しない場合は nil
  - 対応モード: `.colorNumber`、`.pattern`（TASK-021追加）
- `resetAllData()`: `UserData.defaultData`（UserData.default と同等）で UserDefaults を上書きし、全データをリセット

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
- **実装**: PhotoService（Services/PhotoService.swift）が savePhoto/loadPhoto で対応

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
| 2026-03-04 | TASK-021: patternProgress フィールド追加・StorageService の .pattern ケース対応を追記 | Claude |
| 2026-03-01 | StageResult / ModeProgress 型と StorageService API の追加を記載 | Claude |
| 2026-02-28 | StorageService の user_settings 保存・読み込み実装参照を追記 | Claude |
| 2026-02-28 | PhotoService 実装に合わせ写真保存の実装参照を追記 | Claude |
| 2026-02-28 | UserData/ParentPhoto/ParentType 実装に合わせ Swift 実装セクションを追記 | Claude |
| 2026-02-28 | Stage/Bubble 実装に合わせ色と数モードのデータ構造を追記 | Claude |
| YYYY-MM-DD | 初版作成 | - |
