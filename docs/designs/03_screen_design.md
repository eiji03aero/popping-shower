# 画面設計書（Screen Design Specification）

## 概要
Popping Showerの全画面のレイアウトと遷移を定義

---

## 画面一覧

1. スプラッシュ画面
2. モード選択画面
3. ゲーム画面（共通レイアウト）
4. 結果画面
5. 設定画面

---

## 画面遷移図

> 注: スプラッシュ画面は実装済み（TASK-024）。アプリ起動直後にスプラッシュ画面が2.2秒間表示された後、モード選択画面へ自動遷移する。

```
[スプラッシュ]  ← ✅ 実装済み（TASK-024）
         ↓（フェードアウト後、自動遷移）

[モード選択]  ─── Sheet ──────────────► [設定画面]
    │                                        │
    │ navigationDestination (Push)           dismiss（完了ボタン）
    │                                        │
    ▼                                        ▼
[色と数モード画面]                      [モード選択] (元に戻る)
    │
    │ navigationDestination (Push)
    │ ※ gameState == .completed から 1 秒後に自動遷移
    │
    ▼
[結果画面]
    │
    ├─ 「もう一度」(dismiss) ─────────────► [色と数モード画面] (同じステージ再開)
    │
    ├─ 「次のステージへ」(dismiss) ────────► [色と数モード画面] (次ステージ開始)
    │   ※ nextStage が存在する場合のみ表示
    │
    └─ 「もどる」(dismiss) ────────────────► [モード選択画面]

[パターンモード画面]  ← ⚠️ スタブ実装のみ (Text のみ)
[音階モード画面]      ← ✅ 実装済み（TASK-025: フリープレイモード）
```

---

## 画面遷移設計

### 遷移パターン（実装済み）

```
[モード選択画面]
　├─ navigationDestination (Push) → [色と数モード画面]
　├─ navigationDestination (Push) → [パターンモード画面]  ← スタブ実装のみ
　├─ navigationDestination (Push) → [音階モード画面]      ← ✅ 実装済み（TASK-025: フリープレイモード）
　└─ Sheet → [設定画面]（Sheet 内に独立した NavigationStack を配置）

[色と数モード画面]（実装済み）
　├─ ヘッダー（戻る: dismiss → ModeSelectView へ Pop、スコア）
　├─ お題エリア（タイトル、目標色サンプル、カウンター）
　├─ バブルゲームエリア（GeometryReader + ZStack）
　├─ クリア直後オーバーレイ（SparkleEffectView、1秒間表示）
　└─ navigationDestination (Push, isPresented: $showResult) → [結果画面]
　   ※ gameState == .completed を onChange で検知し 1000ms 後に遷移

[結果画面]（実装済み）
　├─ 「もう一度」ボタン: onPlayAgain() 呼び出し + dismiss（直前画面へ戻る）
　├─ 「次のステージへ」ボタン: onNextStage(nextStage) 呼び出し + dismiss
　│   ※ viewModel.nextStage が非nil の場合のみ表示
　└─ 「もどる」ボタン: dismiss（NavigationStack を通じて ModeSelectView まで Pop）

[設定画面]（実装済み）
　└─ 「完了」ボタン（ツールバー）: dismiss でシートを閉じる

[パターンモード画面] （スタブ）
　└─ Text("Pattern Mode View") のみ表示

[音階モード画面] （スタブ）
　└─ Text("Music Mode View") のみ表示
```

### スタブ実装の画面

#### PatternModeView（パターンモード画面）

> ⚠️ スタブ実装: `Text("Pattern Mode View")` のみ表示するプレースホルダーである。

| 項目 | 内容 |
|------|------|
| 実装状態 | スタブのみ（プレースホルダーテキスト表示） |
| ファイル | `PoppingShower/Views/PatternModeView.swift` |
| 現在の実装 | `Text("Pattern Mode View")` + `.navigationTitle("パターンモード")` |
| 将来の設計 | `## 3. ゲーム画面（共通レイアウト）` のワイヤーフレームを参考に実装予定 |
| 関連バックログ | `docs/tasks/backlog.md` フェーズ2「パターン認識モードのゲームロジック実装（優先度 P1）」 |

