# TASK-011: エフェクトの実装（MVP版）

## 基本情報

| 項目 | 内容 |
|------|------|
| Task ID | TASK-011 |
| タスク名 | エフェクトの実装（MVP版） |
| フェーズ | フェーズ1: MVP開発 |
| 優先度 | P1 |
| 担当者 | Claude |
| 着手日 | 2026-02-28 |

## 目的

クリア時のキラキラエフェクトと拍手音を実装し、クリア時の演出を追加する。

## 関連バックログタスク

- エフェクトの実装（MVP版）

## 関連ドキュメント

- `docs/designs/07_effect_spec.md`
- `docs/designs/06_sound_spec.md`

## 調査結果

### Plan agent による作業計画

- **ColorNumberModeView**: クリア時オーバーレイ（★表示、もどるボタン）あり
- **AudioService**: 効果音再生実装済み（bubble_pop_correct/wrong）
- **SoundFiles**: applause, sparkle 定数は既に定義済み
- **07_effect_spec**: SparkleEffect（キラキラ）の仕様あり
- **06_sound_spec**: applause.mp3, sparkle.mp3 の仕様あり（未実装）

## 作業項目

- [x] 音声ファイルの調達（applause.mp3, sparkle.mp3）をキラキラ効果音工房から取得し、Resources/Sounds/ に配置
- [x] Sounds.swift の定数確認（applause, sparkle は既存。必要ならファイル名を調整）
- [x] 拍手音の再生ロジック実装（clearOverlay 表示時、gameState == .completed の初回のみ AudioService で再生）
- [x] SparkleEffectView（キラキラエフェクト）の SwiftUI コンポーネント作成（Components/ に配置）
- [x] clearOverlay へのキラキラエフェクト統合（SparkleEffectView を ZStack に重ね、必要なら sparkle 音も再生）
- [x] エフェクトと音のタイミング調整（拍手は表示と同時、キラキラは 100〜200ms 遅延）
- [x] docs/designs/ のドキュメント更新（07_effect_spec.md, 06_sound_spec.md）

## 実施内容

### 2026-02-28 - 音声ファイルの調達
- **sparkle.mp3**: キラキラ効果音工房「魔法」カテゴリ キラキラ14（034_se_kirakira14.mp3）から取得。高音の粒感のあるキラキラ音、約1秒（06_sound_spec 準拠）
- **applause.mp3**: キラキラ効果音工房に拍手カテゴリが無いため、代替としてエスフェクツ「二人で拍手（ぱちぱちぱち）」（386.mp3）から取得。二人の女性の優しめの拍手、約2秒（06_sound_spec 準拠）
- 配置先: `PoppingShower/PoppingShower/Resources/Sounds/`
- 作成・配置したファイル: `applause.mp3`, `sparkle.mp3`

### 2026-02-28 - Sounds.swift の定数確認
- SoundFiles.applause = "applause"、SoundFiles.sparkle = "sparkle" は既に定義済みで、ファイル名（applause.mp3, sparkle.mp3）と一致。変更不要。

### 2026-02-28 - 拍手音・キラキラエフェクトの実装
- **拍手音**: GameViewModel.checkCompletion() で gameState = .completed 時に audioService.playSound(named: SoundFiles.applause) を呼び出し
- **SparkleEffectView**: Components/SparkleEffectView.swift を新規作成。18個の sparkles パーティクル、ゴールド/黄/白、scale 0→1 アニメーション
- **clearOverlay 統合**: SparkleEffectView を ZStack に重ね、150ms 遅延で sparkle 音を再生
- 作成・更新したファイル: GameViewModel.swift, ColorNumberModeView.swift, SparkleEffectView.swift（新規）

### 2026-02-28 - docs/designs/ のドキュメント更新
- 07_effect_spec.md: SparkleEffectView の MVP 実装内容を追記、キラキラエフェクトの実装チェックリストにチェック
- 06_sound_spec.md: 拍手・キラキラ音の出典・実装チェックリストはサブエージェントにより既に更新済み

## 更新履歴

| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-02-28 | タスク作成 | Claude |
