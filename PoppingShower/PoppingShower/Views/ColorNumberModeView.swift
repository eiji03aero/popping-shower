import SwiftUI

/// 色と数モード画面
struct ColorNumberModeView: View {
    @StateObject private var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    init(stage: Stage = Stage.colorNumberLevel1Stages[0]) {
        _viewModel = StateObject(wrappedValue: GameViewModel(stage: stage))
    }

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView

            // お題エリア
            themeView

            // フィードバック
            if let message = viewModel.feedbackMessage {
                Text(message)
                    .font(.title2)
                    .foregroundStyle(AppColors.accentSuccess)
                    .padding(.vertical, 8)
                    .transition(.opacity)
            }

            // バブルゲームエリア
            GeometryReader { geo in
                ZStack {
                    ForEach(viewModel.bubbles) { bubble in
                        if bubble.state != .hidden {
                            BubbleView(bubble: bubble) {
                                viewModel.handleTap(bubble: bubble)
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .onAppear {
                    if viewModel.bubbles.isEmpty {
                        viewModel.startGame(bounds: CGRect(origin: .zero, size: geo.size))
                    }
                }
            }
            .background(AppColors.backgroundSub)

            Spacer(minLength: 0)
        }
        .background(AppColors.backgroundBase)
        .navigationTitle("色と数モード")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if viewModel.gameState == .completed {
                clearOverlay
            }
        }
    }

    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
            }
            Spacer()
            Text("スコア: \(viewModel.score)")
                .font(.headline)
        }
        .padding()
        .background(AppColors.backgroundBase)
    }

    private var themeView: some View {
        VStack(spacing: 12) {
            Text(viewModel.stageTitle)
                .font(.title2)
                .bold()
            HStack(spacing: 16) {
                Circle()
                    .fill(viewModel.targetColor.color)
                    .frame(width: 40, height: 40)
                Text("\(viewModel.targetColor.displayName)を\(viewModel.targetCount)こ")
                    .font(.title3)
            }
            Text("\(viewModel.correctCount) / \(viewModel.targetCount)")
                .font(.headline)
                .foregroundStyle(AppColors.accentPrimary)
        }
        .padding()
    }

    private var clearOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Text("クリア！")
                    .font(.largeTitle)
                    .bold()
                Text(String(repeating: "★", count: viewModel.finalStars) + String(repeating: "☆", count: 3 - viewModel.finalStars))
                    .font(.title)
                Text("スコア: \(viewModel.score)")
                    .font(.title2)
                Button("もどる") {
                    dismiss()
                }
                .padding()
                .background(AppColors.accentPrimary)
                .foregroundStyle(.white)
                .cornerRadius(12)
            }
            .padding(40)
            .background(AppColors.backgroundBase)
            .cornerRadius(20)
        }
    }
}

#Preview {
    NavigationStack {
        ColorNumberModeView()
    }
}
