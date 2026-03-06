# UI/UXデザインガイドライン

## 概要
Popping Showerのビジュアルデザインとユーザー体験の統一基準

---

## デザインコンセプト

### キーワード
- **楽しい**: 明るく元気な雰囲気
- **優しい**: 柔らかく温かみのある色
- **シンプル**: 幼児が迷わない分かりやすさ
- **安全**: 刺激が強すぎない配色

---

## カラーパレット

### 配色方針
**ソフトビビッド配色**を採用しています。
- パステルカラーより濃く、ビビッドカラーより優しい色味
- 彩度: 70-85%、明度: 60-75%
- 幼児（3〜5歳）が色を認識しやすく、目に優しい配色

### バブルカラー（8色）
```
赤:        #FF6B7A (rgb(255, 107, 122)) - ソフトな赤、温かみ
オレンジ:  #FFAB6B (rgb(255, 171, 107)) - ソフトなオレンジ、親しみやすい
黄:        #FFE66B (rgb(255, 230, 107)) - ソフトな黄、明るく優しい
緑:        #6BD98B (rgb(107, 217, 139)) - ソフトな緑、穏やか
水色:      #6BCDFF (rgb(107, 205, 255)) - ソフトな水色、爽やか
青:        #6B8FFF (rgb(107, 143, 255)) - ソフトな青、落ち着き
紫:        #B86BFF (rgb(184, 107, 255)) - ソフトな紫、優しい神秘性
ピンク:    #FF6BC2 (rgb(255, 107, 194)) - ソフトなピンク、可愛らしい
```

### UI背景色
```
ベース背景:  #F5F8FA (rgb(245, 248, 250)) - 柔らかいオフホワイト
サブ背景:    #E8F4F8 (rgb(232, 244, 248)) - 淡い水色
```

### アクセントカラー
```
プライマリー:  #6BCDFF (rgb(107, 205, 255)) - 水色、メインボタン
セカンダリー:  #FFE66B (rgb(255, 230, 107)) - 黄色、サブボタン
成功:          #6BD98B (rgb(107, 217, 139)) - 緑、正解・クリア
エラー:        #FF6B7A (rgb(255, 107, 122)) - 赤、不正解・注意
```

### テキストカラー
```
プライマリ:     #2C3E50 (rgb(44, 62, 80)) - 濃いグレー
セカンダリ:     #7F8C8D (rgb(127, 140, 141)) - 中間グレー
背景用:         #FFFFFF (rgb(255, 255, 255)) - 白
```

### 色の選定理由
- **視認性**: 幼児が色を明確に認識できる彩度・明度
- **目への優しさ**: ビビッドすぎず、長時間プレイでも疲れにくい
- **コントラスト**: 背景（オフホワイト）とのコントラストが良好
- **学習効果**: 基本色（赤・青・黄・緑）を含み、色の学習に効果的
- **楽しさ**: 明るく優しい色味で、子供が喜ぶ雰囲気

---

## タイポグラフィ

### フォント選定

**選定フォント**: Hiragino Sans（ヒラギノ角ゴシック）- iOS標準搭載フォント

```
採用フォント:
- HiraginoSans-W6: 太字（タイトル・見出し・ボタン・スコア・お題用）
- HiraginoSans-W3: 通常（本文・キャプション用）

ライセンス: iOS標準フォント（追加ファイル不要・Info.plist変更不要）
```

**選定理由**:
- iOS標準搭載で追加ファイル不要・ライセンス問題なし
- 日本語・英数字ともに統一されたヒラギノ書体で表示
- 子供向けアプリに広く使われる読みやすい丸ゴシック体
- `Font.custom("HiraginoSans-W3", ...)` で簡単に指定可能

### フォントサイズ