#### MusicModeView（音階モード画面）

> ✅ 実装済み（TASK-025: フリープレイモード、2026-03-06）

| 項目 | 内容 |
|------|------|
| 実装状態 | 実装済み（フリープレイモード） |
| ファイル | `PoppingShower/Views/MusicModeView.swift` |
| ViewModel | `PoppingShower/ViewModels/MusicFreePlayViewModel.swift` |
| 現在の実装 | 7音階バブルが常に表示されるフリープレイUI |
| 将来の拡張 | メロディチャレンジモード（`docs/tasks/backlog.md` フェーズ2「メロディチャレンジモードの実装（優先度 P2）」） |

**フリープレイモードのUI構成（実装済み）**

```
+---------------------------+
| [←]  おとをたのしもう！  [  ] |  ← headerView（HStack）
+---------------------------+
|                           |
|   ○ド  ○レ  ○ミ         |  ← 上段（y=30%）
|                           |
|     ○ファ  ○ソ           |  ← 中段（y=55%）
|                           |
|       ○ラ  ○シ           |  ← 下段（y=75%）
|                           |
+---------------------------+
背景色: AppColors.backgroundSub
```

**headerView の構成**
| 要素 | 実装内容 |
|------|----------|
| 左: 戻るボタン | `Button { dismiss() }` + `Image(systemName: "chevron.left")`、`AppColors.accentPrimary` カラー |
| 中央: タイトル | `Text("おとをたのしもう！")` `.font(.title2).bold()`、`AppColors.textPrimary` カラー |
| 右: ダミーアイコン | `.opacity(0)` で左右バランスを合わせる |

**バブルゲームエリアの構成**
| 要素 | 実装内容 |
|------|----------|
| レイアウト | `GeometryReader` でエリアサイズ取得、`ZStack` でバブルを絶対座標配置 |
| バブル表示 | `ForEach(viewModel.bubbles)` で列挙、`bubble.state != .hidden` のもののみ表示 |
| ラベル表示 | `BubbleView(bubble:, label: viewModel.noteLabel(for: bubble))` で音階名を円の上に重ねる |
| View再生成 | `.id("\(bubble.id)-\(bubble.state)")` により state 変更時に View を再生成 |
| ゲーム開始 | `.onAppear` で `viewModel.startGame(bounds: geo.frame(in: .local))` を呼び出し |
| 戻るボタン | `.navigationBarBackButtonHidden(true)` でデフォルトボタンを非表示にし、カスタムボタンを使用 |

### navigationTitle 設定
| 画面 | navigationTitle | displayMode |
|------|----------------|-------------|
| ModeSelectView | ""（非表示） | - |
| ColorNumberModeView | "色と数モード" | .inline |
| PatternModeView | "パターンモード" | .inline |
| MusicModeView | "音階モード" | .inline |
| SettingsView | "設定" | .inline |
| ResultView | navigationBarHidden: true（非表示） | - |

### 設定画面の遷移
- 設定画面はモーダル（Sheet）として表示する
- Sheet内に独立したNavigationStackを配置（iOS標準パターン）
- 「完了」ボタンで閉じる（dismiss）

---

## 1. スプラッシュ画面

> ✅ 実装済み（TASK-024、2026-03-06）
> `PoppingShowerApp.swift` 内で ZStack overlay 方式を採用。アプリ起動直後にスプラッシュ画面がフェードインし、2.2秒後にフェードアウトしてモード選択画面へ自動遷移する。

### 実装状態

| 項目 | 内容 |
|------|------|
| 実装状態 | 実装済み（TASK-024） |
| ファイル | `Views/SplashView.swift` |
| 制御 | `App/PoppingShowerApp.swift` 内で ZStack overlay 方式で制御 |

### レイアウト（実装済み）
```
+---------------------------+
|                           |
|                           |
|    [LogoPoppingShower]    |  ← Image("LogoPoppingShower"), 幅280pt
|                           |
|       [ProgressView]      |  ← tint: AppColors.accentPrimary (#6BCDFF)
|                           |
|                           |
+---------------------------+
背景色: AppColors.backgroundBase (#F5F8FA)
```

