import SwiftUI

/// 音階バブルモード画面
struct MusicModeView: View {
    var body: some View {
        Text("Music Mode View")
            .navigationTitle("音階モード")
            .navigationBarTitleDisplayMode(.inline)
        // TODO: ゲームUIを実装
    }
}

#Preview {
    NavigationStack {
        MusicModeView()
    }
}
