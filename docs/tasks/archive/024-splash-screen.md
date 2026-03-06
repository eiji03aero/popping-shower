# TASK-024: スプラッシュ画面の実装

## 基本情報

| 項目 | 内容 |
|------|------|
| Task ID | TASK-024 |
| タスク名 | スプラッシュ画面の実装 |
| フェーズ | フェーズ1: MVP開発 |
| 優先度 | P1 |
| 担当者 | Claude |
| 着手日 | 2026-03-04 |

## 目的

アプリ起動時に表示されるスプラッシュ画面を実装する。ロゴと名前を表示してからモード選択画面へ自動遷移させることで、アプリ体験の入口を整える。

## 関連バックログタスク

- スプラッシュ画面の実装（バックログより）

## 関連ドキュメント

- `docs/designs/03_screen_design.md`
- `docs/designs/04_ui_ux_guideline.md`

## 実装アプローチ

ZStack overlay方式を採用するのだ：

- `PoppingShowerApp.swift` 内で ZStack を使い、ModeSelectView の上に SplashView を重ねる
- SplashView は opacity 制御でフェードイン・アウト
- NavigationStack の構造を変えず、ModeSelectView は裏で事前初期化されるため遷移が速い

### アニメーションシーケンス

```
0ms:    SplashView 表示（opacity=0）
0ms:    フェードイン開始（.easeIn, 0.4秒）→ opacity=1
1800ms: フェードアウト開始（.easeOut, 0.4秒）→ opacity=0
2200ms: showSplash = false（NavigationStack のみ表示）
```

### デザイン

- 背景色: AppColors.backgroundBase (#F5F8FA)
- 中央に LogoPoppingShower ロゴ（幅280pt）
- ProgressView（accentPrimary 色）
- SafeArea: ignoresSafeArea()

## 作業項目

- [x] `PoppingShower/PoppingShower/Views/SplashView.swift` を新規作成（ロゴ・ProgressView 中央配置、AppColors/AppFonts 使用）
- [x] `PoppingShower/PoppingShower/App/PoppingShowerApp.swift` を修正（ZStack で SplashView を overlay、フェードイン・アウト・自動遷移ロジックを追加）
- [x] `docs/designs/03_screen_design.md` を更新（スプラッシュ画面セクションを実装済みに変更）

## 実施内容

### 2026-03-06 - SplashView.swift の新規作成

- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/Views/SplashView.swift` を新規作成
- 構成:
  - `ZStack` を使い `AppColors.backgroundBase` で全画面塗りつぶし（`.ignoresSafeArea()` 適用）
  - `VStack(spacing: 24)` で `Image("LogoPoppingShower")` と `ProgressView` を縦並び配置
  - ロゴは `resizable().scaledToFit().frame(width: 280)` で幅280pt に固定
  - `ProgressView` の tint は `AppColors.accentPrimary`（#6BCDFF）を使用
- アニメーション state は一切持たず、opacity 制御は `PoppingShowerApp.swift` 側に委譲するシンプルな構造を維持
- `#Preview` を追加し Xcode Preview で確認可能な状態

### 2026-03-06 - docs/designs/03_screen_design.md の更新

- スプラッシュ画面セクション（## 1. スプラッシュ画面）を「未実装」→「実装済み（TASK-024）」に変更
- 画面遷移図の注記を「スプラッシュ未実装」→「実装済み、2.2秒後に自動遷移」に更新
- 以下の実装仕様を記載:
  - 実装方式: ZStack overlay 方式（`PoppingShowerApp.swift` 内で制御）
  - ファイル: `Views/SplashView.swift`
  - ロゴ: `Image("LogoPoppingShower")`、幅 280pt
  - 背景: `AppColors.backgroundBase`（#F5F8FA）
  - ProgressView: tint = `AppColors.accentPrimary`（#6BCDFF）
  - アニメーション: フェードイン 0.4秒 → 1.4秒表示 → フェードアウト 0.4秒 → 合計 2.2秒
- 更新履歴テーブルに 2026-03-06 の行を追記

### 2026-03-06 - PoppingShowerApp.swift の修正

- `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/PoppingShower/App/PoppingShowerApp.swift` を修正
- 追加した state:
  - `@State private var showSplash = true` — SplashView をビュー階層に含めるかどうかのフラグ
  - `@State private var splashOpacity: Double = 0` — フェードイン・アウト用の opacity 値
- `WindowGroup` の直下に `ZStack` を追加し、既存の `NavigationStack` はそのまま維持
- `ZStack` 内に `if showSplash { SplashView().opacity(splashOpacity).ignoresSafeArea().zIndex(1) }` を追加
- `.onAppear` でアニメーションタイマーを起動:
  - 0ms: `withAnimation(.easeIn(duration: 0.4))` で `splashOpacity = 1`（フェードイン）
  - 1800ms: `DispatchQueue.main.asyncAfter` + `withAnimation(.easeOut(duration: 0.4))` で `splashOpacity = 0`（フェードアウト開始）
  - 2200ms: `DispatchQueue.main.asyncAfter` で `showSplash = false`（ビュー階層から除去）

## 更新履歴

| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-03-06 | PoppingShowerApp.swift を修正（ZStack overlay + スプラッシュアニメーション実装） | Claude |
| 2026-03-04 | タスク作成 | Claude |
