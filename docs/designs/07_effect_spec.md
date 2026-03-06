# エフェクト仕様書（Effect Specification）

## 概要
Popping Showerで使用する視覚エフェクトの詳細仕様

---

## エフェクトの役割

### 目的
- **フィードバック**: 操作に対する視覚的反応
- **演出**: ゲームを楽しく盛り上げる
- **情報伝達**: 状態変化を分かりやすく伝える
- **達成感**: クリア時の喜びを増幅

---

## 基本エフェクト

### 1. バブルアニメーション・エフェクト

#### 出現アニメーション（BubbleAppearAnimation）

**実装済み（MVP版）**: BubbleView + GameConstants.bubbleAppearDuration

```
名前: BubbleAppearAnimation
対象: バブル全体（BubbleView）
トリガー: バブル生成時

パラメータ:
- 時間: 300ms
- イージング: easeOut
- scale: 0 → 1.0
- opacity: 0 → 1.0
- ふわふわ開始タイミング: 出現アニメーション完了（300ms後）
```

#### ふわふわアニメーション（BubbleFloatAnimation）

```
名前: BubbleFloatAnimation
対象: バブル全体（BubbleView）
タイミング: 出現アニメーション完了後、破裂まで継続

パラメータ:
- 上下変動幅（offset Y）: ±6pt
- 左右変動幅（offset X）: ±3pt
- 1サイクル時間: 2.0〜3.0秒（バブルごとにランダム）
- イージング: .easeInOut
- 繰り返し: .repeatForever(autoreverses: true)
- 開始遅延: 0〜1.0秒（バブルIDシードのランダム）
- 微回転（オプション）: ±3度、2.5〜4.0秒サイクル
```

#### 通常破裂（正解時）: BubbleBurstEffect

**実装済み（MVP版）**: BubbleView + GameConstants.bubblePopDuration
- バブル本体: scale(1) → scale(0) + opacity(0)、200ms

```
名前: BubbleBurstEffect（仕様確定）
トリガー: バブルタップ時

タイムライン（合計 400ms）:

バブル本体:
  0〜100ms:   scale(1.0) → scale(1.15)  easeOut（膨らむ）
  100〜300ms: scale(1.15) → scale(0)   easeIn（消える）
  opacity:    100ms〜 で 1.0 → 0.0

パーティクル（8個）:
  発射タイミング: 100ms
  発射方向: 0°/45°/90°/135°/180°/225°/270°/315°（8方向均等）
  発射距離: 30〜50pt（ランダム）
  形状: Circle
  サイズ: 5〜8pt（ランダム）
  カラー: バブルと同色
  アニメーション（300ms、easeOut）:
    0ms:   scale(0) + opacity(1.0) + offset(0, 0)
    300ms: scale(1.0) + opacity(0) + offset(発射距離)

リング波紋:
  発生タイミング: 0ms（タップ直後）
  開始: scale(0.8) + opacity(0.6)
  終了: scale(2.0) + opacity(0)
  時間: 400ms  easeOut
  線幅: 2pt
  カラー: バブルと同色 opacity 0.5
```

#### フリープレイモードのバブル復活アニメーション（実装済み・TASK-025）

**概要**: フリープレイモードでバブルをタップすると、pop後に自動で復活するエンドレスループを実現する。

**ステート遷移フロー**

```
.visible（タップ待ち）
  ↓ タップ
  withAnimation(.easeOut) で .popping に遷移
  ↓ GameConstants.bubblePopDuration（200ms）後
  .hidden（非表示）
  ↓ 0.2秒後
  withAnimation(.easeIn) で .visible に復活
  ↓
.visible（タップ待ちに戻る） → ループ
```

**View 再生成による出現アニメーション発火の仕組み**

```swift
// MusicModeView.swift
BubbleView(bubble: bubble, label: viewModel.noteLabel(for: bubble))
    .id("\(bubble.id)-\(bubble.state)")  // ← state が変化するたびに View を再生成
```

- `.id()` に `bubble.state` を含めることで、`state` が `.hidden` → `.visible` に変化した際に SwiftUI が View を破棄して再生成する
- 再生成された `BubbleView` は `BubbleAppearAnimation`（scale 0→1、easeOut、300ms）を最初から再生する
- これにより「pop後に新しいバブルがふわっと出現する」演出が実現される

**アニメーションパラメータまとめ**