| 用途 | フォント | サイズ | ウェイト |
|------|---------|--------|---------|
| 大見出し（タイトル等） | HiraginoSans-W6 | 32pt | W6 |
| 中見出し（セクション名） | HiraginoSans-W6 | 24pt | W6 |
| お題表示 | HiraginoSans-W6 | 28pt | W6 |
| ボタンラベル | HiraginoSans-W6 | 20pt | W6 |
| 本文 | HiraginoSans-W3 | 18pt | W3 |
| キャプション | HiraginoSans-W3 | 14pt | W3 |
| スコア・数字 | HiraginoSans-W6 | 36pt | W6 |

**実装ファイル**: `PoppingShower/Constants/Typography.swift`
- `AppFonts` enum: 用途別フォント定義（`AppFonts.title()`, `AppFonts.body()` 等）
- `FontSize` enum: フォントサイズ定数（`FontSize.title`, `FontSize.body` 等）

### 行間・余白
- 行間: 1.5倍
- 段落間: 16pt

---

## アイコンデザイン

### アプリアイコン（AppIcon）

**デザイン確定（2026-03-02）**

| バリエーション | ファイル名 | デザイン | 背景 |
|---|---|---|---|
| 通常版 | AppIcon.png | 水色→青の放射グラデーション + シャボン玉3つ | #6BCDFF → #6B8FFF |
| ダークモード版 | AppIcon-Dark.png | 濃紺単色 + シャボン玉3つ | #1A2A4A |
| ティンテッド版 | AppIcon-Tinted.png | グレースケール版 | グレー |

- サイズ: 1024x1024px
- 角丸: 230px radius
- シャボン玉: 大(r=140)・中(r=90)・小(r=60) の3つ
- 生成スクリプト: `tools/generate_icons.py`（Python標準ライブラリのみ、PIL不使用）

### ゲームモードアイコン（SVG）

| モード | ファイル名 | アセット名 | デザイン |
|---|---|---|---|
| 色と数 | mode_color_number.svg | ModeColorNumber | 黄背景 + 赤青緑バブル+数字1 2 3 |
| パターン | mode_pattern.svg | ModePattern | 水色背景 + 紫・ピンク・白の菱形3つ |
| 音階 | mode_music.svg | ModeMusic | 青背景 + シャボン玉 + 音符♪ |

- viewBox: 0 0 120 120
- 配置: `Assets.xcassets/Mode〇〇.imageset/`
- SwiftUI での使用: `Image("ModeColorNumber")` など
- GameMode.swift の `iconName` プロパティで参照

### アプリ内ロゴ

| ファイル名 | アセット名 | サイズ |
|---|---|---|
| logo_popping_shower.svg | LogoPoppingShower | 400x200 |

