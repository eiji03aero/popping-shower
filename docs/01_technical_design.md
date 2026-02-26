# 技術設計書（Technical Design Document）

## 概要
Popping Showerの技術的な設計方針と実装詳細をまとめたドキュメント

---

## 技術スタック

### プラットフォーム
- **ターゲット**: iOS (iPhone)
- **最低サポートバージョン**: iOS 16.0以上
- **開発言語**: Swift

### フレームワーク選定
#### オプション1: ネイティブ開発
- **言語**: Swift
- **UIフレームワーク**: SwiftUI
- **メリット**:
  - パフォーマンスが高い
  - ネイティブアニメーションが滑らか
  - Apple公式のサポート
- **デメリット**:
  - iOS専用（将来Android展開が難しい）
  - 学習コスト

#### オプション2: クロスプラットフォーム
- **フレームワーク**: React Native
- **言語**: TypeScript
- **メリット**:
  - Web技術で開発可能
  - 将来のAndroid展開が容易
  - 開発スピードが速い
- **デメリット**:
  - パフォーマンスがネイティブより劣る可能性
  - ネイティブモジュールが必要な場合あり

#### 決定事項
- [x] **選定結果**: Swift/SwiftUI (ネイティブ開発)
- [x] **選定理由**:
  1. **ゲーム開発に最適**: SpriteKitを使ってバブルゲームが作りやすい
  2. **iPhone専用ならベスト**: クロスプラットフォーム不要なので、ネイティブの強みを100%活かせる
  3. **パフォーマンス重視**: 60fps維持が容易で、タップの即応性・音声の低遅延が実現できる
  4. **幼児向けに最適**: スムーズなアニメーションと快適なUXを提供できる
  5. **開発環境**: Mac（Xcode）が使えるので問題なし

#### 比較結果サマリー
| 項目 | Swift/SwiftUI | React Native |
|------|---------------|--------------|
| パフォーマンス | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| ゲーム開発適性 | ⭐⭐⭐⭐ | ⭐⭐ |
| 音声再生 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| iPhone専用適性 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| 開発スピード | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

---

## アーキテクチャ設計

### 設計パターン
- **採用パターン**: MVVM (Model-View-ViewModel)
- **理由**: SwiftUIと相性が良く、状態管理がしやすい。テストも書きやすい。

### ディレクトリ構成（Swift/SwiftUI）

#### 実装状況
- [x] ディレクトリ構成作成完了（2026-02-26）
- [x] プレースホルダーファイル作成完了（全22ファイル）
- [x] ビルド確認完了

#### 実装済みディレクトリ構造
```
PoppingShower/
├── PoppingShower/           # メインプロジェクト
│   ├── App/                 # [✅] アプリエントリーポイント
│   │   └── PoppingShowerApp.swift       # [✅] 実装済み（ModeSelectViewを表示）
│   ├── Views/               # [✅] ビュー（画面）
│   │   ├── ModeSelectView.swift         # [✅] プレースホルダー作成済み
│   │   ├── ColorNumberModeView.swift    # [✅] プレースホルダー作成済み
│   │   ├── PatternModeView.swift        # [✅] プレースホルダー作成済み
│   │   ├── MusicModeView.swift          # [✅] プレースホルダー作成済み
│   │   ├── SettingsView.swift           # [✅] プレースホルダー作成済み
│   │   └── ResultView.swift             # [✅] プレースホルダー作成済み
│   ├── Components/          # [✅] 再利用可能なコンポーネント
│   │   ├── BubbleView.swift             # [✅] プレースホルダー作成済み
│   │   ├── StarRatingView.swift         # [✅] プレースホルダー作成済み
│   │   └── EffectsView.swift            # [✅] プレースホルダー作成済み
│   ├── ViewModels/          # [✅] ビューモデル（MVVM）
│   │   ├── GameViewModel.swift          # [✅] プレースホルダー作成済み
│   │   ├── SettingsViewModel.swift      # [✅] プレースホルダー作成済み
│   │   └── ResultViewModel.swift        # [✅] プレースホルダー作成済み
│   ├── Models/              # [✅] データモデル
│   │   ├── Bubble.swift                 # [✅] プレースホルダー作成済み
│   │   ├── Stage.swift                  # [✅] プレースホルダー作成済み
│   │   ├── GameMode.swift               # [✅] プレースホルダー作成済み
│   │   └── UserData.swift               # [✅] プレースホルダー作成済み
│   ├── Services/            # [✅] ビジネスロジック・サービス
│   │   ├── GameEngine/                  # [✅] ゲームエンジン
│   │   │   ├── BubbleGenerator.swift   # [✅] プレースホルダー作成済み
│   │   │   ├── ScoreCalculator.swift   # [✅] プレースホルダー作成済み
│   │   │   └── CollisionDetector.swift # [✅] プレースホルダー作成済み
│   │   ├── AudioService.swift           # [✅] プレースホルダー作成済み
│   │   ├── StorageService.swift         # [✅] プレースホルダー作成済み
│   │   └── PhotoService.swift           # [✅] プレースホルダー作成済み
│   ├── Utils/               # [✅] ユーティリティ
│   │   ├── Extensions/
│   │   │   └── View+Extensions.swift   # [✅] プレースホルダー作成済み
│   │   └── Helpers/
│   │       └── Logger.swift             # [✅] プレースホルダー作成済み
│   ├── Constants/           # [✅] 定数
│   │   ├── Colors.swift                 # [✅] プレースホルダー作成済み
│   │   ├── Sounds.swift                 # [✅] プレースホルダー作成済み
│   │   └── GameConstants.swift          # [✅] プレースホルダー作成済み
│   └── Resources/           # [✅] アセット
│       ├── Assets.xcassets              # [✅] 移動済み
│       ├── Sounds/                      # [✅] ディレクトリ作成済み
│       └── Fonts/                       # [✅] ディレクトリ作成済み
├── PoppingShowerTests/      # ユニットテスト
├── PoppingShowerUITests/    # UIテスト
└── docs/                    # ドキュメント
```

