# TASK-016: アイコン・ロゴデザイン

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-016 |
| **タスク名** | アイコン・ロゴデザイン |
| **目的** | App Storeやホーム画面で目を引くアプリアイコンと、アプリ内で使用するロゴ・モードアイコンを作成する |
| **優先度** | P2 |
| **担当者** | Claude |
| **着手日** | 2026-03-02 |
| **関連ドキュメント** | docs/designs/04_ui_ux_guideline.md |

---

## 調査結果

### 現状
- `AppIcon.appiconset/Contents.json` は存在するが、実際のPNG画像ファイルは未配置
- Contents.json は通常・ダークモード・ティンテッドの3バリエーション定義済み（すべて 1024x1024）
- カラーパレット（ソフトビビッド配色）は確定済み
- ゲームモードは現在絵文字（🎨🔷🎵）で表現中
- Python 標準ライブラリ（`struct` + `zlib`）でPILなしでPNG生成可能
- macOS 組み込みの `sips` コマンドも利用可能

---

## 作業項目

- [x] アプリアイコン生成スクリプトを作成する（tools/generate_icons.py）
- [x] AppIcon.appiconset/Contents.json に filename フィールドを追加する
- [x] ゲームモードSVGアイコンを作成する（3種）
- [x] ロゴSVGファイルを作成する
- [x] SVGアイコンをXcodeアセットカタログに登録し、GameMode.swift を更新する
- [x] デザイン仕様書（04_ui_ux_guideline.md）を更新する

---

## 作業計画の詳細

### 作業項目1: アプリアイコン生成スクリプト（tools/generate_icons.py）
- Python標準ライブラリ（`struct`, `zlib`）のみで1024x1024 PNGを生成
- 3種類のアイコン画像を生成：
  - **通常版**: 水色（#6BCDFF）から青（#6B8FFF）への放射グラデーション背景 + 白いシャボン玉3つ
  - **ダークモード版**: 濃紺（#1A2A4A）背景 + シャボン玉デザイン
  - **ティンテッド版**: グレースケール版
- 出力先: `PoppingShower/PoppingShower/Resources/Assets.xcassets/AppIcon.appiconset/`

### 作業項目2: Contents.json に filename 追加
- `AppIcon.png`（通常）、`AppIcon-Dark.png`（ダーク）、`AppIcon-Tinted.png`（ティンテッド）を登録

### 作業項目3: ゲームモードSVGアイコン（3種）
- `mode_color_number.svg`: 3色バブル + 数字「1 2 3」
- `mode_pattern.svg`: 青菱形が連なるパターン
- `mode_music.svg`: 水色バブル + 音符（♪）
- viewBox: `0 0 120 120`、ソフトビビッド配色準拠

### 作業項目4: ロゴSVGファイル
- `logo_popping_shower.svg`
- 「Popping Shower」2行テキスト + シャボン玉装飾
- viewBox: `0 0 400 200`、背景透明

### 作業項目5: SVGアイコンのXcode登録 + GameMode.swift 更新
- Assets.xcassets に imageSet として登録
- `GameMode.iconName: String` プロパティを追加（既存 `icon` 絵文字は残す）

### 作業項目6: ドキュメント更新
- `docs/designs/04_ui_ux_guideline.md` のアイコンセクションを更新
- 更新履歴を追加

---

## 実施内容

### 2026-03-02 - ロゴSVGの作成
- logo_popping_shower.svg を作成（400x200、背景透明）
- 「Popping」水色・「Shower」青のテキスト2行 + シャボン玉装飾6個

### 2026-03-02 - ゲームモードSVGアイコンの作成
- PoppingShower/PoppingShower/Resources/Icons/ ディレクトリを作成
- mode_color_number.svg（赤青緑バブル＋数字）を作成
- mode_pattern.svg（菱形パターン）を作成
- mode_music.svg（シャボン玉＋音符）を作成

### 2026-03-02 - Contents.json にファイル名を追加
- AppIcon.appiconset/Contents.json の各エントリに filename フィールドを追加
- AppIcon.png（通常）、AppIcon-Dark.png（ダーク）、AppIcon-Tinted.png（ティンテッド）を登録

### 2026-03-02 - SVGアイコンのXcode登録とGameMode.swift更新
- Assets.xcassets に4つの imageset を作成（ModeColorNumber, ModePattern, ModeMusic, LogoPoppingShower）
- 各 imageset に SVG ファイルをコピーし Contents.json を作成
- GameMode.swift に `iconName: String` プロパティを追加
- ⚠️ Xcode project.pbxproj への登録はユーザーによる手動作業が必要

### 2026-03-02 - ドキュメント更新
- docs/designs/04_ui_ux_guideline.md のアイコンセクションを確定仕様で更新
- AppIcon・ゲームモードアイコン・ロゴの仕様を記録
- 更新履歴に追加

### 2026-03-02 - アプリアイコン生成スクリプトの作成

- Python 標準ライブラリ（`struct`, `zlib`）のみでPNG生成するスクリプトを実装（PIL不使用）
- `tools/` ディレクトリを新規作成し、`tools/generate_icons.py` を配置
- 以下の3種類のアイコンを1024x1024px で生成：
  - `AppIcon.png`（通常版）: 水色(#6BCDFF)→青(#6B8FFF)の放射グラデーション背景 + 白いシャボン玉3つ + 角丸230px
  - `AppIcon-Dark.png`（ダーク版）: 濃紺(#1A2A4A)単色背景 + 白いシャボン玉3つ（alpha=200）+ 角丸230px
  - `AppIcon-Tinted.png`（ティンテッド版）: 通常版をBT.601輝度変換でグレースケール化
- シャボン玉デザイン: 半透明白（本体）+ ハイライト楕円（左上、alpha=80%）+ 白い輪郭線（2px）
- `python3 tools/generate_icons.py` でスクリプト実行を確認、3ファイルの生成を確認済み

**作成・更新したファイル：**
- `tools/generate_icons.py`（新規作成）
- `PoppingShower/PoppingShower/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png`（新規生成、54KB）
- `PoppingShower/PoppingShower/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-Dark.png`（新規生成、14KB）
- `PoppingShower/PoppingShower/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-Tinted.png`（新規生成、47KB）

---

## 更新履歴
| 日付 | 内容 |
|------|------|
| 2026-03-02 | タスクファイル作成 |