### 要素
- アプリロゴ: `Image("LogoPoppingShower")` 中央配置、幅 280pt（`resizable().scaledToFit().frame(width: 280)`）
- ProgressView: tint = `AppColors.accentPrimary`（#6BCDFF）
- 背景色: `AppColors.backgroundBase`（#F5F8FA）、`.ignoresSafeArea()` で全画面覆い

### 仕様（実装済み）

#### アニメーションシーケンス
| タイミング | 内容 |
|-----------|------|
| 0ms | SplashView 表示（opacity=0）、フェードイン開始（.easeIn, 0.4秒） |
| 400ms | opacity=1（フェードイン完了）、1.4秒間表示 |
| 1800ms | フェードアウト開始（.easeOut, 0.4秒） → opacity=0 |
| 2200ms | `showSplash = false`（ビュー階層から除去）、合計表示時間: 2.2秒 |

#### 実装方式: ZStack overlay 方式
```swift
// PoppingShowerApp.swift（ZStack overlay方式）
WindowGroup {
    ZStack {
        NavigationStack(path: $navigationPath) {
            ModeSelectView()
        }
        if showSplash {
            SplashView()
                .opacity(splashOpacity)
                .ignoresSafeArea()
                .zIndex(1)
        }
    }
    .onAppear {
        // フェードイン: 0ms
        withAnimation(.easeIn(duration: 0.4)) { splashOpacity = 1 }
        // フェードアウト: 1800ms後
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            withAnimation(.easeOut(duration: 0.4)) { splashOpacity = 0 }
        }
        // ビュー除去: 2200ms後
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            showSplash = false
        }
    }
}
```
- 利点: NavigationStack の構造を変えずに済む、ModeSelectView が裏で事前初期化されるため遷移が速い
- `@State private var showSplash = true`、`@State private var splashOpacity: Double = 0` の2つの state で制御

---

## 2. モード選択画面

### レイアウト（実装済み）
```
+---------------------------+
|                           |
|    Popping Shower         |  ← .largeTitle, bold
|                           |
|  +---------------------+  |
|  | 🎨 色と数モード    |  |  ← blue.opacity(0.2) 背景
|  +---------------------+  |
|                           |
|  +---------------------+  |
|  | 🔷 パターンモード  |  |  ← green.opacity(0.2) 背景
|  +---------------------+  |
|                           |
|  +---------------------+  |
|  | 🎵 音階モード      |  |  ← purple.opacity(0.2) 背景
|  +---------------------+  |
|                           |
|       [⚙️ 設定]           |  ← VStack 最下部、Sheet表示
|                           |
+---------------------------+
```

### 要素
- タイトルテキスト（上部中央）: "Popping Shower"
- モード選択ボタン × 3（NavigationLink による Push 遷移）
  - 🎨 色と数モード
  - 🔷 パターンモード
  - 🎵 音階モード
- 設定ボタン（VStack 最下部）: Sheet でモーダル表示

### 仕様
- ボタンは `frame(maxWidth: .infinity)` で横幅最大
- ボタン内 padding: デフォルト（`.padding()`）
- ボタン間隔: VStack spacing 24pt
- navigationTitle: `""` で非表示（`.navigationBarHidden(true)`）

### 実装済み: ModeSelectView（ModeSelectView.swift）

| 要素 | 実装内容 |
|------|----------|
| タイトル | `Text("Popping Shower")` .font(.largeTitle).bold() |
| 色と数モードボタン | NavigationLink → AppRoute.colorNumberMode、背景色 `Color.blue.opacity(0.2)`、絵文字 🎨 |
| パターンモードボタン | NavigationLink → AppRoute.patternMode、背景色 `Color.green.opacity(0.2)`、絵文字 🔷 |
| 音階モードボタン | NavigationLink → AppRoute.musicMode、背景色 `Color.purple.opacity(0.2)`、絵文字 🎵 |
| 設定ボタン | VStack 最下部に配置、`Button("⚙️ 設定")` タップで `showSettings = true`、Sheet で SettingsView を表示 |
| レイアウト | `VStack(spacing: 24)` + `.padding()`、ナビゲーションバー非表示 |
| ボタン角丸 | `.cornerRadius(12)` |