| フェーズ | アニメーション | イージング | 時間 |
|---------|--------------|-----------|------|
| pop（破裂） | scale 1.0 → 0、opacity 1.0 → 0 | easeOut | 200ms（bubblePopDuration） |
| hidden（待機） | なし（非表示） | - | 200ms |
| 復活（出現） | scale 0 → 1.0、opacity 0 → 1.0 | easeIn（出現）→ easeOut（BubbleAppearAnimation） | 300ms |

#### 不正解時: BubbleWrongEffect

```
名前: BubbleWrongEffect（仕様確定）
トリガー: 間違ったバブルタップ時

タイムライン（合計 350ms）:
  0ms:    offset x=0、rotation=0°
  70ms:   offset x=+8pt、rotation=+3°
  140ms:  offset x=-8pt、rotation=-3°
  210ms:  offset x=+5pt、rotation=+2°
  280ms:  offset x=-5pt、rotation=-2°
  350ms:  offset x=0、rotation=0°（元の位置に戻る）

補助エフェクト:
  - 縮小: scale 1.0→0.95→1.0（100ms）
  - 色変化: brightness(-0.1) を一瞬付与（100ms）
  - バブルは破裂しない（state は .visible のまま）
```

---

## スターエフェクト

### 2. スター出現エフェクト

#### 実装済み（ResultView）
```
アニメーション種別: interpolatingSpring(stiffness: 300, damping: 15)

タイミング（表示開始からの経過時間）:
- 1つ目スター: 400ms
- 2つ目スター: +200ms（合計 600ms）
- 3つ目スター: +200ms（合計 800ms）

スターの状態別パラメータ:
- 点灯スター: scaleEffect 1.0、カラー .yellow
- 消灯スター: scaleEffect 0.8、カラー .gray.opacity(0.3)
- フォントサイズ: 48pt
```

#### スター1つ（仕様・将来拡張用）
```
名前: StarAppearEffect
トリガー: 結果画面表示時

アニメーション（1つずつ）:
1. スター本体
   - 0ms: scale(0) + rotation(0deg) + opacity(0)
   - 400ms: scale(1.2) + rotation(180deg) + opacity(1.0)
   - 500ms: scale(1.0) + rotation(360deg)

2. キラキラパーティクル
   - 個数: 10個
   - 発射: スター周囲からランダム方向
   - サイズ: 2〜4pt
   - 形状: 星
   - カラー: ゴールド (#FFC700)
   - 寿命: 600ms

イージング: elastic-out
遅延: 200ms間隔で順次表示
効果音: star_appear.mp3
```

#### スター演出の違い

**★1つの場合**
```
スター数: 1個
キラキラ: 控えめ（10個）
光: なし
```

**★2つの場合**
```
スター数: 2個
キラキラ: 通常（20個）
光: スターが光る（glow effect）
```

**★3つの場合**
```
スター数: 3個
キラキラ: 豪華（30個）
光: スターが強く光る（強めのglow）
特殊: 後述の「虹色エフェクト」追加
```

---

## 写真フレームエフェクト

### 実装済み（ResultView）

```
スター数別フレームデザイン:

★3（ゴールドフレーム）:
  - フレームカラー: #FFC700
  - 線幅: 4pt
  - 形状: RoundedRectangle

★2（シルバーフレーム）:
  - フレームカラー: #C0C0C0
  - 線幅: 2pt
  - 形状: RoundedRectangle

★1（アクセントカラー）:
  - フレームカラー: アプリアクセントカラー
  - 線幅: 2pt
  - 形状: RoundedRectangle

フェードインアニメーション:
- 開始タイミング: スター3つ目表示から +200ms（合計 1000ms）
- アニメーション: opacity(0) → opacity(1.0)、easeIn
```

---

## 写真表示エフェクト

### 3. 両親写真エフェクト

#### ★1つ時
```
名前: PhotoAppearSimple
トリガー: スター演出後

アニメーション:
1. 写真フレーム
   - 0ms: scale(0.8) + opacity(0)
   - 500ms: scale(1.0) + opacity(1.0)

2. 簡易キラキラ
   - 個数: 15個
   - 配置: 写真周囲
   - サイズ: 3〜5pt
   - カラー: ゴールド
   - 点滅: ランダム

フレームデザイン: シンプルな枠
エフェクト時間: 1000ms
```

