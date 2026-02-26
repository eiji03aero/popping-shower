import SwiftUI

/// タイポグラフィ定数
/// アプリ全体で使用するフォントを定義
///
/// フォント方針: Hiragino Sans（ヒラギノ角ゴシック）- iOS標準搭載フォント
/// - W3（通常テキスト）+ W6（太字・タイトル・ボタン）の2ウェイト構成
/// - 追加ファイル不要・Info.plist変更不要
/// - 対象: 幼児（3〜5歳）向け、読みやすい丸ゴシック体
enum AppFonts {

    // MARK: - フォント名定数

    /// Hiragino Sans W6 - 太字（タイトル・見出し・ボタン用）
    static let w6 = "HiraginoSans-W6"

    /// Hiragino Sans W3 - 通常（本文・キャプション用）
    static let w3 = "HiraginoSans-W3"

    // MARK: - 用途別フォント

    /// 大見出し（タイトル等） - W6 32pt
    static func title() -> Font {
        Font.custom(w6, size: FontSize.title)
    }

    /// 中見出し（セクション名） - W6 24pt
    static func heading() -> Font {
        Font.custom(w6, size: FontSize.heading)
    }

    /// お題表示 - W6 28pt
    static func question() -> Font {
        Font.custom(w6, size: FontSize.question)
    }

    /// ボタンラベル - W6 20pt
    static func button() -> Font {
        Font.custom(w6, size: FontSize.button)
    }

    /// 本文 - W3 18pt
    static func body() -> Font {
        Font.custom(w3, size: FontSize.body)
    }

    /// キャプション - W3 14pt
    static func caption() -> Font {
        Font.custom(w3, size: FontSize.caption)
    }

    /// スコア・数字 - W6 36pt
    static func score() -> Font {
        Font.custom(w6, size: FontSize.score)
    }
}

// MARK: - フォントサイズ定数

/// フォントサイズ定数
/// 用途ごとのサイズを一元管理
enum FontSize {

    /// 大見出し（タイトル等）: 32pt
    static let title: CGFloat = 32

    /// 中見出し（セクション名）: 24pt
    static let heading: CGFloat = 24

    /// お題表示: 28pt
    static let question: CGFloat = 28

    /// ボタンラベル: 20pt
    static let button: CGFloat = 20

    /// 本文: 18pt
    static let body: CGFloat = 18

    /// キャプション: 14pt
    static let caption: CGFloat = 14

    /// スコア・数字: 36pt
    static let score: CGFloat = 36
}