---

## 3. ゲーム画面（共通レイアウト）

> ⚠️ 参考設計（実際の実装は各モード画面を参照）
> このワイヤーフレームは当初の設計案であり、実際の実装とは異なる部分がある。
> 実装済みの詳細レイアウトは **## 3a. 色と数モード画面（ColorNumberModeView）** を参照すること。

### レイアウト（参考設計）
```
+---------------------------+
| [←]              スコア  |  ← スコアは上部ヘッダーに配置（下部ではない）
|                           |    ポーズボタン: 現状未実装
+---------------------------+
|                           |
|  [指示エリア]             |  ← お題テキスト、色サークル、カウンターなど
|                           |
+---------------------------+
|                           |
|                           |
|     [ゲームエリア]        |  ← バブル表示領域（GeometryReader + ZStack）
|                           |
|      ○  ○  ○             |
|    ○      ○              |
|                           |
|                           |
+---------------------------+
```

> 注: 当初の設計ではスコアを下部フッターに配置する予定だったが、
> 実装では上部ヘッダー（headerView の右端）に配置している。

### 要素

#### 上部ヘッダーエリア（実装に合わせた記述）
- 戻るボタン（左端）
- スコア表示（右端）: 実装では上部ヘッダーに配置
- ポーズボタン: **現状未実装**（将来のバックログタスクとして予定）

#### 指示エリア
- お題テキスト
- パターン表示（パターンモード用、将来実装）
- メロディ表示（音階モード用、将来実装）

#### ゲームエリア
- バブル表示領域（画面の大部分を占める）
- タップ可能エリア全体（`GeometryReader` でサイズ取得、`ZStack` で絶対座標配置）

### 仕様
- ゲームエリアは全画面タップ可能
- バブルのタップ判定は視覚サイズより少し大きめ
- 指示エリアは常に見やすく表示

> 実際の実装は **## 3a. 色と数モード画面（ColorNumberModeView）** を参照

---

## 3a. 色と数モード画面（ColorNumberModeView）

### レイアウト（実装済み）

```
+---------------------------+
| [←]          スコア: 10  |  ← headerView（HStack）
+---------------------------+
|                           |
|  ステージタイトル          |  ← themeView（VStack）
|  ( 赤 ) 赤を3こ           |  ← 色サークル（40pt）+ お題テキスト
|     1 / 3                 |  ← カウンター（正解数/目標数）
|                           |
+---------------------------+
|  「すばらしい！」          |  ← フィードバックメッセージ（条件表示）
+---------------------------+
|                           |
|                           |
|   ○   ○    ○             |  ← バブルゲームエリア
|      ○         ○         |    （GeometryReader + ZStack）
|   ○       ○              |    backgroundSub 色
|                           |
|                           |
+---------------------------+

クリア直後（1秒間）:
+---------------------------+
| ✦ ✧ ✦ ✧ ✦ ✧ ✦ ✧ ✦ ✧   |
|  ← SparkleEffectView      |
|     (fullscreen overlay)  |
|                           |
+---------------------------+
```

### 構造（ZStack/VStack 構成）

```
body
└── VStack(spacing: 0)
    ├── headerView         ← HStack（戻るボタン + スコア）
    ├── themeView          ← VStack（タイトル + 色サークル + カウンター）
    ├── フィードバックText  ← 条件付き表示（feedbackMessage が非nil の場合）
    └── GeometryReader     ← バブルゲームエリア
        └── ZStack
            └── BubbleView × n（bubble.state != .hidden のものだけ表示）

.overlay
└── sparkleOnlyOverlay    ← gameState == .completed && !showResult の間だけ表示
    └── SparkleEffectView（fullscreen、allowsHitTesting: false）
```

### 各エリアの実装詳細

#### headerView

