import Foundation
import AVFoundation

/// 音声再生サービス
/// 効果音、ボイス、BGMの再生を管理
class AudioService {
    /// アプリ全体で共有するシングルトンインスタンス
    static let shared = AudioService()
    // MARK: - 音量調整フック（UserData.soundVolume と連携）
    /// 効果音の音量倍率（0.0〜1.0）。UserData.soundVolume から起動時に読み込み、設定画面で更新可能
    var soundEffectVolume: Float = 1.0

    /// オーディオセッションの初期化済みフラグ
    private var isSessionConfigured = false

    /// 再生中の効果音プレイヤーを保持（複数同時再生対応、再生完了後に解放）
    private var activePlayers: [AVAudioPlayer] = []

    init() {
        let userData = StorageService().loadUserData()
        soundEffectVolume = Float(userData.soundVolume)
        configureAudioSession()
    }

    // MARK: - オーディオセッション設定
    private func configureAudioSession() {
        guard !isSessionConfigured else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            isSessionConfigured = true
        } catch {
            #if DEBUG
            print("[AudioService] オーディオセッション設定エラー: \(error)")
            #endif
        }
    }

    // MARK: - 効果音再生
    /// 効果音を再生する
    /// - Parameter named: ファイル名（拡張子なし）。例: "bubble_pop_correct"
    /// - Note: Bundle.main から Resources/Sounds 内の mp3 を検索する
    func playSound(named: String) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "mp3", subdirectory: "Resources/Sounds")
            ?? Bundle.main.url(forResource: named, withExtension: "mp3", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: named, withExtension: "mp3") else {
            #if DEBUG
            print("[AudioService] 音声ファイルが見つかりません: \(named).mp3")
            #endif
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = soundEffectVolume
            player.prepareToPlay()
            player.play()

            // 再生完了後にプレイヤーを解放（メモリ管理）
            activePlayers.append(player)
            DispatchQueue.main.asyncAfter(deadline: .now() + player.duration + 0.1) { [weak self] in
                self?.activePlayers.removeAll { $0 === player }
            }
        } catch {
            #if DEBUG
            print("[AudioService] 再生エラー (\(named)): \(error)")
            #endif
        }
    }

    // MARK: - ボイス再生
    /// ボイスを再生する
    /// - Parameter named: ファイル名（拡張子なし）。例: "voice_correct"
    /// - Note: Bundle.main から Resources/Sounds 内の mp3 を検索する
    func playVoice(named: String) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "mp3", subdirectory: "Resources/Sounds")
            ?? Bundle.main.url(forResource: named, withExtension: "mp3", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: named, withExtension: "mp3") else {
            #if DEBUG
            print("[AudioService] ボイスファイルが見つかりません: \(named).mp3")
            #endif
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = soundEffectVolume
            player.prepareToPlay()
            player.play()

            activePlayers.append(player)
            DispatchQueue.main.asyncAfter(deadline: .now() + player.duration + 0.1) { [weak self] in
                self?.activePlayers.removeAll { $0 === player }
            }
        } catch {
            #if DEBUG
            print("[AudioService] ボイス再生エラー (\(named)): \(error)")
            #endif
        }
    }

    // MARK: - 音階再生
    /// 音階を再生する
    /// - Parameter note: SoundFiles.noteDo ～ noteSi のいずれかの値（例: "note_do"）
    func playNote(note: String) {
        guard let url = Bundle.main.url(forResource: note, withExtension: "mp3", subdirectory: "Resources/Sounds")
            ?? Bundle.main.url(forResource: note, withExtension: "mp3", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: note, withExtension: "mp3") else {
            #if DEBUG
            print("[AudioService] 音階ファイルが見つかりません: \(note).mp3")
            #endif
            return
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = soundEffectVolume * 0.85
            player.prepareToPlay()
            player.play()

            activePlayers.append(player)
            DispatchQueue.main.asyncAfter(deadline: .now() + player.duration + 0.1) { [weak self] in
                self?.activePlayers.removeAll { $0 === player }
            }
        } catch {
            #if DEBUG
            print("[AudioService] 音階再生エラー (\(note)): \(error)")
            #endif
        }
    }

    // MARK: - 連続音階再生
    /// 音階を連続再生する（パターン完成メロディ用）
    /// - Parameters:
    ///   - notes: 再生するノートファイル名の配列（例: [SoundFiles.noteDo, SoundFiles.noteRe]）
    ///   - interval: ノート間の間隔（秒）。デフォルト0.45秒
    ///   - completion: 全ノート再生完了後に呼ばれるコールバック
    func playNoteSequence(notes: [String], interval: TimeInterval = 0.45, completion: (() -> Void)? = nil) {
        guard !notes.isEmpty else {
            completion?()
            return
        }
        for (index, note) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + interval * Double(index)) { [weak self] in
                self?.playNote(note: note)
            }
        }
        // 最後のノート再生開始 + 音ファイルの実音長(0.8秒) 後にcompletionを呼ぶ
        let totalDuration = interval * Double(notes.count - 1) + 0.8
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
            completion?()
        }
    }
}
