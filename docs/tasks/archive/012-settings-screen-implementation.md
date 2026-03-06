# TASK-012: 設定画面の実装

## 基本情報

| 項目 | 内容 |
|------|------|
| Task ID | TASK-012 |
| タスク名 | 設定画面の実装 |
| 完了日 | 2026-02-28 |
| フェーズ | フェーズ1: MVP開発 |
| 優先度 | P1 |
| 担当者 | Claude |
| 着手日 | 2026-02-28 |

## 目的

写真登録UI、音量調整スライダー、設定内容の保存を実装し、設定画面を完成させる。

## 関連バックログタスク

- 設定画面の実装

## 関連ドキュメント

- `docs/designs/02_data_design.md`
- `docs/designs/03_screen_design.md`
- `docs/designs/04_ui_ux_guideline.md`
- `docs/designs/06_sound_spec.md`

## 調査結果

### 現状

- **SettingsView**: 「Settings View」テキストと「完了」ボタンのみ（プレースホルダー）
- **SettingsViewModel**: 空（TODOのみ）
- **StorageService**: saveUserData/loadUserData/resetAllData が未実装
- **UserData**: 空のモデル（TODOのみ）
- **AudioService**: soundEffectVolume フックあり（1.0固定、UserDefaults連携は未実装）

### Plan agent による作業計画

MVP範囲: 写真登録UI、音量調整スライダー、設定内容の保存。難易度選択とデータリセットは後続タスクに委譲。

## 作業項目

- [x] UserData モデルの拡張（Models/UserData.swift）: ParentPhoto 構造体、UserSettings 相当のプロパティ、Codable 対応
- [x] StorageService の永続化実装（Services/StorageService.swift）: UserDefaults キー定義、saveUserData/loadUserData、resetAllData は MVP で空実装
- [x] PhotoService の新規作成（Services/PhotoService.swift）: ドキュメントディレクトリへの保存・読み込み、リサイズ 1024x1024、JPEG 80%、Info.plist に NSPhotoLibraryUsageDescription 追加
- [x] 写真選択 UI の実装（Views/SettingsView.swift）: PhotosPicker、パパ・ママの写真枠、プレースホルダー
- [x] SettingsViewModel の実装（ViewModels/SettingsViewModel.swift）: soundVolume、fatherPhoto、motherPhoto、updateVolume、updatePhoto、StorageService/PhotoService 注入
- [x] 音量スライダーの実装（Views/SettingsView.swift）: Slider 0.0〜1.0、プレビュー再生
- [x] AudioService と UserDefaults の連携（Services/AudioService.swift）: 起動時に soundVolume を読み込み
- [x] SettingsView のレイアウト統合（Views/SettingsView.swift）: Form/List、両親の写真・音量セクション
- [x] 設計ドキュメントの更新（02_data_design.md, 03_screen_design.md, 06_sound_spec.md）

## 実施内容

### 2026-02-28 - PhotoService の新規作成
- **savePhoto(_:id:)**: UIImage を UIGraphicsImageRenderer で最大 1024x1024 にリサイズ（アスペクト比維持）、jpegData(compressionQuality: 0.8) で圧縮し、FileManager のドキュメントディレクトリに parent_photo_{id}.jpg 形式で保存
- **loadPhoto(id:)**: ドキュメントディレクトリから parent_photo_{id}.jpg を読み込み UIImage を返す。ファイル不存在・読み込み失敗時は nil
- **補助メソッド**: photoExists(id:)、deletePhoto(id:) を追加（将来の写真削除・存在確認用）
- **NSPhotoLibraryUsageDescription**: project.pbxproj の PoppingShower ターゲットに INFOPLIST_KEY_NSPhotoLibraryUsageDescription を追加（「パパ・ママの写真を設定するためにフォトライブラリへのアクセスが必要です。」）
- **作成・更新したファイル**: PoppingShower/PoppingShower/Services/PhotoService.swift、PoppingShower/PoppingShower.xcodeproj/project.pbxproj

### 2026-02-28 - StorageService の永続化実装
- **UserDefaults キー定義**: Keys.userSettings = "user_settings" を private enum Keys で定義
- **saveUserData(_:)**: JSONEncoder で UserData をエンコードし UserDefaults に保存。エンコード失敗時は assertionFailure のみ（既存データを保持）
- **loadUserData()**: UserDefaults から data を取得し JSONDecoder でデコード。データなし・デコード失敗時は UserData.default を返す
- **resetAllData()**: MVP では空実装（TODO コメントのみ、後続タスクで実装）
- **作成・更新したファイル**: PoppingShower/PoppingShower/Services/StorageService.swift