| 要素 | 実装内容 |
|------|----------|
| 戻るボタン | `Button { dismiss() }` + `Image(systemName: "chevron.left")` |
| 配置 | HStack 左端（chevron.left）、右端（スコア）、間に Spacer |
| スコア | `Text("スコア: \(viewModel.score)")` .font(.headline) |
| 背景色 | `AppColors.backgroundBase` |
| 外側パディング | `.padding()`（全周）|

#### themeView

| 要素 | 実装内容 |
|------|----------|
| ステージタイトル | `Text(viewModel.stageTitle)` .font(.title2).bold() |
| 色サークル | `Circle().fill(viewModel.targetColor.color)` frame 40×40pt |
| お題テキスト | `Text("\(viewModel.targetColor.displayName)を\(viewModel.targetCount)こ")` .font(.title3) |
| サークル+テキスト配置 | `HStack(spacing: 16)` |
| カウンター | `Text("\(viewModel.correctCount) / \(viewModel.targetCount)")` .font(.headline) .foregroundStyle(AppColors.accentPrimary) |
| 全体 | `VStack(spacing: 12)` + `.padding()` |

#### フィードバックメッセージエリア

| 要素 | 実装内容 |
|------|----------|
| 表示条件 | `viewModel.feedbackMessage` が非nil の場合のみ表示 |
| テキスト | `Text(message)` .font(.title2) .foregroundStyle(AppColors.accentSuccess) |
| パディング | `.padding(.vertical, 8)` |
| アニメーション | `.transition(.opacity)` |

#### バブルゲームエリア

| 要素 | 実装内容 |
|------|----------|
| レイアウト | `GeometryReader` でエリアサイズを取得、`ZStack` でバブルを絶対座標配置 |
| バブル表示 | `ForEach(viewModel.bubbles)` で列挙、`bubble.state != .hidden` のもののみ表示 |
| タップ処理 | `BubbleView(bubble:) { viewModel.handleTap(bubble:) }` |
| ゲーム開始 | `.onAppear` で `viewModel.bubbles.isEmpty` のとき `viewModel.startGame(bounds:)` を呼び出し |
| 背景色 | `AppColors.backgroundSub` |
| フレーム | `geo.size.width × geo.size.height` の全域を `.contentShape(Rectangle())` でタップ可能に |

#### SparkleEffectオーバーレイ

| 要素 | 実装内容 |
|------|----------|
| 表示条件 | `viewModel.gameState == .completed && !showResult` の間のみ表示 |
| 配置 | `.overlay` モディファイア、`.frame(maxWidth: .infinity, maxHeight: .infinity)` + `.ignoresSafeArea()` |
| タップ無効化 | `.allowsHitTesting(false)` でゲーム操作を妨げない |
| SE再生 | `.onAppear` 内で `Task.sleep(150ms)` 後に `AudioService.shared.playSound(named: SoundFiles.sparkle)` |
| 持続時間 | 1秒間（ResultView 遷移後は非表示） |

### ResultViewへの遷移タイミング

| ステップ | 内容 |
|---------|------|
| 1 | `viewModel.gameState` が `.completed` に変化する |
| 2 | `onChange(of: viewModel.gameState)` で検知、`SparkleEffectView` オーバーレイが表示される |
| 3 | `SparkleEffectView` 表示から 150ms 後に `SoundFiles.sparkle` SE が再生される |
| 4 | gameState 変化から 1000ms 後に `showResult = true` に切り替わる |
| 5 | `NavigationStack` の `.navigationDestination(isPresented: $showResult)` が発火し `ResultView` へ Push 遷移 |
| 6 | `showResult == true` になるとオーバーレイ表示条件が偽になり `SparkleEffectView` が消える |

### ナビゲーション設定

| 設定 | 値 |
|-----|----|
| navigationTitle | `"色と数モード"` |
| navigationBarTitleDisplayMode | `.inline` |
| 戻るボタン | `dismiss()` による親画面（ModeSelectView）への Pop |
| 結果画面遷移 | `.navigationDestination(isPresented: $showResult)` → `ResultView` への Push |

---

## 4. 結果画面

