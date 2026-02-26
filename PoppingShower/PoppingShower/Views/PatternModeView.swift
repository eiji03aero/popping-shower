import SwiftUI

/// パターン認識モード画面
struct PatternModeView: View {
    var body: some View {
        Text("Pattern Mode View")
            .navigationTitle("パターンモード")
            .navigationBarTitleDisplayMode(.inline)
        // TODO: ゲームUIを実装
    }
}

#Preview {
    NavigationStack {
        PatternModeView()
    }
}
