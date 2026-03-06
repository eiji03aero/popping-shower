# TASK-018: 効果音の収集または作成

## 基本情報
| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-018 |
| **タスク名** | 効果音の収集または作成 |
| **目的** | ゲーム体験を豊かにする効果音を用意する |
| **優先度** | P1 |
| **担当者** | Claude |
| **着手日** | 2026-03-03 |
| **関連ドキュメント** | docs/designs/06_sound_spec.md |

---

## 調査結果

### 既存の音声ファイル（Resources/Sounds/）
| ファイル | 状態 | 用途 |
|---|---|---|
| bubble_pop_correct.mp3 | ✅ 存在 | 正解バブルタップ時 |
| bubble_pop_wrong.mp3 | ✅ 存在 | 不正解バブルタップ時 |
| applause.mp3 | ✅ 存在 | ゲーム完了時 |
| sparkle.mp3 | ✅ 存在 | エフェクト時（未呼び出し） |
| correct.mp3 | ❌ 不足 | 正解音（ピンポン♪）|
| incorrect.mp3 | ❌ 不足 | 不正解音（仕様未定義）|

### 未使用サウンドの呼び出し状況
- `SoundFiles.correct` → どこからも呼ばれていない
- `SoundFiles.incorrect` → どこからも呼ばれていない
- `SoundFiles.sparkle` → SparkleEffectView で未呼び出し

### 生成方針
- Python標準ライブラリ（wave + struct + math）でWAV生成
- macOS標準の `afconvert` でWAV→MP3変換
- `numpy`/`pydub`/`ffmpeg` は不要

---

## 作業項目

- [x] correct.mp3 の生成（C5→G5の2音階上昇音、0.5秒）
- [x] incorrect.mp3 の仕様決定と生成（G4→E4の下降音、幼児向けやわらか失敗音）
- [x] docs/designs/06_sound_spec.md を更新（incorrect.mp3 の仕様追記・チェックリスト更新）
- [x] sparkle.mp3 と correct.mp3 のコード内呼び出しを追加（SparkleEffectView・ResultViewModel）
- [x] 動作確認（DEBUG ログに「音声ファイルが見つかりません」が出ないこと）

---

## 実施内容

### 2026-03-03 - incorrect.mp3 の生成
- 仕様: G4（392Hz）→ E4（330Hz）の下降音、合計0.6秒、幼児向けやわらかい失敗音
- Python 標準ライブラリ（wave, struct, math）で WAV を生成
- lame で WAV → MP3 (128kbps) に変換
- 生成ファイル: PoppingShower/PoppingShower/Resources/Sounds/incorrect.mp3

### 2026-03-03 - docs/designs/06_sound_spec.md の更新
- incorrect.mp3 の仕様エントリを追記
- correct.mp3 の出典欄に「Pythonで自動生成」を記載
- 実装チェックリストを更新（correct.mp3、incorrect.mp3 にチェック追加）
- 更新履歴を記録

### 2026-03-03 - サウンド呼び出しをコードに追加
- SparkleEffectView.swift: onAppear に sparkle.mp3 の呼び出しを追加
- ResultViewModel.swift: クリア演出タイミングに correct.mp3 の呼び出しを追加

### 2026-03-03 - correct.mp3 の生成
- Python 標準ライブラリ（wave, struct, math）で WAV を生成
  - C5（523.25Hz）: 0.2秒、フェードイン 0.02秒、フェードアウト 0.05秒
  - G5（783.99Hz）: 0.3秒、フェードイン 0.02秒、フェードアウト 0.05秒
  - 合計 0.5秒、サンプルレート 44100Hz、モノラル 16bit
  - RMS 0.5 になるよう音量スケール調整
- `lame` (Homebrew) を使って WAV → MP3 (128kbps) に変換
  - afconvert での MP3 直接生成は macOS では非対応のため lame を採用
- 生成ファイル: PoppingShower/PoppingShower/Resources/Sounds/correct.mp3（9,194 bytes）

---

### 2026-03-03 - 動作確認

**チェック結果: 全項目OK**

#### 1. 音声ファイルの存在確認
Resources/Sounds/ に以下の6ファイルが全て存在することを確認：
- applause.mp3 ✅
- bubble_pop_correct.mp3 ✅
- bubble_pop_wrong.mp3 ✅
- sparkle.mp3 ✅
- correct.mp3 ✅
- incorrect.mp3 ✅

#### 2. SoundFiles定数との整合性確認
Constants/Sounds.swift の定数（音階・ボイス系を除く）と対応ファイルの整合性：
| 定数 | ファイル | 状態 |
|------|------|------|
| SoundFiles.bubblePopCorrect | bubble_pop_correct.mp3 | ✅ |
| SoundFiles.bubblePopWrong | bubble_pop_wrong.mp3 | ✅ |
| SoundFiles.correct | correct.mp3 | ✅ |
| SoundFiles.incorrect | incorrect.mp3 | ✅ |
| SoundFiles.applause | applause.mp3 | ✅ |
| SoundFiles.sparkle | sparkle.mp3 | ✅ |

#### 3. コード変更の確認
- SparkleEffectView.swift の onAppear に `AudioService.shared.playSound(named: SoundFiles.sparkle)` ✅
- ResultViewModel.swift の startAnimationSequence に `AudioService.shared.playSound(named: SoundFiles.correct)` ✅（スター表示のたびに呼び出し）

#### 4. Xcodeプロジェクトへの登録確認
project.pbxproj が **PBXFileSystemSynchronizedRootGroup** を採用している（Xcode 16の機能）。
このため、`PoppingShower/` フォルダ配下のファイルはフォルダに置くだけで自動的にBundleに含まれる。
個別ファイルをpbxprojに追記する必要はない。correct.mp3・incorrect.mp3 も含め全6ファイルは自動でBundle対象となっている。

---

## 更新履歴
| 日付 | 内容 |
|------|------|
| 2026-03-03 | タスク作成 |
| 2026-03-03 | correct.mp3 を生成（Python WAV生成 + lame MP3変換） |
| 2026-03-03 | incorrect.mp3 を生成（G4→E4下降音、Python WAV生成 + lame MP3変換） |
| 2026-03-03 | 動作確認完了（全6ファイル存在・定数整合・コード呼び出し・Xcode登録を確認） |
