# サウンド仕様書（Sound Specification）

## 概要
Popping Showerで使用する全ての音声素材とその仕様

---

## サウンドの役割

### 幼児向け配慮
- **優しい音**: 刺激が強すぎない
- **明るい音**: ポジティブな雰囲気
- **分かりやすい**: 正解・不正解が音で分かる
- **楽しい**: 音自体が遊びの一部

---

## 効果音リスト

### 1. バブル関連

#### バブル破裂音（正解時）
```
ファイル名: bubble_pop_correct.mp3
音色: ポン♪（明るく弾けるような音）
長さ: 0.3秒
音量: 80%
音階: C5（ド）
備考: 正しいバブルを割った時
```

#### バブル破裂音（不正解時）
```
ファイル名: bubble_pop_wrong.mp3
音色: ぷにゅ（柔らかく優しい音）
長さ: 0.4秒
音量: 60%
音階: なし（非音階）
備考: 間違ったバブルを割った時、怒らない音
```

### 2. フィードバック音

#### 正解音
```
ファイル名: correct.mp3
音色: ピンポン♪（2音階上昇）
長さ: 0.5秒
音量: 90%
音階: C5 → G5
備考: ステージクリア、正解時
出典: Pythonで自動生成（wave モジュール + lame MP3変換）
```

#### 不正解音
```
ファイル名: incorrect.mp3
音色: G4（392Hz）→ E4（330Hz）の下降音
長さ: 0.6秒（G4: 0.25秒 + E4: 0.35秒）
音量: 80%
音階: G4 → E4
備考: 不正解時の効果音（幼児向けのやわらかい失敗音）
出典: Pythonで自動生成（wave モジュール + lame MP3変換）
```

#### クリア音
```
ファイル名: stage_clear.mp3
音色: ファンファーレ（短め）
長さ: 1.5秒
音量: 100%
備考: ステージクリア時
```

#### パーフェクト音
```
ファイル名: perfect.mp3
音色: キラキラファンファーレ
長さ: 2.0秒
音量: 100%
備考: ★3つ獲得時
```

### 3. UI操作音

#### ボタンタップ音
```
ファイル名: button_tap.mp3
音色: ポコッ（軽快な音）
長さ: 0.1秒
音量: 50%
備考: ボタンをタップした時
```

#### 画面遷移音
```
ファイル名: transition.mp3
音色: シュッ（滑らかな音）
長さ: 0.2秒
音量: 40%
備考: 画面切り替え時
```

### 4. 特殊音

#### スター出現音
```
ファイル名: star_appear.mp3
音色: キラーン♪
長さ: 0.5秒
音量: 80%
備考: スターが1つずつ表示される時
```

#### 拍手音
```
ファイル名: applause.mp3
音色: 拍手（優しめ）
長さ: 2.0秒
音量: 70%
備考: 結果画面で再生
```

#### キラキラ音
```
ファイル名: sparkle.mp3
音色: キラキラ（高音の粒）
長さ: 1.0秒
音量: 60%
備考: エフェクトと同時再生
```

---

## 音階サウンド

### 音階バブル用

#### 基本仕様
```
楽器: 木琴 or オルゴール or ピアノ（優しい音色）
音域: C4〜C5（1オクターブ）
長さ: 各0.5秒（余韻含む）
音量: 85%
フォーマット: mp3
```

#### 個別ファイル
```
note_do.mp3  (ド) C4: 261.63 Hz  ← SoundFiles.noteDo
note_re.mp3  (レ) D4: 293.66 Hz  ← SoundFiles.noteRe
note_mi.mp3  (ミ) E4: 329.63 Hz  ← SoundFiles.noteMi
note_fa.mp3  (ファ) F4: 349.23 Hz ← SoundFiles.noteFa
note_so.mp3  (ソ) G4: 392.00 Hz  ← SoundFiles.noteSo
note_la.mp3  (ラ) A4: 440.00 Hz  ← SoundFiles.noteLa
note_si.mp3  (シ) B4: 493.88 Hz  ← SoundFiles.noteSi
```

