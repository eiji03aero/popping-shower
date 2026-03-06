import SwiftUI
import Combine

/// クリア画面のロジックを管理するViewModel
/// スター数アニメーション、写真表示、進捗保存を担当
@MainActor
final class ResultViewModel: ObservableObject {

    // MARK: - Published（アニメーション制御用）

    @Published private(set) var displayedStars: Int = 0
    @Published private(set) var showPhoto: Bool = false
    @Published private(set) var showMessage: Bool = false
    @Published private(set) var showButtons: Bool = false
    @Published private(set) var displayPhoto: UIImage? = nil

    // MARK: - 結果データ（読み取り専用）

    let finalStars: Int
    let score: Int
    let stage: Stage

    // MARK: - 次のステージ

    private(set) var nextStage: Stage?

    // MARK: - Dependencies

    private let storageService: StorageService
    private let photoService: PhotoService

    // MARK: - アニメーション管理

    private var animationTask: Task<Void, Never>?

    // MARK: - Init

    init(stage: Stage, score: Int, stars: Int,
         storageService: StorageService = StorageService(),
         photoService: PhotoService = PhotoService()) {
        self.stage = stage
        self.score = score
        self.finalStars = stars
        self.storageService = storageService
        self.photoService = photoService
        self.nextStage = Self.findNextStage(after: stage)
    }

    // MARK: - Public

    func onAppear() {
        saveProgress()
        loadRandomParentPhoto()
        startAnimationSequence()
    }

    func onDisappear() {
        animationTask?.cancel()
    }

    // MARK: - Private

    private func saveProgress() {
        let result = StageResult(
            stageId: stage.id,
            stars: finalStars,
            score: score,
            cleared: true,
            playCount: 1,
            lastPlayedAt: Date()
        )
        storageService.saveStageResult(result, for: stage.mode)
    }

    private func loadRandomParentPhoto() {
        let userData = storageService.loadUserData()
        let photos = userData.parentPhotos
        guard !photos.isEmpty,
              let randomPhoto = photos.randomElement() else { return }
        displayPhoto = photoService.loadPhoto(id: randomPhoto.id)
    }

    private func startAnimationSequence() {
        animationTask = Task {
            // スター1つ目: 400ms 後に表示
            try? await Task.sleep(nanoseconds: 400_000_000)
            guard !Task.isCancelled else { return }
            AudioService.shared.playSound(named: SoundFiles.correct)
            withAnimation(.interpolatingSpring(stiffness: 300, damping: 15)) {
                displayedStars = min(1, finalStars)
            }

            // スター2つ目: さらに 200ms 後
            if finalStars >= 2 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                guard !Task.isCancelled else { return }
                AudioService.shared.playSound(named: SoundFiles.correct)
                AudioService.shared.playVoice(named: SoundFiles.voiceGreat)
                withAnimation(.interpolatingSpring(stiffness: 300, damping: 15)) {
                    displayedStars = 2
                }
            }

            // スター3つ目: さらに 200ms 後
            if finalStars >= 3 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                guard !Task.isCancelled else { return }
                AudioService.shared.playSound(named: SoundFiles.correct)
                AudioService.shared.playVoice(named: SoundFiles.voiceWellDone)
                withAnimation(.interpolatingSpring(stiffness: 300, damping: 15)) {
                    displayedStars = 3
                }
            }

            // 写真フェードイン: さらに 200ms 後
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.5)) {
                showPhoto = true
            }

            // 褒めメッセージ: さらに 500ms 後
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            AudioService.shared.playVoice(named: SoundFiles.voiceYay)
            withAnimation(.easeIn(duration: 0.3)) {
                showMessage = true
            }

            // ボタン表示: さらに 500ms 後
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.3)) {
                showButtons = true
            }
        }
    }

    /// 指定ステージの次のステージを返す（同一モードのステージリストから検索）
    private static func findNextStage(after stage: Stage) -> Stage? {
        switch stage.mode {
        case .colorNumber:
            let stages = Stage.colorNumberLevel1Stages
            guard let currentIndex = stages.firstIndex(where: { $0.id == stage.id }) else {
                return nil
            }
            let nextIndex = currentIndex + 1
            guard nextIndex < stages.count else { return nil }
            return stages[nextIndex]
        case .pattern:
            let stages = Stage.patternLevel1Stages + Stage.patternLevel2Stages + Stage.patternLevel3Stages
            guard let currentIndex = stages.firstIndex(where: { $0.id == stage.id }) else {
                return nil
            }
            let nextIndex = currentIndex + 1
            guard nextIndex < stages.count else { return nil }
            return stages[nextIndex]
        case .music:
            let stages = Stage.musicLevel1Stages + Stage.musicLevel2Stages + Stage.musicLevel3Stages
            guard let currentIndex = stages.firstIndex(where: { $0.id == stage.id }) else {
                return nil
            }
            let nextIndex = currentIndex + 1
            guard nextIndex < stages.count else { return nil }
            return stages[nextIndex]
        }
    }
}
