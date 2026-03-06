import Foundation

/// サウンドファイル名定数
/// アプリ全体で使用する音声ファイル名を定義
enum SoundFiles {
    // バブル関連（spec: 06_sound_spec.md）
    static let bubblePopCorrect = "bubble_pop_correct"
    static let bubblePopWrong = "bubble_pop_wrong"

    // 効果音
    static let correct = "correct"
    static let incorrect = "incorrect"
    static let applause = "applause"
    static let sparkle = "sparkle"

    // TODO: 音階のファイル名
    static let noteDo = "note_do"
    static let noteRe = "note_re"
    static let noteMi = "note_mi"
    static let noteFa = "note_fa"
    static let noteSo = "note_so"
    static let noteLa = "note_la"
    static let noteSi = "note_si"

    // TODO: ボイスのファイル名
    static let voiceGreat = "voice_great"
    static let voiceWellDone = "voice_well_done"
    static let voiceYay = "voice_yay"
}