### 2026-02-28 - UserData モデルの拡張
- **ParentPhoto 構造体**: id, imageFileName, parentType (ParentType enum: father/mother), createdAt を追加。Codable 対応、decodeIfPresent で createdAt の後方互換を確保
- **ParentType 列挙型**: father / mother を定義（RawRepresentable: String, Codable）
- **UserData プロパティ**: parentPhotos: [ParentPhoto], soundVolume: Double を追加（設計 02_data_design.md の UserSettings に準拠）
- **Codable 対応**: カスタム init(from decoder:) でキー欠損時にデフォルト値（parentPhotos: [], soundVolume: 1.0）を適用
- **default 定義**: UserData.default = UserData(parentPhotos: [], soundVolume: 1.0)
- **作成・更新したファイル**: PoppingShower/PoppingShower/Models/UserData.swift

### 2026-02-28 - SettingsViewModel の実装
- **@Published**: soundVolume (0.0〜1.0)、fatherPhoto、motherPhoto (UIImage?)
- **初期化**: StorageService.loadUserData() で UserData を読み込み、PhotoService.loadPhoto(id:) で各親の写真を読み込み
- **updateVolume(_:)**: 値を 0〜1 にクランプ → soundVolume 更新 → AudioService.shared.soundEffectVolume に反映 → UserData 更新 → StorageService.saveUserData()
- **updatePhoto(parentType:image:)**: PhotoService.savePhoto(image, id: parentType.rawValue) で保存 → ParentPhoto を UserData.parentPhotos に追加/置換 → StorageService.saveUserData() → fatherPhoto/motherPhoto を更新（nil の場合は削除未対応、後続タスク）
- **依存性注入**: init(storageService:photoService:) で StorageService / PhotoService を注入可能（デフォルトは実装クラス、テスト時はモックを渡せる）
- **作成・更新したファイル**: PoppingShower/PoppingShower/ViewModels/SettingsViewModel.swift

### 2026-02-28 - AudioService と UserDefaults の連携
- **init()**: StorageService() をインスタンス化し loadUserData() で UserData を取得。userData.soundVolume (Double 0.0〜1.0) を Float に変換して soundEffectVolume に設定
- **キー統一**: StorageService の user_settings 内の UserData.soundVolume を使用（SettingsViewModel の updateVolume で保存される値と同一）
- **作成・更新したファイル**: PoppingShower/PoppingShower/Services/AudioService.swift

### 2026-02-28 - 設計ドキュメントの更新
- **02_data_design.md**: StorageService の user_settings 保存・読み込み実装参照を追記（saveUserData/loadUserData、Keys.userSettings）
- **03_screen_design.md**: 設定画面の実装状況を追記。写真枠（パパ・ママ、PhotosPicker）、音量スライダー（0.0〜1.0、プレビュー再生）、Form レイアウトの実装内容をテーブルで記載
- **06_sound_spec.md**: 音量設定の保存・読み込み仕様を追記。UserData.soundVolume、StorageService、AudioService 起動時読み込み、SettingsViewModel の保存タイミング、プレビュー再生の流れを記載
- 各ドキュメントの更新履歴テーブルを更新

### 2026-02-28 - 写真選択 UI・音量スライダー・SettingsView レイアウト統合
- **写真選択 UI**: PhotosUI の PhotosPicker を利用（iOS 16+）。「両親の写真」セクションでパパ・ママの写真枠を HStack で横並び。各枠は円形 Image（未登録時は person.circle.fill プレースホルダー）、「変更」ボタンで PhotosPicker を表示。PhotosPickerItem から loadTransferable(type: Data.self) で Data を取得し UIImage に変換、PhotoService で保存し UserData.parentPhotos を更新
- **音量スライダー**: Slider(value:in:onEditingChanged:) で 0.0〜1.0 を viewModel.soundVolume にバインド。onEditingChanged(false) のタイミングで SoundFiles.bubblePopCorrect をプレビュー再生
- **レイアウト統合**: @StateObject で SettingsViewModel を保持。Form で「両親の写真」「音量」セクションを構成。navigationTitle("設定")、navigationBarTitleDisplayMode(.inline)、ツールバーに「完了」ボタン（既存の dismiss を維持）。docs/designs/03_screen_design.md のレイアウトに沿う
- **作成・更新したファイル**: PoppingShower/PoppingShower/Views/SettingsView.swift

## 更新履歴

| 日付 | 内容 | 担当 |
|------|------|------|
| 2026-02-28 | 設計ドキュメントの更新を完了（02/03/06）、実施内容を追記 | Claude |
| 2026-02-28 | AudioService と UserDefaults の連携を完了、実施内容を追記 | Claude |
| 2026-02-28 | PhotoService の新規作成を完了、実施内容を追記 | Claude |
| 2026-02-28 | StorageService の永続化実装を完了、実施内容を追記 | Claude |
| 2026-02-28 | UserData モデル拡張を完了、実施内容を追記 | Claude |
| 2026-02-28 | SettingsViewModel の実装を完了、実施内容を追記 | Claude |
| 2026-02-28 | タスク作成 | Claude |
| 2026-02-28 | 写真選択 UI・音量スライダー・SettingsView レイアウト統合を完了 | Claude |
