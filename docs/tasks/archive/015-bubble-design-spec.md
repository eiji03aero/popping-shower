# TASK-015: バブルのデザイン案作成

## タスク情報
- **Task ID**: TASK-015
- **優先度**: P1
- **概要**: 幼児が認識しやすく、可愛らしいバブルの見た目をデザインする
- **目的**: ゲームの核となるバブルのビジュアルデザインと各種アニメーションの仕様を確定し、ドキュメントに記録する
- **ゴールの具体的な条件**:
  - [x] バブルのデザイン案（スケッチまたはモック）
  - [x] サイズ、形状、エフェクトの仕様決定
  - [x] デザイン案のdocs記録
- **関連ドキュメント**: `docs/designs/04_ui_ux_guideline.md`, `docs/designs/07_effect_spec.md`
- **前提条件**: カラーパレットの確定（TASK-006: 完了済み）
- **担当者**: Claude
- **着手日**: 2026-03-02

---

## 調査結果（Explore結果）

### 現在のバブル実装概要

**BubbleView.swift の現在の実装**:
- 描画: Circle + RadialGradient（中心から外側に不透明度 1.0 → 0.85）
- サイズ: 80pt ± 8pt（GameConstants.swift）
- 出現: scale(0)→(1) + opacity(0)→(1)、300ms easeOut
- 破裂: scale(1)→(0) + opacity(1)→(0)、200ms（state変更で制御）
- ふわふわ: **未実装**
- ハイライト・影・質感: **なし**（RadialGradientのみ）

**カラーパレット（確定済み）**:
- 8色: 赤・青・黄・緑・水色・紫・ピンク・オレンジ（ソフトビビッド配色）

**関連ファイル**:
- `PoppingShower/PoppingShower/Components/BubbleView.swift`
- `PoppingShower/PoppingShower/Constants/GameConstants.swift`
- `PoppingShower/PoppingShower/Constants/AppColors.swift`
- `PoppingShower/PoppingShower/Components/SparkleEffectView.swift`（既存エフェクトの参考）

### 不足しているデザイン仕様

1. **ガラス球らしい質感** → RadialGradientのみ、ハイライト・影なし
2. **ふわふわアニメーション** → 仕様あるが未実装
3. **バブル破裂エフェクト（正解）** → パーティクル・波紋の詳細未定
4. **不正解時の揺れエフェクト** → 詳細パラメータ未定

---

## 作業計画（Plan結果）

### 確定事項

**バブルビジュアル**: ZStackレイヤー構成でガラス球表現を実現（SwiftUI原生）

### 作業項目

- [x] docs/designs/04_ui_ux_guideline.md を更新（バブルデザイン仕様記録）
- [x] docs/designs/07_effect_spec.md を更新（アニメーション仕様確定）

---

## デザイン仕様（確定）

### ビジュアル: ZStackレイヤー構成

```
【ZStackのレイヤー構成（下から上へ）】

Layer 1: ベースグラデーション（メインの色）
  - RadialGradient
  - center: 中心より少し上（x: 0.5, y: 0.35）
  - colors:
    - バブル本体色 opacity 0.95（中心）
    - バブル本体色 opacity 0.80（外縁）
  - startRadius: 0
  - endRadius: size / 2

Layer 2: 上部ハイライト（光沢感）
  - 楕円 Ellipse
  - サイズ: 幅 size * 0.50、高さ size * 0.30
  - 位置: 上部やや左（offset x: -size * 0.10、y: -size * 0.22）
  - fill: RadialGradient
    - white opacity 0.70 → white opacity 0.0
  - blendMode: .screen

Layer 3: 下部反射光（床からの映り込み）
  - 楕円 Ellipse
  - サイズ: 幅 size * 0.35、高さ size * 0.18
  - 位置: 下部中央（offset y: +size * 0.26）
  - fill: RadialGradient
    - white opacity 0.30 → white opacity 0.0
  - blendMode: .screen

Layer 4: 外縁リム光（バブルの縁の透明感）
  - Circle strokeBorder（縁取り）
  - 線幅: 1.5pt
  - fill: LinearGradient
    - white opacity 0.50（上左）
    - white opacity 0.10（下右）
  - blendMode: .screen

影:
  - .shadow(color: バブル色 opacity 0.25、radius: 6、x: 0、y: 3)
  - ZStack全体に適用（浮遊感の演出）
```