#### 実装時の決定事項（2026-02-26）
- テンプレートファイル（`Item.swift`、`ContentView.swift`）を削除
- `PoppingShowerApp.swift`を`App/`ディレクトリに移動
- `Assets.xcassets`を`Resources/`ディレクトリに移動
- SwiftDataの設定を削除し、シンプルなエントリーポイントに変更
- 全プレースホルダーファイルに`import文 + クラス/構造体定義 + TODOコメント`を記載

---

## 使用ライブラリ・依存関係

### 必須ライブラリ・フレームワーク
- [x] **UIフレームワーク**: SwiftUI（標準）
- [x] **ゲームエンジン**: SpriteKit（標準） - バブルのアニメーション・当たり判定
- [x] **音声再生**: AVFoundation（標準） - AVAudioPlayerで低遅延再生
- [x] **ローカルストレージ**: UserDefaults + FileManager（標準） - 設定・写真データの保存
- [x] **画像処理**: PhotosKit（標準） - カメラロール連携
- [x] **アニメーション**: SwiftUI Animation + CoreAnimation（標準）

### オプショナルライブラリ
- [ ] **パーティクルエフェクト**: SpriteKitのSKEmitterNode（標準） - キラキラエフェクト
- [x] **テストフレームワーク**: XCTest（標準）

### 依存関係管理
- **パッケージマネージャー**: Swift Package Manager（標準）
- **外部依存**: 最小限（ほぼ標準ライブラリのみ）

---

## データフロー

### 状態管理
- **方式**: SwiftUIの@State、@StateObject、@ObservableObject
- **管理する状態**:
  - ゲーム状態（プレイ中、一時停止、結果表示）
  - 現在のモード
  - スコア・進捗
  - ユーザー設定
  - 写真データ
- **実装方針**: ViewModelにObservableObjectを採用し、MVVMパターンで状態を一元管理

### データフロー図
```
[TODO: データフロー図を追加]
```

---

## パフォーマンス要件

### 目標値
- **起動時間**: 2秒以内
- **FPS**: 60fps維持
- **メモリ使用量**: TBD
- **バッテリー消費**: 標準的なゲームレベル

### 最適化方針
- [ ] 画像の最適化（サイズ、フォーマット）
- [ ] 音声ファイルの最適化
- [ ] アニメーションの最適化
- [ ] 不要な再レンダリングの削減

---

## セキュリティ・プライバシー

### 写真データの扱い
- **保存場所**: ローカルストレージのみ
- **暗号化**: TBD
- **アクセス権限**: カメラロールへのアクセス許可が必要
- **外部送信**: 一切なし

### データ保護方針
- ユーザーデータは端末内のみに保存
- 外部サーバーとの通信なし
- 分析ツールも使用しない（幼児向けのため）

---

## 開発環境

### 実際の開発環境（確定版）
- [x] **IDE**: Xcode 15.4
- [x] **Swift**: 5.10
- [x] **macOS**: 15.1.1 (Sequoia)
- [x] **Git**: 2.52.0
- [x] **Command Line Tools**: インストール済み
- [x] **CocoaPods**: 1.16.2（今回は使用しない）
- [x] **ビルドツール**: Xcode Build System（標準）
- [x] **デバッグツール**: Xcode Debugger、Instruments（標準）
- [x] **プレビュー**: Xcode Previews（リアルタイムプレビュー）

### プロジェクト構成
- **プロジェクト名**: PoppingShower
- **Bundle Identifier**: com.eiji03aero.poppingshower
- **配置場所**: `/Users/eijiosakabe/Projects/popping-shower/PoppingShower/`
- **Deployment Target**: iOS 16.0
- **Interface**: SwiftUI
- **Language**: Swift
- **Testing**: Swift Testing with XCTest UI Tests
- **Storage**: SwiftData（初期設定、後で変更可能）

### セットアップ完了情報
- **セットアップ日**: 2026-02-26
- **初回ビルド**: 成功 ✅
- **動作確認**: iPhone Simulator で正常動作確認済み

### CI/CD
- [ ] **自動ビルド**: Xcode Cloud または GitHub Actions（フェーズ4で検討）
- [ ] **自動テスト**: XCTest + GitHub Actions（フェーズ4で検討）
- [ ] **デプロイ自動化**: Fastlane（フェーズ4で検討）

---

## 更新履歴
| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-02-24 | 初版作成 | ずんだもん |
| 2026-02-24 | 技術スタック決定（Swift/SwiftUI選定）、ライブラリ・開発環境の確定 | ずんだもん |
| 2026-02-26 | 開発環境セットアップ完了、実際の環境情報を記録、Xcodeプロジェクト作成完了 | ずんだもん |
| 2026-02-26 | MVVMディレクトリ構成の実装完了、プレースホルダーファイル22個作成、ビルド確認完了 | ずんだもん |
