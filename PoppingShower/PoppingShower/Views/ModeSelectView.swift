import SwiftUI

/// モード選択画面
/// 3つのゲームモード（色と数、パターン認識、音階バブル）を選択するビュー
struct ModeSelectView: View {
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 24) {
            Text("Popping Shower")
                .font(.largeTitle)
                .bold()

            NavigationLink(value: AppRoute.colorNumberMode) {
                Text("🎨 色と数モード")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(12)
            }

            NavigationLink(value: AppRoute.patternMode) {
                Text("🔷 パターンモード")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.2))
                    .cornerRadius(12)
            }

            NavigationLink(value: AppRoute.musicMode) {
                Text("🎵 音階モード")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple.opacity(0.2))
                    .cornerRadius(12)
            }

            Button("⚙️ 設定") {
                showSettings = true
            }
            .padding()
        }
        .padding()
        .navigationTitle("")
        .navigationBarHidden(true)
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
}

#Preview {
    NavigationStack {
        ModeSelectView()
    }
}