- 「Popping」: 水色(#6BCDFF)、font-size=52、太字
- 「Shower」: 青(#6B8FFF)、font-size=52、太字
- 背景: 透明
- 装飾: シャボン玉6個（各色）
- 配置: `Assets.xcassets/LogoPoppingShower.imageset/`

### スタイル
- **形状**: 丸みを帯びた柔らかいデザイン
- **線の太さ**: 3pt
- **カラー**: ソフトビビッド配色に準拠

### 必要なアイコン（SF Symbols 使用）
- [x] 色と数モードアイコン（ModeColorNumber.svg）
- [x] パターンモードアイコン（ModePattern.svg）
- [x] 音階モードアイコン（ModeMusic.svg）
- [ ] 設定アイコン（歯車）← SF Symbols: `gear`
- [ ] ポーズアイコン（二本線）← SF Symbols: `pause.fill`
- [ ] リプレイアイコン（円形矢印）← SF Symbols: `arrow.clockwise`
- [ ] 戻るアイコン（左矢印）← SF Symbols: `chevron.left`

---

## ボタンデザイン

### プライマリボタン
```
サイズ: 最小 80x80pt (幼児向け)
形状: 角丸（border-radius: 20pt）
背景: グラデーションまたは単色
影: 0 4pt 8pt rgba(0,0,0,0.1)
```

### ボタン状態
```
通常時:
- 背景: プライマリカラー
- テキスト: 白
- 影: あり

タップ時:
- 背景: 少し暗く
- スケール: 0.95倍に縮小
- 影: 少し小さく

無効時:
- 背景: グレー
- 不透明度: 0.5
```

### ボタンの種類
1. **大ボタン**: モード選択用（120x120pt）
2. **中ボタン**: アクション用（100x50pt）
3. **小ボタン**: 設定など（60x60pt）

---

## バブルデザイン

### 基本形状
- **形**: 完全な円
- **質感**: ZStackレイヤー構成でガラス球表現（SwiftUI原生）

### ZStackレイヤー構成（下から上へ）

| レイヤー | 役割 | 仕様 |
|--------|------|------|
| Layer 1 | ベースグラデーション | RadialGradient（center: UnitPoint(x:0.5, y:0.35)、バブル色 opacity 0.95→0.80） |
| Layer 2 | 上部ハイライト | 楕円 幅×0.50 高さ×0.30、白グラデーション opacity 0.70→0、blendMode: .screen |
| Layer 3 | 下部反射光 | 楕円 幅×0.35 高さ×0.18、白グラデーション opacity 0.30→0、blendMode: .screen |
| Layer 4 | 外縁リム光 | strokeBorder 1.5pt、白→白(10%) LinearGradient、blendMode: .screen |
| 影 | 浮遊感 | shadow color: バブル色 opacity 0.25、radius: 6、x: 0、y: 3 |

### サイズ仕様

| 項目 | 値 |
|------|-----|
| 基本直径 | 80pt |
| 変動幅 | ±8pt |
| 最小直径 | 72pt |
| 最大直径 | 88pt |
| タップ領域 | バブルそのもの（Apple HIG 44pt最小を超過） |

### バブルの状態別ビジュアル

- **通常時（visible）**: 全レイヤー表示、ふわふわアニメーション実行中、shadow あり
- **タップ正解時（popping）**: バブル本体が膨らんで消える（詳細は07_effect_spec.md）
- **タップ不正解時（visible のまま）**: 揺れアニメーション（詳細は07_effect_spec.md）

### バブルバリエーション
- 基本バブル（単色）: 上記ZStackレイヤー仕様
- 数字入りバブル: 基本バブル + 中央に数字テキスト（HiraginoSans-W6、白）
- 音符入りバブル: 基本バブル + 中央に音符アイコン（SF Symbol）

### 認識性チェックリスト
- [x] 8色が背景（#F5F8FA）に対して明確に区別できる
- [x] ハイライト・影追加後も色識別が維持される
- [x] 3〜5歳の子どもがバブルと認識できる「丸くて光った」形状
- [x] ハイライトの位置が「上から光が当たっている」と感じられる
- [x] 影でバブルが「浮いている」感を演出できている
- [x] 72〜88ptのサイズがタップしやすい
- [x] バブル同士の間隔（最低20pt）が確保されている

### SwiftUIコードモック（設計指針）

```swift
// BubbleView の改善後の構造（設計メモ）
var body: some View {
    ZStack {
        // Layer 1: ベースグラデーション
        Circle()
            .fill(RadialGradient(
                colors: [
                    bubble.color.color.opacity(0.95),
                    bubble.color.color.opacity(0.80)
                ],
                center: UnitPoint(x: 0.5, y: 0.35),
                startRadius: 0,
                endRadius: bubble.size / 2
            ))

        // Layer 2: 上部ハイライト
        Ellipse()
            .fill(RadialGradient(
                colors: [.white.opacity(0.70), .white.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: bubble.size * 0.25
            ))
            .frame(width: bubble.size * 0.50, height: bubble.size * 0.30)
            .offset(x: -bubble.size * 0.10, y: -bubble.size * 0.22)
            .blendMode(.screen)

        // Layer 3: 下部反射光
        Ellipse()
            .fill(RadialGradient(
                colors: [.white.opacity(0.30), .white.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: bubble.size * 0.18
            ))
            .frame(width: bubble.size * 0.35, height: bubble.size * 0.18)
            .offset(y: bubble.size * 0.26)
            .blendMode(.screen)

        // Layer 4: 外縁リム光
        Circle()
            .strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.50), .white.opacity(0.10)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.5
            )
    }
    .frame(width: bubble.size, height: bubble.size)
    .shadow(color: bubble.color.color.opacity(0.25), radius: 6, x: 0, y: 3)
}
```

---

## アニメーション仕様

### 基本原則
- **速度**: 速すぎず遅すぎず（200〜400ms）
- **イージング**: ease-in-out（自然な動き）
- **FPS**: 60fps維持

### アニメーション一覧

#### 1. ボタンタップ
```
duration: 200ms
easing: ease-in-out
transform: scale(0.95)
```

#### 2. 画面遷移
```
duration: 300ms
easing: ease-in-out
type: fade + slide
```

#### 3. バブル出現
```
duration: 400ms
easing: ease-out
from: scale(0) + opacity(0)
to: scale(1) + opacity(0.9)
```

#### 4. バブル破裂
```
duration: 300ms
easing: ease-out
- バブル: scale(1.2) → opacity(0)
- パーティクル: 8方向に飛散
```

#### 5. スター表示
```
duration: 500ms per star
easing: elastic-out
from: scale(0) + rotation(0deg)
to: scale(1) + rotation(360deg)
delay: 200ms間隔
```

#### 6. キラキラエフェクト
```
duration: 1000ms
particles: 20〜30個
spread: ランダム
opacity: 1 → 0
```

#### 7. 花吹雪エフェクト（★3つ時）
```
duration: 2000ms
particles: 50個
fall: 画面上部から下へ
rotation: ランダム回転
```

---

## エフェクト仕様

### パーティクル設定
```
サイズ: 4〜8pt
形状: 星、丸、ハート
カラー: バブルと同色またはゴールド
寿命: 500〜1000ms
```

### 光エフェクト
```
キラキラ:
- 発光: glow effect
- カラー: 白〜黄色
- 点滅: ランダム
```

---

## 音とUIの連携

### タップフィードバック
1. 視覚的フィードバック（アニメーション）
2. 触覚フィードバック（バイブレーション）※オプション
3. 音声フィードバック（効果音）

### タイミング
- 全て同時発生（遅延なし）
- 60fps維持

---

## レイアウト原則

### 余白（Spacing）
```
最小余白: 8pt
標準余白: 16pt
大余白:   32pt
セクション間: 24pt
```

### グリッドシステム
- 4pt基準のグリッド
- 要素は4の倍数でサイズ・配置

### Safe Area
- iPhone のノッチ・ホームバーを考慮
- 重要な要素はSafe Area内に配置

---

## 幼児向けUX配慮

### タップ領域
- 最小サイズ: 44x44pt（Appleガイドライン）
- 推奨サイズ: 60x60pt以上（幼児向け）
- ボタン間隔: 最低16pt

### 誤操作防止
- 重要な操作は確認ダイアログ
- 戻るボタンは小さめ＋端に配置
- ゲーム中は誤タップしても大きな影響なし

### フィードバック
- 全ての操作に即座の反応
- 音・視覚・触覚の3つで伝える
- ポジティブなフィードバック中心

### シンプルさ
- 1画面1目的
- 選択肢は3〜4個まで
- テキストは最小限

---

## アクセシビリティ

### 色覚対応
- [ ] 色だけに依存しない（形や文字も併用）
- [ ] コントラスト比の確保（WCAG AA基準）

### 読みやすさ
- [ ] 十分なフォントサイズ
- [ ] 読みやすいフォント選択

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-02 | アイコンデザイン確定: AppIcon（3バリエーション）、ゲームモードSVGアイコン3種、ロゴSVG | Claude |
| 2026-03-02 | バブルデザイン仕様（ZStackレイヤー構成・サイズ・認識性チェックリスト）を追加 | Claude |
| 2026-02-28 | タイポグラフィセクションをHiragino Sans確定値で更新、Typography.swift実装ファイルを記載 | Claude |
| 2026-02-26 | カラーパレットをソフトビビッド配色に確定（8色）、配色方針・選定理由を追記 | Claude |
| YYYY-MM-DD | 初版作成 | - |
