# TASK-019: 音階サウンドの準備（ド・レ・ミ・ファ・ソ・ラ・シ）

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-019 |
| **タスク名** | 音階サウンドの準備（ド・レ・ミ・ファ・ソ・ラ・シ） |
| **目的** | 音階バブルモードで使用する音階ファイルを用意する |
| **優先度** | P2 |
| **担当者** | Claude |
| **着手日** | 2026-03-03 |

## 概要

音階バブルモードで使用するド・レ・ミ・ファ・ソ・ラ・シの7音の音声ファイルを準備する。
Python スクリプトで倍音付きサイン波を合成し、mp3 形式で生成する（TASK-018 と同様のパターン）。

## 調査結果

### 現状
- `AudioService.playNote(note: String)` が定義済みだが中身は `playSound(named: note)` を呼ぶだけ（TODO状態）
- `Sounds.swift` に `note_do` ～ `note_si` の定数が定義済み
- `Resources/Sounds/` に既存効果音（correct.mp3等）はあるが、音階ファイルは一切なし
- `lame` (3.100) が Homebrew でインストール済み
- Python 3.14.2 が使用可能

### 推奨アプローチ

**Python スクリプトによる mp3 ファイル生成**を採用する。
- TASK-018 で同様の手法で効果音を生成した実績あり
- 倍音付きサイン波（基音 + 2倍音30% + 3倍音15%）で木琴に近い明るい音色を実現
- 既存の `AudioService.playSound(named:)` がそのまま使える
- ファイル命名は `Sounds.swift` の定数に合わせる（`note_do.mp3` ～ `note_si.mp3`）

### 音階の周波数

| 音名 | ファイル名 | 定数 | 周波数 |
|------|-----------|------|--------|
| ド | note_do.mp3 | SoundFiles.noteDo | C4: 261.63 Hz |
| レ | note_re.mp3 | SoundFiles.noteRe | D4: 293.66 Hz |
| ミ | note_mi.mp3 | SoundFiles.noteMi | E4: 329.63 Hz |
| ファ | note_fa.mp3 | SoundFiles.noteFa | F4: 349.23 Hz |
| ソ | note_so.mp3 | SoundFiles.noteSo | G4: 392.00 Hz |
| ラ | note_la.mp3 | SoundFiles.noteLa | A4: 440.00 Hz |
| シ | note_si.mp3 | SoundFiles.noteSi | B4: 493.88 Hz |

## 作業項目

- [x] `tools/generate_notes.py` を作成する（倍音付きサイン波で音階 mp3 を生成するスクリプト）
- [x] スクリプトを実行して7音の mp3 ファイルを生成する（`Resources/Sounds/` に配置）
- [x] `AudioService.playNote()` の実装を整備する
- [x] `docs/designs/06_sound_spec.md` を更新する（音階ファイル名・実装チェックリスト・更新履歴）

## 実施内容

### 2026-03-03 - スクリプトを実行して7音の mp3 ファイルを生成する

- `python3 tools/generate_notes.py` をプロジェクトルートで実行した
- `/opt/homebrew/bin/lame` (3.100) を使用して WAV → MP3（128kbps）変換を行った
- 倍音付きサイン波（基音100% + 2倍音30% + 3倍音15%）で合成、フェードイン0.05秒・フェードアウト0.2秒、0.8秒の音声を生成した
- 全7ファイルがエラーなく生成された（各ファイル 13,791 bytes）

**生成されたファイル:**
- `PoppingShower/PoppingShower/Resources/Sounds/note_do.mp3` (C4: 261.63 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_re.mp3` (D4: 293.66 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_mi.mp3` (E4: 329.63 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_fa.mp3` (F4: 349.23 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_so.mp3` (G4: 392.00 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_la.mp3` (A4: 440.00 Hz)
- `PoppingShower/PoppingShower/Resources/Sounds/note_si.mp3` (B4: 493.88 Hz)

### 2026-03-03 - tools/generate_notes.py を作成する

- `tools/generate_notes.py` を新規作成した
- 既存の `tools/generate_icons.py` のスタイル（ファイル先頭のdocstring・設定定数のまとめ・main関数構成）を踏襲した
- 倍音付きサイン波（基音100% + 2倍音30% + 3倍音15%）で7音のサンプルを生成する `generate_samples()` 関数を実装した
- フェードイン（0.05秒）・フェードアウト（0.2秒）を `generate_samples()` 内で適用した
- 合計振幅（1.45）で正規化してクリッピングを防止する処理を実装した
- Python 標準ライブラリの `wave` モジュールを使って16bitモノラルWAVを書き出す `write_wav()` 関数を実装した
- `subprocess` で `/opt/homebrew/bin/lame` を呼び出し WAV → MP3（128kbps）変換する `convert_to_mp3()` 関数を実装した
- `tempfile` で一時WAVファイルを生成し、MP3変換後に削除する安全なフローを実装した
- 出力先ディレクトリ・lameコマンドの存在チェックを `main()` の冒頭で行い、存在しない場合は `FileNotFoundError` を送出するようにした

**作成ファイル:**
- `tools/generate_notes.py`（新規作成）

### 2026-03-03 - AudioService.playNote() の実装を整備する

- `playVoice(named:)` の TODO コメントを削除し、`playSound(named:)` と同じ仕組みで独立実装した（音量倍率 1.0）
- `// MARK: - ボイス再生` セクションを追加し、DocComment・エラーログを整備した
- `playNote(note:)` の TODO コメントを削除し、音階専用として独立実装した（音量倍率 `soundEffectVolume * 0.85`）
- `// MARK: - 音階再生` セクションを追加し、DocComment・エラーログを整備した
- ファイル検索は `Resources/Sounds` → `Sounds` → Bundle ルートの順でフォールバックする形を維持した

**更新ファイル:**
- `PoppingShower/PoppingShower/Services/AudioService.swift`

## 関連ファイル

- `PoppingShower/PoppingShower/Services/AudioService.swift`
- `PoppingShower/PoppingShower/Constants/Sounds.swift`
- `tools/generate_notes.py`（新規作成）
- `docs/designs/06_sound_spec.md`

### 2026-03-03 - docs/designs/06_sound_spec.md を更新する

- 「個別ファイル」の音階ファイル名を `note_C.mp3` 形式から `note_do.mp3` 形式（`Sounds.swift` の定数と一致する命名）に修正した
- 各ファイルの周波数と `SoundFiles` 定数名も明記した
- 「音源生成方法（2026-03-03 実施）」のブロックを追記し、`tools/generate_notes.py` による Python スクリプト生成・倍音付きサイン波方式・生成パラメータを記録した
- 音量設定テーブルに「音階への適用」行（`soundEffectVolume * 0.85`）を追記した
- 実装チェックリストの音階7音（ド〜シ）を `[ ]` から `[x]` に更新し、ファイル名も併記した
- 更新履歴に 2026-03-03 の音階サウンド生成・AudioService 整備完了エントリを追加した

**更新ファイル:**
- `docs/designs/06_sound_spec.md`

## 更新履歴

| 日付 | 内容 |
|------|------|
| 2026-03-03 | docs/designs/06_sound_spec.md 更新（音階ファイル名修正・生成方法追記・チェックリスト完了・更新履歴追記） |
| 2026-03-03 | タスク作成 |
