//
//  AppRoute.swift
//  PoppingShower
//
//  Created by Claude on 2026/02/28.
//

import Foundation

/// アプリ内のナビゲーションルートを定義
/// NavigationStack の navigationDestination(for:) で使用する
enum AppRoute: Hashable {
    /// 色と数モード
    case colorNumberMode
    /// パターン認識モード
    case patternMode
    /// 音階バブルモード
    case musicMode
    /// 結果画面（ステージ・スコア・スター数を渡す）
    case result(stage: Stage, score: Int, stars: Int)
}
