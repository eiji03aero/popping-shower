# TASK-020: ボイス音声の収録または準備

## 基本情報
- **Task ID**: TASK-020
- **タスク名**: ボイス音声の収録または準備
- **目的**: クリア時に再生する励ましボイスを用意する
- **優先度**: P2
- **担当者**: Claude
- **着手日**: 2026-03-04

---

## 調査結果

### ファイル名の不一致
| 場所 | ファイル名 |
|------|-----------|
| `Sounds.swift` (コード) | `voice_great`, `voice_well_done`, `voice_yay` |
| `06_sound_spec.md` (仕様書) | `voice_sugoine`, `voice_yokudetakitane`, `voice_yatta` |

**方針**: `Sounds.swift` のファイル名に統一する（コードが真実の情報源）

### ボイス発動タイミング
| 定数 | ファイル名 | タイミング |
|------|-----------|-----------|
| `voiceGreat` | `voice_great.mp3` | ★2 表示時 |
| `voiceWellDone` | `voice_well_done.mp3` | ★3 表示時 |
| `voiceYay` | `voice_yay.mp3` | 褒めメッセージ表示時 |

### 現状
- `AudioService.playVoice()` 実装済み、しかしどこからも呼ばれていない
- ボイスMP3ファイルが存在しない
- macOS `say -v Kyoko` コマンドで日本語TTS生成可能
- LAME（/opt/homebrew/bin/lame）インストール済み

---

## 作業計画

### Critical Files
- `tools/generate_voices.py` - 新規作成（音声生成スクリプト）
- `PoppingShower/PoppingShower/ViewModels/ResultViewModel.swift` - ボイス再生追加
- `PoppingShower/PoppingShower/Constants/Sounds.swift` - 確認のみ（変更不要）
- `docs/designs/06_sound_spec.md` - ファイル名不一致修正 + チェックリスト更新

---

## 作業項目

- [x] 仕様書（06_sound_spec.md）のファイル名不一致を修正する（voice_sugoine等→voice_great等に統一）
- [x] 音声生成スクリプト `tools/generate_voices.py` を作成して実行し、3つのMP3を生成・配置する
- [x] ResultViewModel.swift にボイス再生呼び出しを追加する（★2/★3/メッセージ表示タイミング）
- [x] 06_sound_spec.md の実装チェックリストと更新履歴を更新する

---

## 実施内容

### 2026-03-04 - 仕様書のファイル名不一致を修正
- `docs/designs/06_sound_spec.md` のボイス音声セクションにある3つのファイル名を、コード（`Sounds.swift`）に合わせて修正した
  - `voice_sugoine.mp3` → `voice_great.mp3`（すごいね！）
  - `voice_yokudetakitane.mp3` → `voice_well_done.mp3`（よくできたね！）
  - `voice_yatta.mp3` → `voice_yay.mp3`（やったー！）
- 更新したファイル: `docs/designs/06_sound_spec.md`

### 2026-03-04 - 音声生成スクリプト作成・実行
- `tools/generate_voices.py` を新規作成した
  - `tools/generate_notes.py` と同じ構造で、`say -v Kyoko` → AIFF → `lame` → MP3 の変換フロー
  - 読み上げ速度: 140 wpm（幼児向けにゆっくりめ）
  - 出力ビットレート: 128kbps
  - 初回実行時に `--data-format` オプションがエラーになることを確認し、オプション不要と判明したため削除
- スクリプト実行後、3つのMP3ファイルを正常生成・配置した
  - `PoppingShower/PoppingShower/Resources/Sounds/voice_great.mp3`（12,119 bytes）
  - `PoppingShower/PoppingShower/Resources/Sounds/voice_well_done.mp3`（17,135 bytes）
  - `PoppingShower/PoppingShower/Resources/Sounds/voice_yay.mp3`（10,866 bytes）
- `docs/designs/06_sound_spec.md` に音源生成方法を追記し、実装チェックリストを更新・更新履歴を追加した

### 2026-03-04 - ResultViewModel.swift にボイス再生呼び出しを追加
- `ResultViewModel.startAnimationSequence()` に以下の3箇所でボイス再生を追加した
  - ★2 表示時（`finalStars >= 2` ブロック内）: `AudioService.shared.playVoice(named: SoundFiles.voiceGreat)`
  - ★3 表示時（`finalStars >= 3` ブロック内）: `AudioService.shared.playVoice(named: SoundFiles.voiceWellDone)`
  - 褒めメッセージ表示時（`showMessage = true` の直前）: `AudioService.shared.playVoice(named: SoundFiles.voiceYay)`
- ★1（ミスあり）の場合はボイスなし（既存の `playSound(named: SoundFiles.correct)` のみ）
- 既存の `playSound` 呼び出しとは独立して `playVoice` を追加しており、競合なし

### 2026-03-04 - 仕様書の最終確認・更新
- docs/designs/06_sound_spec.md の実装チェックリストをすべてチェック済みに更新
- 更新履歴に TASK-020 のエントリを追加
