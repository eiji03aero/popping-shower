import SwiftUI
import PhotosUI
import UIKit

/// 設定画面
/// Sheet（モーダル）として表示される
/// 設計: docs/designs/03_screen_design.md 準拠
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SettingsViewModel()

    // PhotosPicker 用（選択後に nil にリセットして同一写真の再選択を可能にする）
    @State private var fatherPickerItem: PhotosPickerItem?
    @State private var motherPickerItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                // MARK: - 両親の写真
                Section {
                    HStack(spacing: 24) {
                        parentPhotoFrame(
                            title: "パパ",
                            image: viewModel.fatherPhoto,
                            pickerItem: $fatherPickerItem,
                            parentType: .father
                        )
                        parentPhotoFrame(
                            title: "ママ",
                            image: viewModel.motherPhoto,
                            pickerItem: $motherPickerItem,
                            parentType: .mother
                        )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                } header: {
                    Text("両親の写真")
                }

                // MARK: - 音量
                Section {
                    Slider(value: Binding(
                        get: { viewModel.soundVolume },
                        set: { viewModel.updateVolume($0) }
                    ), in: 0.0...1.0) { editing in
                        if !editing {
                            // スライダーを離した時にプレビュー再生
                            AudioService.shared.playSound(named: SoundFiles.bubblePopCorrect)
                        }
                    }
                } header: {
                    Text("音量")
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
            .onChange(of: fatherPickerItem) { _, newItem in
                loadAndSavePhoto(from: newItem, parentType: .father)
            }
            .onChange(of: motherPickerItem) { _, newItem in
                loadAndSavePhoto(from: newItem, parentType: .mother)
            }
        }
    }

    // MARK: - 親の写真枠

    @ViewBuilder
    private func parentPhotoFrame(
        title: String,
        image: UIImage?,
        pickerItem: Binding<PhotosPickerItem?>,
        parentType: ParentType
    ) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 80, height: 80)

            PhotosPicker(
                selection: pickerItem,
                matching: .images
            ) {
                Text("変更")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 写真読み込み・保存

    private func loadAndSavePhoto(from item: PhotosPickerItem?, parentType: ParentType) {
        guard let item else { return }

        Task {
            do {
                if let data = try await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        viewModel.updatePhoto(parentType: parentType, image: uiImage)
                        // 同一写真の再選択を可能にするためリセット
                        switch parentType {
                        case .father:
                            fatherPickerItem = nil
                        case .mother:
                            motherPickerItem = nil
                        }
                    }
                }
            } catch {
                #if DEBUG
                print("[SettingsView] 写真読み込み失敗 (\(parentType.rawValue)): \(error)")
                #endif
            }
        }
    }
}

#Preview {
    SettingsView()
}
