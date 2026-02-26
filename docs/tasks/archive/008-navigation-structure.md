## TASK-008: 基本的なナビゲーション構造の実装
- **完了日**: 2026-02-28
- **作業時間**: 約1時間
- **優先度**: P0

### タスク概要
SwiftUIのNavigationStackを使った画面遷移の基盤を実装する。
NavigationStack（iOS 16+）を使い、型安全なルーティングで全画面間の遷移を実現する。

### 調査・設計結果

**NavigationStack の配置**: `PoppingShowerApp.swift`（App最上位）
- SwiftUIのベストプラクティスに従い、ナビゲーションの「コンテナ」と「コンテンツ」を分離
- 将来のスプラッシュ画面追加にも対応しやすい

**ルーティング設計**: `AppRoute` enum を新規作成し、`navigationDestination(for:)` で型安全ルーティングを実現

**遷移パターン**:
1. Push遷移（NavigationStack正規ルート）: モード選択 → ゲーム画面 → 結果画面
2. Sheet/モーダル遷移: モード選択 → 設定画面

### 実施内容

- AppRoute.swift 新規作成（App/ ディレクトリ）: AppRoute enum（Hashable準拠）を定義
- PoppingShowerApp.swift に NavigationStack + NavigationPath を追加
- ModeSelectView.swift に NavigationLink（3モード）+ 設定Sheet を追加
- ColorNumberModeView / PatternModeView / MusicModeView に navigationTitle 追加（最小実装）
- SettingsView.swift に Sheet用 NavigationStack + 「完了」dismiss ボタンを追加
- ビルド確認: ** BUILD SUCCEEDED **（iPhone 16e シミュレーター）
- docs/designs/01_technical_design.md: ナビゲーション設計セクション追加
- docs/designs/03_screen_design.md: 画面遷移設計セクション追加

### ゴール条件（達成済み）
- [x] NavigationStackの実装
- [x] 画面遷移ロジックの作成
- [x] 戻るボタンの動作確認

### 作成・更新ファイル
- 新規: PoppingShower/PoppingShower/App/AppRoute.swift
- 更新: PoppingShower/PoppingShower/App/PoppingShowerApp.swift
- 更新: PoppingShower/PoppingShower/Views/ModeSelectView.swift
- 更新: PoppingShower/PoppingShower/Views/ColorNumberModeView.swift
- 更新: PoppingShower/PoppingShower/Views/PatternModeView.swift
- 更新: PoppingShower/PoppingShower/Views/MusicModeView.swift
- 更新: PoppingShower/PoppingShower/Views/SettingsView.swift
- 更新: docs/designs/01_technical_design.md
- 更新: docs/designs/03_screen_design.md

### 学びと改善点
- NavigationStack は App最上位に配置するのがSwiftUIのベストプラクティス
- AppRoute enum で型安全ルーティングを実現することでコンパイル時エラー検知が可能
- Sheet内は独立した NavigationStack を持つのがiOS標準パターン
- 利用可能なシミュレーターは iPhone 16e（`xcrun simctl list devices available` で確認）
