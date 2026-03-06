import SwiftUI

/// パターン認識モード画面
struct PatternModeView: View {
    @StateObject private var viewModel: PatternGameViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResult = false

    /// 全レベルを連結したステージ一覧（level1 → level2 → level3 の順に自動進行）
    private static let allStages: [Stage] =
        Stage.patternLevel1Stages + Stage.patternLevel2Stages + Stage.patternLevel3Stages

    init(stage: Stage = PatternModeView.allStages[0]) {
        _viewModel = StateObject(wrappedValue: PatternGameViewModel(stage: stage))
    }

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView

            // お題エリア（パターン表示）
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
        .navigationTitle("パターンモード")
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
                    showResult = false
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
                .font(.title2).bold()

            // パターンシーケンス: カラーサークル + 矢印
            HStack(spacing: 8) {
                ForEach(Array(viewModel.patternSequence.enumerated()), id: \.offset) { index, color in
                    let isCurrent = index == viewModel.currentStepIndex
                    let isDone = index < viewModel.currentStepIndex

                    ZStack {
                        Circle()
                            .fill(color.color)
                            .frame(width: isCurrent ? 52 : 40, height: isCurrent ? 52 : 40)
                            .opacity(isDone ? 0.4 : 1.0)
                            .overlay(
                                isDone ?
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.white)
                                    .font(.system(size: 16, weight: .bold))
                                : nil
                            )
                            .scaleEffect(isCurrent ? 1.1 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: viewModel.currentStepIndex)
                    }

                    if index < viewModel.patternSequence.count - 1 {
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                            .font(.system(size: 14))
                    }
                }
            }

            // 進捗: 「2 / 3」
            Text("\(viewModel.currentStepIndex) / \(viewModel.totalSteps)")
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
        PatternModeView()
    }
}
