#!/usr/bin/env python3
"""
Popping Shower - Note Sound Generator
倍音付きサイン波で音階（ド〜シ）の mp3 を生成するスクリプト
Python 標準ライブラリ（struct, wave, math, os, tempfile, subprocess）のみを使用
lame コマンドで WAV → MP3 に変換する
"""

import struct
import wave
import math
import os
import tempfile
import subprocess

# ===== 設定 =====

# tools/ ディレクトリの絶対パス
TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))

# プロジェクトルート
PROJECT_ROOT = os.path.dirname(TOOLS_DIR)

# 出力先ディレクトリ
OUTPUT_DIR = os.path.join(
    PROJECT_ROOT,
    "PoppingShower", "PoppingShower", "Resources", "Sounds"
)

# lame コマンドのパス
LAME_PATH = "/opt/homebrew/bin/lame"

# サンプルレート
SAMPLE_RATE = 44100

# 音の長さ（秒）: 幼児が音を認識しやすい長さ
DURATION = 0.8

# フェードイン時間（秒）
FADE_IN_DURATION = 0.05

# フェードアウト時間（秒）
FADE_OUT_DURATION = 0.2

# 倍音ミックス比率
HARMONIC_RATIOS = [
    (1, 1.00),   # 基音: 100%
    (2, 0.30),   # 2倍音: 30%（明るい音色）
    (3, 0.15),   # 3倍音: 15%（豊かな音色）
]

# 合計振幅（クリッピング回避のための正規化係数）
TOTAL_AMPLITUDE = sum(ratio for _, ratio in HARMONIC_RATIOS)  # 1 + 0.3 + 0.15 = 1.45

# 16bit モノラルの最大振幅
MAX_AMPLITUDE = 32767

# mp3 ビットレート
MP3_BITRATE = "128"

# ===== 音階定義 =====

NOTES = [
    {"name": "ド", "filename": "note_do.mp3", "frequency": 261.63},  # C4
    {"name": "レ", "filename": "note_re.mp3", "frequency": 293.66},  # D4
    {"name": "ミ", "filename": "note_mi.mp3", "frequency": 329.63},  # E4
    {"name": "ファ", "filename": "note_fa.mp3", "frequency": 349.23},  # F4
    {"name": "ソ", "filename": "note_so.mp3", "frequency": 392.00},  # G4
    {"name": "ラ", "filename": "note_la.mp3", "frequency": 440.00},  # A4
    {"name": "シ", "filename": "note_si.mp3", "frequency": 493.88},  # B4
]

# ===== WAV 生成 =====

def generate_samples(frequency):
    """倍音付きサイン波のサンプルデータを生成する（16bit モノラル）"""
    num_samples = int(SAMPLE_RATE * DURATION)
    fade_in_samples = int(SAMPLE_RATE * FADE_IN_DURATION)
    fade_out_samples = int(SAMPLE_RATE * FADE_OUT_DURATION)

    samples = []
    for i in range(num_samples):
        t = i / SAMPLE_RATE

        # 倍音を合成
        value = 0.0
        for harmonic, ratio in HARMONIC_RATIOS:
            value += ratio * math.sin(2.0 * math.pi * frequency * harmonic * t)

        # 正規化（合計振幅で割って -1.0 〜 1.0 の範囲に収める）
        value /= TOTAL_AMPLITUDE

        # フェードイン適用（最初の fade_in_samples フレーム）
        if i < fade_in_samples:
            value *= i / fade_in_samples

        # フェードアウト適用（最後の fade_out_samples フレーム）
        fade_out_start = num_samples - fade_out_samples
        if i >= fade_out_start:
            value *= (num_samples - i) / fade_out_samples

        # 16bit 整数に変換
        sample = int(value * MAX_AMPLITUDE)
        sample = max(-MAX_AMPLITUDE, min(MAX_AMPLITUDE, sample))
        samples.append(sample)

    return samples


def write_wav(filepath, samples):
    """サンプルデータを WAV ファイルとして書き出す（16bit モノラル）"""
    with wave.open(filepath, 'w') as wf:
        wf.setnchannels(1)          # モノラル
        wf.setsampwidth(2)          # 16bit = 2 bytes
        wf.setframerate(SAMPLE_RATE)
        # リトルエンディアン signed 16bit でパック
        raw = struct.pack(f"<{len(samples)}h", *samples)
        wf.writeframes(raw)


# ===== MP3 変換 =====

def convert_to_mp3(wav_path, mp3_path):
    """lame コマンドを使って WAV → MP3 に変換する"""
    result = subprocess.run(
        [LAME_PATH, "-b", MP3_BITRATE, "--quiet", wav_path, mp3_path],
        capture_output=True,
        text=True
    )
    if result.returncode != 0:
        raise RuntimeError(
            f"lame の変換に失敗したのだ: {result.stderr}"
        )


# ===== メイン =====

def main():
    print(f"出力先: {OUTPUT_DIR}")

    # 出力先ディレクトリの存在確認
    if not os.path.isdir(OUTPUT_DIR):
        raise FileNotFoundError(
            f"出力先ディレクトリが存在しないのだ: {OUTPUT_DIR}"
        )

    # lame コマンドの存在確認
    if not os.path.isfile(LAME_PATH):
        raise FileNotFoundError(
            f"lame コマンドが見つからないのだ: {LAME_PATH}"
        )

    total = len(NOTES)
    for idx, note in enumerate(NOTES, start=1):
        name = note["name"]
        filename = note["filename"]
        frequency = note["frequency"]
        out_path = os.path.join(OUTPUT_DIR, filename)

        print(f"\n[{idx}/{total}] {filename} ({name} / {frequency} Hz)")

        # 一時 WAV ファイルを生成
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
            tmp_wav_path = tmp.name

        try:
            # サンプル生成
            print(f"  サンプル生成中... ({SAMPLE_RATE} Hz, {DURATION}s, 倍音3種)")
            samples = generate_samples(frequency)

            # WAV 書き出し
            write_wav(tmp_wav_path, samples)
            print(f"  WAV 書き出し完了: {tmp_wav_path}")

            # MP3 変換
            convert_to_mp3(tmp_wav_path, out_path)
            print(f"  -> MP3 変換完了: {out_path}")

        finally:
            # 一時 WAV ファイルを削除
            if os.path.exists(tmp_wav_path):
                os.remove(tmp_wav_path)
                print(f"  一時ファイル削除: {tmp_wav_path}")

    print(f"\n全 {total} ファイルの生成が完了したのだ！")


if __name__ == "__main__":
    main()
