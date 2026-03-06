# TASK-025: フリープレイモードの実装

## 基本情報

| 項目 | 内容 |
|------|------|
| **Task ID** | TASK-025 |
| **タスク名** | フリープレイモードの実装 |
| **目的** | 音階バブルモードの基本機能（フリープレイ）を提供 |
| **優先度** | P2 |
| **担当者** | Claude |
| **着手日** | 2026-03-06 |

---

## 概要

自由に音階バブルを割って遊べるフリープレイモードを実装する。

- 7つの音階バブル（ド・レ・ミ・ファ・ソ・ラ・シ）が常に画面に表示される
- タップすると「その音階の音が鳴る」→「バブルが割れる」→「すぐ復活する（エンドレス）」
- スコアなし・時間制限なし・お題なし
- 純粋に音を楽しむモード
- 終了は戻るボタンのみ

---

## 調査結果

### 現在の実装状況
- **MusicModeView.swift**: `Text("Music Mode View")` のスタブのみ（TODOコメントあり）
- **AudioService**: `playNote(note:)` メソッド実装済み
- **音階ファイル**: `note_do.mp3` 〜 `note_si.mp3` の7ファイルが `Resources/Sounds/` に配置済み
- **BubbleView.swift**: ラベル表示機能なし（色の円のみ）
- **BubbleGenerator.swift**: `Stage` に依存しているため、フリープレイには使用しない

### 音階 × カラーマッピング
| 音階 | 色 | ラベル |
|------|-----|--------|
| note_do | .red | ド |
| note_re | .orange | レ |
| note_mi | .yellow | ミ |
| note_fa | .green | ファ |
| note_so | .cyan | ソ |
| note_la | .blue | ラ |
| note_si | .purple | シ |

---

## 作業項目

- [x] `BubbleView.swift` に音階ラベル表示用の `label` オプション引数を追加する
- [x] `MusicFreePlayViewModel.swift` を新規作成する（7音階バブルの固定配置・タップ処理・バブル復活ロジック）
- [x] `MusicModeView.swift` を全面実装する（フリープレイUI）
- [x] `docs/designs/05_game_design.md` を更新する（音階バブルモード・フリープレイ仕様を追記）
- [x] `docs/designs/03_screen_design.md` を更新する（音階モード画面の実装済みステータスに変更）
- [x] `docs/designs/07_effect_spec.md` を更新する（バブル復活アニメーション仕様を追記）

---

## 実施内容

### BubbleView.swift へのラベル表示機能追加（2026-03-06）

`PoppingShower/PoppingShower/Components/BubbleView.swift` を修正した。

**変更内容:**
- `var label: String? = nil` プロパティを追加（デフォルト `nil` のため既存コードへの影響なし）
- `body` の描画を `ZStack` でラップし、`Circle` の上に `Text` を重ねる構造に変更
- `label` が `nil` でない場合のみ `Text(label)` を表示（`if let` による条件分岐）
- フォントは `.system(size: 18, weight: .bold)`、文字色は `.white` に設定
- `scaleEffect` / `opacity` / `position` などのモディファイアは `ZStack` 全体に適用し、アニメーション動作を維持

**既存への影響:**
- `ColorNumberModeView` および `PatternModeView` の `BubbleView` 呼び出し箇所は `label` を渡していないため、デフォルト `nil` が使用され見た目に変化なし

### MusicFreePlayViewModel.swift の新規作成（2026-03-06）

`PoppingShower/PoppingShower/ViewModels/MusicFreePlayViewModel.swift` を新規作成した。

**実装内容:**

- `ObservableObject` に準拠した `final class MusicFreePlayViewModel` を定義
- `@Published private(set) var bubbles: [Bubble]` で7つのバブル状態を管理
- `noteMap`: `(note, label, color)` のタプル配列で音階×色×ラベルの対応を定義
  - ド=.red / レ=.orange / ミ=.yellow / ファ=.green / ソ=.cyan / ラ=.blue / シ=.purple
- `noteLabel(for:)`: バブルの `color` から逆引きしてラベル文字列を返す
- `startGame(bounds:)`: `bounds` の幅・高さに対するパーセンテージ位置で7バブルを固定配置
  - 上段（y=30%）: ド・レ・ミ を横3等分
  - 中段（y=55%）: ファ・ソ を横2等分
  - 下段（y=75%）: ラ・シ を横2等分
  - `bubbles.isEmpty` ガード付きで二重初期化を防止
