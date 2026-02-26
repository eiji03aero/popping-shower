# Popping Shower - ゲーム仕様書（概要）

> **注意**: この文書は初期の仕様概要です。詳細な仕様は `docs/` ディレクトリ配下の各ドキュメントを参照してください。

---

## ゲーム概要
幼児向けの知育バブルゲーム。バブルをタップして割ることで、色・数・パターン認識・音感を楽しく学べる。

### ターゲット
- 幼児（2〜5歳程度）
- 脳の発達を助ける知育要素を含む
- iPhone向けのシンプルなタップゲーム

---

## コアコンセプト
- **シンプル**: バブルをタップして割る直感的な操作
- **知育**: 遊びながら学べる教育的要素
- **短時間**: 1プレイ1〜2分で達成感
- **親子のつながり**: 両親の写真で褒められる特別な体験

---

## ゲームモード概要

### 1. 色と数の認識モード
色の識別と数のカウント能力を育てるモード。指定された色のバブルを指定された個数タップする。

→ 詳細: [docs/05_game_design.md](docs/05_game_design.md#色と数の認識モード)

### 2. パターン認識モード
順序やパターンを理解する力を育てるモード。お手本のパターン通りにバブルをタップする。

→ 詳細: [docs/05_game_design.md](docs/05_game_design.md#パターン認識モード)

### 3. 音階バブルモード
音感や音楽的感覚を育てるモード。フリープレイとメロディチャレンジの2つのサブモード。

→ 詳細: [docs/05_game_design.md](docs/05_game_design.md#音階バブルモード)

---

## 特徴的な機能

### 両親写真機能
クリア時に両親の写真が表示され、褒めてもらえる特別な体験。

→ 詳細: [docs/05_game_design.md](docs/05_game_design.md#ごほうび・達成感システム)

### スター評価システム
各ステージで1〜3つのスターを獲得。成績に応じてエフェクトが豪華に。

→ 詳細: [docs/05_game_design.md](docs/05_game_design.md#スター評価システム)

---

## 詳細仕様の参照先

各項目の詳細は以下のドキュメントを参照してください：

- **技術仕様**: [docs/01_technical_design.md](docs/01_technical_design.md)
- **データ設計**: [docs/02_data_design.md](docs/02_data_design.md)
- **画面設計**: [docs/03_screen_design.md](docs/03_screen_design.md)
- **UI/UX**: [docs/04_ui_ux_guideline.md](docs/04_ui_ux_guideline.md)
- **ゲームルール**: [docs/05_game_design.md](docs/05_game_design.md)
- **サウンド**: [docs/06_sound_spec.md](docs/06_sound_spec.md)
- **エフェクト**: [docs/07_effect_spec.md](docs/07_effect_spec.md)
- **ステージ**: [docs/08_stage_level_design.md](docs/08_stage_level_design.md)
- **テスト**: [docs/09_test_spec.md](docs/09_test_spec.md)

---

## 開発優先順位

### フェーズ1（MVP）
1. 色と数の認識モード（基本）
2. 基本的なバブル割り機能
3. シンプルなスター評価
4. 両親写真表示機能

### フェーズ2
1. パターン認識モード
2. 音階バブルモード
3. より豪華なエフェクト

### フェーズ3
1. 難易度調整
2. ステージ追加
3. 細かいUI改善

→ 詳細: [TODO.md](TODO.md)