### レイアウト
```
+---------------------------+
|                           |
|      ★ ★ ★               |
|                           |
|   +------------------+    |
|   |                  |    |
|   | [両親の写真]     |    |
|   |                  |    |
|   +------------------+    |
|                           |
|     よくできたね！        |
|                           |
|  スコア: 100              |
|                           |
|  [もう一度]  [戻る]       |
|                           |
+---------------------------+
```

### 要素
- スター表示（1〜3個）
- 両親の写真（中央、大きめ）
- 褒めメッセージ
- スコア表示
- ボタン
  - もう一度（同じステージをリプレイ）
  - 戻る（モード選択へ）

### 仕様
- 写真表示エリア: 画面の30%程度
- 写真フレーム: スター数に応じて豪華に
- エフェクト表示
  - ★1つ: シンプルなキラキラ
  - ★2つ: キラキラ + 拍手
  - ★3つ: 花吹雪 + 特別フレーム
- アニメーション演出
  1. スター表示（1つずつ）
  2. 写真フェードイン
  3. エフェクト再生
  4. メッセージ表示
  5. ボタン表示

### 実装済み: ResultView（ResultView.swift）

#### 遷移方式
- ColorNumberModeView から `.navigationDestination` による Push 遷移
- `gameState == .completed` を `onChange` で監視し 1 秒後に `showResult = true` に切り替え
- ResultView では `navigationBarHidden: true` でナビゲーションバーを非表示

#### アニメーションシーケンス
| タイミング | 内容 |
|-----------|------|
| 0ms | displayedStars = 0（初期状態） |
| 400ms | displayedStars = 1（スター1点灯） |
| +200ms | displayedStars = 2（スター2点灯、finalStars >= 2 の場合） |
| +200ms | displayedStars = 3（スター3点灯、finalStars >= 3 の場合） |
| +200ms | showPhoto = true（写真フェードイン） |
| +500ms | showMessage = true（褒めメッセージ表示） |
| +500ms | showButtons = true（ボタン表示） |

#### スター表示
- アニメーション種別: `interpolatingSpring(stiffness: 300, damping: 15)`
- 点灯スター: scaleEffect 1.0、カラー `.yellow`
- 消灯スター: scaleEffect 0.8、カラー `.gray.opacity(0.3)`
- フォントサイズ: 48pt
- SparkleEffectView: finalStars >= 2 の場合に表示

#### 写真フレームカラー（スター数別）
| スター数 | フレームカラー | 線幅 |
|---------|--------------|------|
| ★3 | ゴールド（#FFC700） | 4pt |
| ★2 | シルバー（#C0C0C0） | 2pt |
| ★1 | アクセントカラー | 2pt |

#### 褒めメッセージ（スター数別）
| スター数 | メッセージ |
|---------|-----------|
| ★3 | 「かんぺき！すごいね！」 |
| ★2 | 「よくできたね！」 |
| ★1 | 「がんばったね！」 |

#### ボタン
| ボタン | カラー | 表示条件 |
|--------|-------|---------|
| もう一度 | オレンジ | 常時表示 |
| 次のステージへ | 緑 | nextStage が存在する場合のみ |
| もどる | グレー | 常時表示 |

---

## 5. 設定画面

### レイアウト
```
+---------------------------+
| [←] 設定                  |
+---------------------------+
|                           |
|  両親の写真               |
|  +--------+  +--------+   |
|  | パパ   |  | ママ   |   |
|  | [写真] |  | [写真] |   |
|  | [変更] |  | [変更] |   |
|  +--------+  +--------+   |
|                           |
|  音量                     |
|  [=========>------]       |
|                           |
|  難易度                   |
|  ( ) やさしい             |
|  (●) ふつう               |
|  ( ) むずかしい           |
|                           |
|  [データをリセット]       |
|                           |
+---------------------------+
```

### 要素
- 戻るボタン（左上）
- 両親写真設定
  - パパの写真枠
  - ママの写真枠
  - 各写真の変更ボタン
- 音量調整スライダー
- 難易度選択（ラジオボタン）
- データリセットボタン

### 仕様
- 写真変更タップでカメラロール選択画面へ
- スライダーでリアルタイムに音量変更（プレビュー音再生）
- データリセットは確認ダイアログ表示
- 設定は即座に保存