- `handleTap(bubble:)`: タップ処理を実装
  1. `bubble.state == .visible` 以外は無視
  2. `audioService.playNote(note:)` で音を鳴らす
  3. `withAnimation(.easeOut)` で `.popping` 状態に遷移
  4. `GameConstants.bubblePopDuration` 後に `.hidden` に設定
  5. さらに0.2秒後に `withAnimation(.easeIn)` で `.visible` に復活（エンドレスループ）

**設計上の判断:**
- `PatternGameViewModel` に合わせて `@MainActor` なし + `DispatchQueue.main.asyncAfter` パターンを採用
- `[weak self]` を使用してメモリリーク防止
- `noteMap` の配列インデックスがバブルインデックスと1対1対応するため、`handleTap` での逆引きが不要でシンプルな実装になった

### MusicModeView.swift の全面実装（2026-03-06）

`PoppingShower/PoppingShower/Views/MusicModeView.swift` を全面実装した。

**実装内容:**

- `@StateObject private var viewModel = MusicFreePlayViewModel()` で ViewModel を保持
- `@Environment(\.dismiss) private var dismiss` で戻るボタン用の dismiss を取得
- `VStack` 構造: ヘッダー → GeometryReader（ゲームエリア） → Spacer
- `headerView`:
  - 左: `dismiss()` を呼ぶ戻るボタン（chevron.left アイコン、accentPrimary カラー）
  - 中央: タイトル「おとをたのしもう！」（title2 bold、textPrimary カラー）
  - 右: 幅揃えのためのダミーアイコン（opacity 0）
- `GeometryReader` で `geo.frame(in: .local)` を `.onAppear` で `viewModel.startGame(bounds:)` に渡す
- `ForEach(viewModel.bubbles)` で `.hidden` 以外のバブルを `BubbleView` で描画
- `BubbleView` に `label: viewModel.noteLabel(for: bubble)` を渡し、音階ラベルを表示
- `.id("\(bubble.id)-\(bubble.state)")` を付与し、state 変更時に View を再生成してアニメーションを正常に発火させる
- `.navigationBarBackButtonHidden(true)` でデフォルトの戻るボタンを非表示にし、カスタムボタンを使用
- フリープレイモードのため、スコア・タイマー・お題エリアは省略

**設計上の判断:**
- `ColorNumberModeView` / `PatternModeView` と同じ構造パターンで実装し、コードの一貫性を確保
- フリープレイのため ResultView への遷移・gameState の監視は不要
- タイトルは `.navigationTitle` と `headerView` の両方に設定（ナビゲーションバーとカスタムヘッダーで一致させるため）

---

### 設計ドキュメントの更新（2026-03-06）

以下の3つのドキュメントを更新した。

**`docs/designs/05_game_design.md`**
- 「サブモードA: フリープレイ」セクションを全面更新（「実装済み・TASK-025」に変更）
- 音階とカラーのマッピングテーブルを追記（ド=赤、レ=オレンジ、ミ=黄、ファ=緑、ソ=シアン、ラ=青、シ=紫）
- バブル配置（上段・中段・下段のパーセンテージ位置）を追記
- バブル復活ロジックの実装詳細（`.popping` → `.hidden` → `.visible` の遷移フロー）を追記

**`docs/designs/03_screen_design.md`**
- 画面遷移図の `[音階モード画面]` のステータスを「スタブ実装のみ」→「実装済み（TASK-025: フリープレイモード）」に変更
- 遷移パターンセクションの音階モード画面ステータスも同様に更新
- MusicModeView のスタブ実装セクションを実装済みセクションに全面書き直し
- フリープレイモードの UI 構成（ヘッダー・7音階バブルエリア・戻るボタン）を追記
- headerView と バブルゲームエリアの実装詳細テーブルを追記

**`docs/designs/07_effect_spec.md`**
- 「フリープレイモードのバブル復活アニメーション（実装済み・TASK-025）」セクションを新規追加
- ステート遷移フロー（`.visible` → `.popping` → `.hidden` → `.visible`）を記載
- `.id("\(bubble.id)-\(bubble.state)")` による View 再生成の仕組みと SwiftUI のアニメーション発火ロジックを説明
- アニメーションパラメータまとめテーブル（フェーズ・イージング・時間）を追記

---

## 更新履歴

| 日付 | 内容 |
|------|------|
| 2026-03-06 | タスク作成 |
| 2026-03-06 | MusicFreePlayViewModel.swift を新規作成 |
| 2026-03-06 | MusicModeView.swift を全面実装 |
| 2026-03-06 | 設計ドキュメント3件（05_game_design.md / 03_screen_design.md / 07_effect_spec.md）を更新 |