### サイズ仕様

| 項目 | 値 |
|------|-----|
| 基本直径 | 80pt |
| 変動幅 | ±8pt |
| 最小直径 | 72pt |
| 最大直径 | 88pt |
| タップ領域 | バブルそのもの（Apple HIG 44pt最小を超過） |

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

## アニメーション仕様（確定）

### ふわふわアニメーション（BubbleFloatAnimation）

| パラメータ | 値 |
|-----------|-----|
| 上下変動幅（offset Y） | ±6pt |
| 左右変動幅（offset X） | ±3pt |
| 1サイクル時間 | 2.0〜3.0秒（バブルごとにランダム） |
| イージング | .easeInOut |
| 繰り返し | .repeatForever(autoreverses: true) |
| 開始遅延 | 0〜1.0秒（バブルIDシードのランダム） |
| 微回転 | ±3度、2.5〜4.0秒サイクル（オプション） |
| 開始タイミング | 出現アニメーション完了（300ms）後 |

### 出現アニメーション（BubbleAppearAnimation）

| パラメータ | 値 |
|-----------|-----|
| 時間 | 300ms |
| イージング | easeOut |
| scale | 0 → 1.0 |
| opacity | 0 → 1.0 |

### 破裂エフェクト・正解時（BubbleBurstEffect）

```
タイムライン（合計 400ms）:

=== バブル本体 ===
  0〜100ms:   scale(1.0) → scale(1.15)  easeOut（膨らむ）
  100〜300ms: scale(1.15) → scale(0)   easeIn（消える）
  opacity:    100ms〜 で 1.0 → 0.0

=== パーティクル（8個）===
  発射タイミング: 100ms
  発射方向: 0°/45°/90°/135°/180°/225°/270°/315°（8方向均等）
  発射距離: 30〜50pt（ランダム）
  形状: Circle
  サイズ: 5〜8pt（ランダム）
  カラー: バブルと同色
  アニメーション（300ms、easeOut）:
    0ms:   scale(0) + opacity(1.0) + offset(0, 0)
    300ms: scale(1.0) + opacity(0) + offset(発射距離)

=== リング波紋 ===
  発生タイミング: 0ms（タップ直後）
  開始: scale(0.8) + opacity(0.6)
  終了: scale(2.0) + opacity(0)
  時間: 400ms  easeOut
  線幅: 2pt
  カラー: バブルと同色 opacity 0.5
```

### 揺れエフェクト・不正解時（BubbleWrongEffect）

```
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

## 実施内容

### 2026-03-02 - docs/designs/04_ui_ux_guideline.md を更新（バブルデザイン仕様記録）
- バブルのZStackレイヤー構成（4層）のビジュアル仕様を追加
- サイズ仕様表を追加
- 状態別ビジュアル、バブルバリエーション、認識性チェックリストを追加
- SwiftUIコードモックを記録

### 2026-03-02 - docs/designs/07_effect_spec.md を更新（アニメーション仕様確定）
- BubbleAppearAnimation の確定仕様を追加
- BubbleFloatAnimation（ふわふわ）の新規仕様を追加
- BubbleBurstEffect（正解時破裂）を「将来拡張用」から確定仕様に格上げ
- BubbleWrongEffect（不正解時揺れ）の詳細パラメータを追加
- 実装チェックリストを最新状態に更新

---

## 更新履歴

| 日時 | 内容 |
|------|------|
| 2026-03-02 | タスク着手、Explore・Plan完了、デザイン仕様確定 |