#### 音源生成方法（2026-03-03 実施）
```
生成スクリプト: tools/generate_notes.py
生成方式: Python スクリプト（倍音付きサイン波）
波形合成: 基音 100% + 2倍音 30% + 3倍音 15%
長さ: 0.8秒（フェードイン 0.05秒・フェードアウト 0.2秒）
変換: /opt/homebrew/bin/lame 3.100 で WAV → MP3（128kbps）変換
ファイルサイズ: 各 13,791 bytes
```

### パターンモードの音階フィードバック仕様

- **正解タップ時**: ステップインデックスに対応する音階を1音再生
  - Step 0 → ド (note_do)
  - Step 1 → レ (note_re)
  - Step 2 → ミ (note_mi)
  - Step 3 以降 → ファ/ソ/ラ/シ
- **パターン完成時**: `playNoteSequence` で音階シーケンスを連続再生
  - interval: 0.45秒
  - 完成メロディ終了後 → 拍手(applause) → 0.5秒後に結果画面へ遷移
- **AudioService.playNoteSequence(notes:interval:completion:)**
  - notes配列が空の場合は即座にcompletion呼び出し
  - totalDuration = interval × (notes.count - 1) + 0.8秒 後にcompletion呼び出し

---

## ボイス音声

### 褒め言葉ボイス

#### すごいね！
```
ファイル名: voice_great.mp3
トーン: 明るく元気
長さ: 1.0秒
音量: 90%
使用タイミング: ★2つ獲得時
```

#### よくできたね！
```
ファイル名: voice_well_done.mp3
トーン: 温かく優しい
長さ: 1.2秒
音量: 90%
使用タイミング: ★3つ獲得時
```

#### やったー！
```
ファイル名: voice_yay.mp3
トーン: 嬉しそう
長さ: 0.8秒
音量: 90%
使用タイミング: パーフェクトクリア時
```

### ボイス収録仕様
- **声質**: 優しい女性の声または中性的な声
- **スピード**: ゆっくりめ（幼児が聞き取りやすい）
- **音質**: クリアで聞き取りやすい
- **背景音**: なし（ボイスのみ）

#### 音源生成方法（2026-03-04 実施）
```
生成スクリプト: tools/generate_voices.py
生成方式: macOS say コマンド（TTS）
音声: Kyoko（日本語女性音声）
読み上げ速度: 140 wpm（幼児向けにゆっくりめ）
変換: /opt/homebrew/bin/lame で AIFF → MP3（128kbps）変換
ファイルサイズ:
  voice_great.mp3:     12,119 bytes
  voice_well_done.mp3: 17,135 bytes
  voice_yay.mp3:       10,866 bytes
```

---

## メロディデータ

### お手本メロディ（音階モード用）

#### レベル1用

**メロディ1: ドレミ**
```json
{
  "id": "melody_doremi",
  "name": "ドレミ",
  "notes": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "E", "duration": 0.5}
  ]
}
```

**メロディ2: ミレド**
```json
{
  "id": "melody_miredo",
  "name": "ミレド",
  "notes": [
    {"pitch": "E", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "C", "duration": 0.5}
  ]
}
```

#### レベル2用

**メロディ3: チューリップ（一部）**
```json
{
  "id": "melody_tulip",
  "name": "チューリップ",
  "notes": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "D", "duration": 0.5},
    {"pitch": "E", "duration": 0.5},
    {"pitch": "C", "duration": 0.5},
    {"pitch": "E", "duration": 0.5}
  ]
}
```