### 実装済み: SettingsView（SettingsView.swift）

| 要素 | 実装内容 |
|------|----------|
| 両親の写真枠 | Form 内「両親の写真」セクション。HStack でパパ・ママの写真枠を横並び。各枠は円形 Image（80×80pt）、未登録時は `person.circle.fill` プレースホルダー。「変更」ボタンで PhotosPicker を表示 |
| 写真選択 | PhotosUI の PhotosPicker（matching: .images）。loadTransferable(type: Data.self) で Data 取得 → UIImage に変換 → PhotoService で保存 → UserData.parentPhotos を更新 |
| 音量スライダー | Slider(value:in:onEditingChanged:) で 0.0〜1.0 を SettingsViewModel.soundVolume にバインド。スライダーを離した時（onEditingChanged(false)）に bubble_pop_correct でプレビュー再生 |
| レイアウト | Form + Section（両親の写真、音量）。navigationTitle("設定")、navigationBarTitleDisplayMode(.inline)、ツールバーに「完了」ボタン（dismiss） |
| 未実装: 難易度選択 | 難易度選択UI（やさしい/ふつう/むずかしい）は未実装。`docs/tasks/backlog.md` フェーズ3「難易度設定UI（優先度 P3）」タスクとして計画中 |
| 未実装: データリセット | データリセット機能（確認ダイアログ付きリセットボタン）は未実装。`docs/tasks/backlog.md` フェーズ3「データリセット機能（優先度 P2）」タスクとして計画中 |

---

## レスポンシブ対応

### 対応端末
- iPhone SE (小)
- iPhone 標準サイズ
- iPhone Pro Max (大)

### 対応方針
- 相対サイズ指定（%、pt）
- Safe Area対応
- アスペクト比維持
- 最小タップサイズ保証（44pt以上）

---

## アクセシビリティ

### 幼児向け配慮
- [ ] 大きなボタン（誤タップ防止）
- [ ] はっきりした色（視認性）
- [ ] シンプルなレイアウト
- [ ] 音声フィードバック

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-06 | 音階フリープレイ画面を実装済みに更新（TASK-025）：MusicModeViewスタブ→実装済みに変更、フリープレイUI構成・headerView・バブルエリア仕様を追記 | Claude |
| 2026-03-06 | スプラッシュ画面の実装完了（TASK-024）：未実装→実装済みに変更、ZStack overlay方式・アニメーションシーケンス・実装コードを追記 | Claude |
| 2026-03-03 | 画面遷移図を実装に合わせて更新（スプラッシュ遷移なし・スタブ実装を点線で示す・「次のステージへ」遷移追加・各遷移方式をコメント明記）、「## 画面遷移設計」の遷移パターンを全画面分に詳細化 | Claude |
| 2026-03-03 | スプラッシュ画面に「未実装」ステータスと将来の実装設計案を追記、ゲーム画面（共通）にスコア位置・ポーズボタン未実装の注記を追加、設定画面の未実装項目にバックログ参照リンクを付与、PatternModeView・MusicModeViewのスタブ実装ステータスを遷移設計セクションに追記 | Claude |
| 2026-03-03 | 色と数モード画面（ColorNumberModeView）のワイヤーフレームと実装詳細を追記（## 3a セクション新設、headerView・themeView・フィードバックエリア・SparkleEffectオーバーレイ・遷移タイミング） | Claude |
| 2026-03-03 | モード選択画面のワイヤーフレームを実装に合わせて更新（設定ボタン位置・絵文字デザイン・背景色仕様・実装詳細テーブル追記） | Claude |
| 2026-03-01 | ResultView の実装詳細を追記（アニメーション・写真・ボタン設計） | Claude |
| 2026-02-28 | 設定画面の実装状況を追記（写真枠・音量スライダー・PhotosPicker） | Claude |
| 2026-02-28 | 色と数モード画面の実装詳細を追記（ColorNumberModeView） | Claude |
| 2026-02-28 | 画面遷移設計を追記（NavigationStack、遷移パターン、navigationTitle設定） | Claude |
| YYYY-MM-DD | 初版作成 | - |
