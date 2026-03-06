import SwiftUI

/// 音階バブルフリープレイモード画面
/// スコアなし・時間制限なし・お題なしの自由演奏モード
struct MusicModeView: View {
    @StateObject private var viewModel = MusicFreePlayViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView

            // バブルゲームエリア
            GeometryReader { geo in
                ZStack {
                    ForEach(viewModel.bubbles) { bubble in
                        if bubble.state != .hidden {
                            BubbleView(
                                bubble: bubble,
                                onTap: { viewModel.handleTap(bubble: bubble) },
                                label: viewModel.noteLabel(for: bubble)
                            )
                            .id("\(bubble.id)-\(bubble.state)")
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .onAppear {
                    viewModel.startGame(bounds: geo.frame(in: .local))
                }
            }
            .background(AppColors.backgroundSub)

            Spacer(minLength: 0)
        }
        .background(AppColors.backgroundBase)
        .navigationTitle("おとをたのしもう！")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundStyle(AppColors.accentPrimary)
            }
            Spacer()
            Text("おとをたのしもう！")
                .font(.title2)
                .bold()
                .foregroundStyle(AppColors.textPrimary)
            Spacer()
            // 右側はスペースを揃えるためのダミー
            Image(systemName: "chevron.left")
                .font(.title2)
                .opacity(0)
        }
        .padding()
        .background(AppColors.backgroundBase)
    }
}

#Preview {
    NavigationStack {
        MusicModeView()
    }
}