**メロディ4: ぶんぶんぶん（一部）**
```json
{
  "id": "melody_bunbunbun",
  "name": "ぶんぶんぶん",
  "notes": [
    {"pitch": "G", "duration": 0.5},
    {"pitch": "E", "duration": 0.5},
    {"pitch": "E", "duration": 0.5},
    {"pitch": "F", "duration": 0.5},
    {"pitch": "D", "duration": 0.5}
  ]
}
```

#### レベル3用

**メロディ5: きらきら星（一部）**
```json
{
  "id": "melody_twinkle",
  "name": "きらきら星",
  "notes": [
    {"pitch": "C", "duration": 0.5},
    {"pitch": "C", "duration": 0.5},
    {"pitch": "G", "duration": 0.5},
    {"pitch": "G", "duration": 0.5},
    {"pitch": "A", "duration": 0.5},
    {"pitch": "A", "duration": 0.5},
    {"pitch": "G", "duration": 1.0}
  ]
}
```

---

## 音声ファイル仕様

### 技術仕様
```
フォーマット: mp3
ビットレート: 128kbps
サンプリングレート: 44.1kHz
チャンネル: モノラル（効果音）、ステレオ（BGM・ボイス）
正規化: -3dB（音割れ防止）
```

### ファイルサイズ目安
```
効果音: 10〜50KB/個
音階: 20〜30KB/個
ボイス: 50〜100KB/個
BGM（オプション）: 1〜3MB/曲
```

---

## サウンド再生制御

### 音量設定
```
マスター音量: ユーザー設定可能（0〜100%）
効果音: マスター × 80%
ボイス: マスター × 90%
BGM: マスター × 60%（オプション）
```

### 音量設定の保存・読み込み（実装済み）

| 項目 | 仕様 |
|------|------|
| 保存先 | UserData.soundVolume（Double 0.0〜1.0）を JSON エンコードし UserDefaults キー `user_settings` に保存 |
| 保存タイミング | 設定画面の音量スライダー操作時。SettingsViewModel.updateVolume(_:) で即座に StorageService.saveUserData() を呼び出し |
| 読み込み（起動時） | AudioService.init() で StorageService.loadUserData() を実行。userData.soundVolume を Float に変換して soundEffectVolume に設定 |
| 読み込み（設定画面表示時） | SettingsViewModel 初期化時に StorageService.loadUserData() で soundVolume を取得し @Published に反映 |
| 効果音への適用 | AudioService.playSound(named:) 内で player.volume = soundEffectVolume を設定して再生 |
| 音階への適用 | AudioService.playNote(note:) 内で player.volume = soundEffectVolume * 0.85 を設定して再生（効果音より少し小さめ） |
| プレビュー再生 | 設定画面のスライダーを離した時（onEditingChanged(false)）に bubble_pop_correct を再生し、現在の音量で確認可能 |

### 同時再生
```
最大同時再生数: 8音
優先順位:
1. ボイス（最優先）
2. 効果音（正解・クリア）
3. 音階
4. UI音
5. BGM（最低優先）
```

### フェード処理
```
フェードイン: 200ms
フェードアウト: 300ms
画面遷移時: 現在の音をフェードアウト
```

---

## 音源の調達

### オプション1: フリー素材
- **サイト**: 効果音ラボ、魔王魂、DOVA-SYNDROME など
- **ライセンス**: 商用利用可能なもの
- **コスト**: 無料

### オプション2: 制作依頼
- **依頼先**: サウンドクリエイター
- **コスト**: 有料（要見積もり）
- **メリット**: オリジナル、統一感

### オプション3: 自作
- **ツール**: GarageBand、Audacity など
- **コスト**: 無料（時間はかかる）

### 決定事項
- [x] 選定方法: フリー素材（キラキラ効果音工房）
- [x] 理由: 商用利用無料・使用報告不要・クレジット表記不要で、幼児向けゲームに適した音質の素材が揃っている

