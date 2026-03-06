# TASK-022: 音階フィードバック

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-022 |
| **タスク名** | 音階フィードバック |
| **目的** | パターン認識モードに音階フィードバックを追加する |
| **優先度** | P1 |
| **担当者** | Claude |
| **着手日** | 2026-03-04 |

## 概要

パターン認識モードで正しい順番でバブルをタップするたびに音階（ド→レ→ミ→…）が鳴り、パターン完成時に完成メロディを再生する。

ゴール:
- [ ] 正しい順番での音階再生（ド→レ→ミ）
- [ ] 完成メロディの再生
- [ ] AVFoundationでの音階再生（既存 `playNote` を活用）

## 調査結果

### 現状
- `AudioService.playNote(note:)` が実装済み（単音再生のみ）
- `PatternGameViewModel.handleTap` で正解時に `bubblePopCorrect` を再生中
- `PatternGameViewModel.completePattern()` で `applause` を再生中
- `SoundFiles.noteDo` ～ `SoundFiles.noteSi` が定義済み
- `PatternModeView` の `.completed` 遷移ディレイが 1.0秒（メロディより短い）

### 設計ポイント
- ステップインデックス → 音階マッピング：0→ド, 1→レ, 2→ミ, 3→ファ, 4→ソ, 5→ラ, 6→シ
- 完成メロディ再生時間 = (ステップ数 - 1) × 0.45秒 + 0.8秒（音ファイル長）
  - 3ステップ = 1.7秒 → 遷移ディレイ 1.0秒より長い → 遷移ディレイ調整が必要
- `playNoteSequence` にキャンセル可能な `completion` コールバックを持たせる
- `completePattern()` 内でメロディ完了後に `gameState = .completed` をセット

## 作業項目

- [x] AudioService.swiftに連続音階再生メソッド(playNoteSequence)を追加
- [x] PatternGameViewModel.swiftに正解タップ時の音階フィードバックを追加（noteForStepIndex + handleTap修正）
- [x] PatternGameViewModel.swiftのcompletePattern()に完成メロディ再生を追加（gameState遷移タイミングも修正）
- [x] docs/designs/06_sound_spec.mdを更新（音階フィードバック仕様追記）
- [x] docs/designs/05_game_design.mdを更新（パターンモード音階フィードバック詳細追記）

## 実施内容

### 2026-03-04 - AudioService.swiftに連続音階再生メソッド(playNoteSequence)を追加
- playNoteSequence(notes:interval:completion:) メソッドを追加
- 作成・更新したファイル: PoppingShower/PoppingShower/Services/AudioService.swift

### 2026-03-04 - PatternGameViewModel.swiftに音階フィードバックを追加
- noteForStepIndex(_:) プライベートメソッドを追加（ステップ番号→音階ファイル名マッピング）
- handleTap で正解タップ時に audioService.playNote を呼び出すように修正
- completePattern() を修正: 完成メロディ再生→拍手→gameState = .completed の順番に変更
- 作成・更新したファイル: PoppingShower/PoppingShower/ViewModels/PatternGameViewModel.swift

### 2026-03-04 - ドキュメント更新
- docs/designs/06_sound_spec.md にパターンモードの音階フィードバック仕様を追記
- docs/designs/05_game_design.md にパターン認識モードの音階フィードバック詳細を追記
- 各ドキュメントの更新履歴テーブルを更新（日付: 2026-03-04）
- 作成・更新したファイル: docs/designs/06_sound_spec.md, docs/designs/05_game_design.md

## 関連ドキュメント
- docs/designs/06_sound_spec.md
- docs/designs/05_game_design.md