#### ★2つ時
```
名前: PhotoAppearNice
トリガー: スター演出後

アニメーション:
1. 写真フレーム
   - 0ms: scale(0.5) + opacity(0)
   - 600ms: scale(1.05) + opacity(1.0)
   - 800ms: scale(1.0)

2. キラキラ（強め）
   - 個数: 25個
   - 配置: 写真周囲
   - サイズ: 4〜8pt
   - カラー: ゴールド + 虹色
   - アニメーション: 回転 + 点滅

3. 光の粒
   - 写真の周りを周回
   - 個数: 8個
   - 速度: 1周/2秒

フレームデザイン: 装飾付き枠
エフェクト時間: 1500ms
効果音: applause.mp3
```

#### ★3つ時
```
名前: PhotoAppearPerfect
トリガー: スター演出後

アニメーション:
1. 写真フレーム
   - 0ms: scale(0.3) + opacity(0) + rotation(-10deg)
   - 800ms: scale(1.1) + opacity(1.0) + rotation(0deg)
   - 1000ms: scale(1.0)

2. 豪華キラキラ
   - 個数: 40個
   - 配置: 画面全体
   - サイズ: 5〜12pt
   - カラー: ゴールド + 虹色
   - アニメーション: 回転 + 拡大縮小 + 点滅

3. 花吹雪（後述）

4. 虹色の光
   - 写真の周りを虹色に光らせる
   - グラデーション: 7色
   - アニメーション: 色相回転

5. 光の粒（強）
   - 個数: 16個
   - 2重の周回

フレームデザイン: ゴージャスな金フレーム
エフェクト時間: 2500ms
効果音: applause.mp3 + voice_yokudetakitane.mp3
```

---

## 特殊エフェクト

### 4. キラキラエフェクト

#### 基本キラキラ

