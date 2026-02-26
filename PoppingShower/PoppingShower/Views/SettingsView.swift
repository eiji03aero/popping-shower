import SwiftUI

/// 設定画面
/// Sheet（モーダル）として表示される
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Text("Settings View")
                .navigationTitle("設定")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("完了") {
                            dismiss()
                        }
                    }
                }
            // TODO: 写真登録UIを実装
            // TODO: 音量調整スライダーを実装
        }
    }
}

#Preview {
    SettingsView()
}