#### バブル破裂音の出典（2026-02-28 配置済み）
| ファイル名 | 出典 | 備考 |
|------------|------|------|
| bubble_pop_correct.mp3 | キラキラ効果音工房「ポン」カテゴリ（free_sound1067.mp3） | 明るく弾けるポン音 |
| bubble_pop_wrong.mp3 | キラキラ効果音工房「水・氷」カテゴリ 氷2（free_sound30.mp3） | 柔らかく優しい音 |

#### 拍手・キラキラ音の出典（2026-02-28 配置済み）
| ファイル名 | 出典 | 備考 |
|------------|------|------|
| applause.mp3 | エスフェクツ「二人で拍手（ぱちぱちぱち）」（386.mp3） | 優しめの拍手、約2秒。キラキラ効果音工房に拍手カテゴリが無いため代替採用 |
| sparkle.mp3 | キラキラ効果音工房「魔法」カテゴリ キラキラ14（034_se_kirakira14.mp3） | 高音の粒感のあるキラキラ音、約1秒 |

- **ライセンス**: 商用利用無料、使用報告不要、クレジット表記不要（キラキラ効果音工房・エスフェクツ利用規約準拠）
- **URL**: キラキラ効果音工房 https://www.kirakira-soundeffect.com/、エスフェクツ https://esffects.net/

---

## BGM（オプション）

### タイトル画面BGM
```
雰囲気: 明るく楽しい
テンポ: ゆったり（80〜100 BPM）
長さ: 1〜2分（ループ）
音量: 60%
```

### ゲーム中BGM
```
雰囲気: 軽快だが邪魔にならない
テンポ: 適度（100〜120 BPM）
長さ: 1〜2分（ループ）
音量: 50%
備考: オフにできるように
```

---

## 実装チェックリスト

### 効果音
- [x] バブル破裂音（正解）
- [x] バブル破裂音（不正解）
- [x] 正解音
- [x] 不正解音
- [ ] クリア音
- [ ] パーフェクト音
- [ ] ボタンタップ音
- [ ] 画面遷移音
- [ ] スター出現音
- [x] 拍手音
- [x] キラキラ音

### 音階
- [x] ド (note_do.mp3)
- [x] レ (note_re.mp3)
- [x] ミ (note_mi.mp3)
- [x] ファ (note_fa.mp3)
- [x] ソ (note_so.mp3)
- [x] ラ (note_la.mp3)
- [x] シ (note_si.mp3)

### ボイス
- [x] すごいね！ (voice_great.mp3)
- [x] よくできたね！ (voice_well_done.mp3)
- [x] やったー！ (voice_yay.mp3)

### メロディ
- [ ] レベル1用メロディ（2〜3曲）
- [ ] レベル2用メロディ（2〜3曲）
- [ ] レベル3用メロディ（2〜3曲）

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-04 | パターンモードの音階フィードバック仕様を追記（playNoteSequence・ステップ→音階マッピング・TASK-022） | Claude |
| 2026-03-04 | ボイス音声3ファイル生成完了（voice_great.mp3・voice_well_done.mp3・voice_yay.mp3）、ResultViewModelにボイス再生追加（TASK-020） | Claude |
| 2026-03-03 | 音階サウンドファイル生成完了（note_do.mp3 ～ note_si.mp3）、AudioService.playNote() 整備完了（TASK-019） | Claude |
| 2026-03-03 | correct.mp3・incorrect.mp3 を生成（TASK-018） | Claude |
| 2026-02-28 | 音量設定の保存・読み込み仕様を追記（UserData/StorageService/AudioService 連携） | Claude |
| 2026-02-28 | 拍手音・キラキラ音の音源配置、出典テーブル・実装チェックリストを更新 | Claude |
| 2026-02-28 | バブル破裂音（正解・不正解）の音源配置、フリー素材選定 | Claude |
| 2026-02-28 | 実装チェックリスト（バブル破裂音）にチェック、音源調達の決定事項に出典テーブルを追記 | Claude |
| YYYY-MM-DD | 初版作成 | - |