**実装済み（MVP版）**: SparkleEffectView（Components/SparkleEffectView.swift）
- パーティクル: 18個、SF Symbol "sparkles"
- カラー: ゴールド(#FFC700)、明るい黄(#FFE66D)、白
- アニメーション: scale(0)→1.0 (250ms easeOut)
- 配置: クリアオーバーレイ内、ランダム位置
- トリガー: クリア表示時、sparkle.mp3 は 150ms 遅延で再生

```
名前: SparkleEffect
用途: 汎用的なキラキラ演出

パーティクル仕様:
- 形状: 星（4つ角または8つ角）
- サイズ: 3〜8pt（ランダム）
- カラー:
  - ゴールド: #FFC700
  - 明るい黄: #FFE66D
  - 白: #FFFFFF
- 個数: 20〜40個（状況による）

アニメーション:
- 出現: scale(0) → scale(1.0) (200ms)
- 点滅: opacity(1.0) ↔ opacity(0.3) (500ms loop)
- 回転: rotation(0deg) → rotation(360deg) (2000ms)
- 消滅: scale(1.0) → scale(0) + opacity(0) (300ms)

寿命: 1000〜1500ms（ランダム）
発生位置: ランダムまたは指定位置周辺
```

#### 虹色キラキラ（★3つ時）
```
名前: RainbowSparkleEffect

パーティクル仕様:
- 基本はSparkleEffectと同じ
- カラー: 7色をランダムに
  - 赤: #FF6B6B
  - オレンジ: #FFB347
  - 黄: #FFE66D
  - 緑: #95E1D3
  - 青: #4ECDC4
  - 紫: #C3AED6
  - ピンク: #FFB6C1

特殊効果:
- 色相回転: 虹色にグラデーション変化
- 光の軌跡: 移動時に残像
```

---

### 5. 花吹雪エフェクト（★3つ専用）

```
名前: FlowerShowerEffect
トリガー: ★3つ獲得時

パーティクル仕様:
- 形状: 花びら、ハート、星（混合）
- サイズ: 8〜16pt
- カラー:
  - ピンク: #FFB6C1
  - 黄: #FFE66D
  - 白: #FFFFFF
  - 虹色: ランダム
- 個数: 50個

アニメーション:
1. 出現
   - 初期位置: 画面上部（y = -20）
   - x位置: ランダム

2. 落下
   - 速度: 100〜200pt/s（ランダム）
   - 重力: 徐々に加速
   - 横揺れ: sin波で左右に揺れる

3. 回転
   - rotation: ランダムに回転（0〜360deg）
   - 回転速度: ランダム

4. 消滅
   - 画面下部到達で消える
   - または2秒後にフェードアウト

エフェクト時間: 3000ms
発生タイミング: 写真表示と同時
```

---

### 6. リング波紋エフェクト

```
名前: RippleEffect
用途: バブル破裂時、ボタンタップ時

アニメーション:
1. リング
   - 0ms: scale(0.8) + opacity(0.8)
   - 500ms: scale(2.5) + opacity(0)

仕様:
- 線の太さ: 2pt
- カラー: 親要素の色
- 形状: 円
- イージング: ease-out

バリエーション:
- 小波紋: scale(1.5)まで（ボタン用）
- 大波紋: scale(3.0)まで（バブル用）
```

---

## UI遷移エフェクト

### 7. 画面遷移エフェクト

#### フェード遷移
```
名前: FadeTransition
用途: 基本的な画面切り替え

アニメーション:
- 旧画面: opacity(1.0) → opacity(0) (300ms)
- 新画面: opacity(0) → opacity(1.0) (300ms)

イージング: ease-in-out
```

#### スライド遷移
```
名前: SlideTransition
用途: 進む・戻る遷移

アニメーション:
- 進む時:
  - 旧画面: x(0) → x(-100%) (300ms)
  - 新画面: x(100%) → x(0) (300ms)

- 戻る時:
  - 旧画面: x(0) → x(100%) (300ms)
  - 新画面: x(-100%) → x(0) (300ms)

イージング: ease-in-out
```

---

### 8. ボタンタップエフェクト

```
名前: ButtonTapEffect
トリガー: ボタンタップ時

アニメーション:
1. ボタン本体
   - 0ms: scale(1.0)
   - 100ms: scale(0.95)
   - 200ms: scale(1.0)

2. 波紋エフェクト
   - タップ位置から波紋
   - 小さめのRippleEffect

3. 明るさ変化
   - 0ms: brightness(100%)
   - 100ms: brightness(90%)
   - 200ms: brightness(100%)

エフェクト時間: 200ms
触覚フィードバック: あり（オプション）
```

---

## パフォーマンス最適化

### レンダリング
- GPU加速を使用（transform, opacity）
- will-change プロパティの適切な使用
- パーティクル数の制限（最大100個）

### メモリ管理
- エフェクト終了後の即座のクリーンアップ
- オブジェクトプールの使用（パーティクル）
- テクスチャの再利用

### FPS目標
- 60fps維持
- 処理落ち時は自動的にパーティクル数削減

---

## 実装チェックリスト

### バブル関連
- [x] 出現アニメーション（実装済み・仕様確定）
- [ ] ふわふわアニメーション（仕様確定、要実装）
- [ ] バブル破裂エフェクト・正解時（仕様確定、要実装）
- [ ] バブル破裂エフェクト・不正解時（仕様確定、要実装）
- [ ] パーティクル飛散（仕様確定、要実装）
- [ ] 波紋エフェクト（仕様確定、要実装）

### スター関連
- [ ] スター出現アニメーション
- [ ] スター1つ用エフェクト
- [ ] スター2つ用エフェクト
- [ ] スター3つ用エフェクト

### 写真関連
- [ ] 写真フェードイン
- [ ] 簡易フレーム（★1）
- [ ] 装飾フレーム（★2）
- [ ] ゴージャスフレーム（★3）

### 特殊エフェクト
- [x] キラキラエフェクト（MVP版: SparkleEffectView）
- [ ] 虹色キラキラ
- [ ] 花吹雪エフェクト

### UI
- [ ] ボタンタップエフェクト
- [ ] 画面遷移エフェクト
- [ ] リング波紋エフェクト

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-06 | フリープレイのバブル復活アニメーション仕様を追記（ステート遷移・.id()による View 再生成・パラメータ一覧） | Claude |
| 2026-03-02 | バブルアニメーション仕様（ふわふわ・破裂・不正解揺れ・出現）を確定、実装チェックリスト更新 | Claude |
| 2026-03-01 | スター出現エフェクト・写真フレームエフェクトのパラメータを追記 | Claude |
| 2026-02-28 | キラキラエフェクト（MVP版）SparkleEffectView の実装内容を追記、実装チェックリストを更新 | Claude |
| 2026-02-28 | バブル破裂・出現アニメーションの実装パラメータを追記 | Claude |
| YYYY-MM-DD | 初版作成 | - |
