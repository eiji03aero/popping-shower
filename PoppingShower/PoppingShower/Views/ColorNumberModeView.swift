import SwiftUI

/// 色と数モード画面
struct ColorNumberModeView: View {
    @StateObject private var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResult = false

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
        .navigationDestination(isPresented: $showResult) {
            ResultView(
                stage: viewModel.currentStage,
                score: viewModel.score,
                stars: viewModel.finalStars,
                onPlayAgain: {
                    viewModel.resetGame()
                },
                onNextStage: { nextStage in
                    viewModel.loadStage(nextStage)
                }
            )
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .completed {
                // SparkleEffect を少し見せてから ResultView に遷移
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showResult = true
                }
            }
        }
        .overlay {
            if viewModel.gameState == .completed && !showResult {
                sparkleOnlyOverlay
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

    /// クリア直後に1秒間だけ表示するSparkleエフェクト
    private var sparkleOnlyOverlay: some View {
        SparkleEffectView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .onAppear {
                Task {
                    try? await Task.sleep(for: .milliseconds(150))
                    AudioService.shared.playSound(named: SoundFiles.sparkle)
                }
            }
    }
}

#Preview {
    NavigationStack {
        ColorNumberModeView()
    }
}
