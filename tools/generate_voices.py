#!/usr/bin/env python3
"""
Popping Shower - Voice Sound Generator
macOS の say コマンドで日本語 TTS（Kyoko）を生成し、
lame コマンドで AIFF → MP3 に変換するスクリプト
Python 標準ライブラリ（os, tempfile, subprocess）のみを使用
"""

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

# say コマンドの音声名（日本語）
SAY_VOICE = "Kyoko"

# 読み上げ速度（wpm）: 幼児向けにゆっくりめ
SAY_RATE = 140

# mp3 ビットレート
MP3_BITRATE = "128"

# ===== ボイス定義 =====

VOICES = [
    {
        "name": "すごいね！",
        "filename": "voice_great.mp3",
        "text": "すごいね！",
        "description": "★2 獲得時",
    },
    {
        "name": "よくできたね！",
        "filename": "voice_well_done.mp3",
        "text": "よくできたね！",
        "description": "★3 獲得時",
    },
    {
        "name": "やったー！",
        "filename": "voice_yay.mp3",
        "text": "やったー！",
        "description": "褒めメッセージ表示時",
    },
]

# ===== AIFF 生成 =====

def generate_aiff(text, aiff_path):
    """say コマンドを使って テキスト → AIFF を生成する"""
    result = subprocess.run(
        [
            "say",
            "-v", SAY_VOICE,
            "-r", str(SAY_RATE),
            "-o", aiff_path,
            text,
        ],
        capture_output=True,
        text=True
    )
    if result.returncode != 0:
        raise RuntimeError(
            f"say コマンドに失敗したのだ: {result.stderr}"
        )


# ===== MP3 変換 =====

def convert_to_mp3(aiff_path, mp3_path):
    """lame コマンドを使って AIFF → MP3 に変換する"""
    result = subprocess.run(
        [LAME_PATH, "-b", MP3_BITRATE, "--quiet", aiff_path, mp3_path],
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
    print(f"音声: {SAY_VOICE} / 速度: {SAY_RATE} wpm")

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

    total = len(VOICES)
    for idx, voice in enumerate(VOICES, start=1):
        name = voice["name"]
        filename = voice["filename"]
        text = voice["text"]
        description = voice["description"]
        out_path = os.path.join(OUTPUT_DIR, filename)

        print(f"\n[{idx}/{total}] {filename} ({name} / {description})")

        # 一時 AIFF ファイルを生成
        with tempfile.NamedTemporaryFile(suffix=".aiff", delete=False) as tmp:
            tmp_aiff_path = tmp.name

        try:
            # AIFF 生成
            print(f"  TTS 生成中... (say -v {SAY_VOICE} -r {SAY_RATE})")
            generate_aiff(text, tmp_aiff_path)
            print(f"  AIFF 生成完了: {tmp_aiff_path}")

            # MP3 変換
            convert_to_mp3(tmp_aiff_path, out_path)
            print(f"  -> MP3 変換完了: {out_path}")

        finally:
            # 一時 AIFF ファイルを削除
            if os.path.exists(tmp_aiff_path):
                os.remove(tmp_aiff_path)
                print(f"  一時ファイル削除: {tmp_aiff_path}")

    print(f"\n全 {total} ファイルの生成が完了したのだ！")


if __name__ == "__main__":
    main()
