#!/usr/bin/env python3
"""
Popping Shower - App Icon Generator
Python標準ライブラリ（struct, zlib）のみでPNGを生成するスクリプト
"""

import struct
import zlib
import math
import os

# 出力先ディレクトリ
OUTPUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "PoppingShower", "PoppingShower", "Resources",
    "Assets.xcassets", "AppIcon.appiconset"
)

WIDTH = 1024
HEIGHT = 1024

# シャボン玉の位置・サイズ定義
BUBBLES = [
    {"cx": 560, "cy": 380, "radius": 140},  # 大きい玉（中央やや右上）
    {"cx": 300, "cy": 550, "radius": 90},   # 中くらいの玉（左中央）
    {"cx": 680, "cy": 680, "radius": 60},   # 小さい玉（右下）
]

# ===== PNG書き出し =====

def write_png(filepath, width, height, pixels_rgba):
    """pixels_rgba: list of (r, g, b, a) tuples, row by row, top to bottom"""

    def chunk(name, data):
        c = name + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    # PNGシグネチャ
    sig = b'\x89PNG\r\n\x1a\n'

    # IHDRチャンク (カラータイプ6 = RGBA)
    ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 6, 0, 0, 0))

    # IDATチャンク（ピクセルデータ）
    raw = b''
    for y in range(height):
        raw += b'\x00'  # フィルタータイプ: None
        for x in range(width):
            r, g, b, a = pixels_rgba[y * width + x]
            raw += bytes([r, g, b, a])
    idat = chunk(b'IDAT', zlib.compress(raw, level=6))

    # IENDチャンク
    iend = chunk(b'IEND', b'')

    with open(filepath, 'wb') as f:
        f.write(sig + ihdr + idat + iend)

# ===== 描画ユーティリティ =====

def lerp_color(c1, c2, t):
    """2色の線形補間"""
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(len(c1)))


def radial_gradient(width, height, color_center, color_edge):
    """放射グラデーション背景を生成（RGBA、アルファは255固定）"""
    pixels = []
    cx, cy = width / 2, height / 2
    max_dist = math.sqrt(cx ** 2 + cy ** 2)
    for y in range(height):
        for x in range(width):
            dist = math.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            t = min(dist / max_dist, 1.0)
            r, g, b = lerp_color(color_center[:3], color_edge[:3], t)
            pixels.append((r, g, b, 255))
    return pixels


def solid_background(width, height, color_rgb):
    """単色背景を生成"""
    r, g, b = color_rgb
    return [(r, g, b, 255)] * (width * height)


def alpha_blend(bg, fg_rgba):
    """フォアグラウンド（RGBA）をバックグラウンド（RGB, A=255）にアルファブレンド"""
    cr, cg, cb, ca = fg_rgba
    br, bg_, bb, _ = bg
    alpha = ca / 255.0
    nr = int(br * (1 - alpha) + cr * alpha)
    ng = int(bg_ * (1 - alpha) + cg * alpha)
    nb = int(bb * (1 - alpha) + cb * alpha)
    return (nr, ng, nb, 255)


def draw_filled_circle(pixels, width, height, cx, cy, radius, color_rgba):
    """塗りつぶし円を描画（アルファブレンド）"""
    x0 = max(0, int(cx - radius) - 1)
    x1 = min(width, int(cx + radius) + 2)
    y0 = max(0, int(cy - radius) - 1)
    y1 = min(height, int(cy + radius) + 2)
    for y in range(y0, y1):
        for x in range(x0, x1):
            dist = math.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            if dist <= radius:
                idx = y * width + x
                pixels[idx] = alpha_blend(pixels[idx], color_rgba)


def draw_circle_outline(pixels, width, height, cx, cy, radius, color_rgba, thickness=2):
    """円の輪郭線を描画（アルファブレンド）"""
    x0 = max(0, int(cx - radius - thickness) - 1)
    x1 = min(width, int(cx + radius + thickness) + 2)
    y0 = max(0, int(cy - radius - thickness) - 1)
    y1 = min(height, int(cy + radius + thickness) + 2)
    outer = radius + thickness / 2
    inner = radius - thickness / 2
    for y in range(y0, y1):
        for x in range(x0, x1):
            dist = math.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            if inner <= dist <= outer:
                idx = y * width + x
                pixels[idx] = alpha_blend(pixels[idx], color_rgba)


def draw_ellipse(pixels, width, height, cx, cy, rx, ry, color_rgba, angle_deg=0.0):
    """楕円を描画（回転あり、アルファブレンド）"""
    angle = math.radians(angle_deg)
    cos_a = math.cos(angle)
    sin_a = math.sin(angle)
    margin = int(max(rx, ry)) + 2
    x0 = max(0, int(cx - margin))
    x1 = min(width, int(cx + margin) + 1)
    y0 = max(0, int(cy - margin))
    y1 = min(height, int(cy + margin) + 1)
    for y in range(y0, y1):
        for x in range(x0, x1):
            dx = x - cx
            dy = y - cy
            # 回転座標系に変換
            lx = dx * cos_a + dy * sin_a
            ly = -dx * sin_a + dy * cos_a
            # 楕円内判定
            if (lx / rx) ** 2 + (ly / ry) ** 2 <= 1.0:
                idx = y * width + x
                pixels[idx] = alpha_blend(pixels[idx], color_rgba)


def draw_rounded_rect_mask(width, height, radius):
    """角丸矩形マスクを返す（内側True）"""
    mask = [False] * (width * height)
    for y in range(height):
        for x in range(width):
            # 4コーナーの判定
            in_rect = True
            if x < radius and y < radius:
                in_rect = math.sqrt((x - radius) ** 2 + (y - radius) ** 2) <= radius
            elif x >= width - radius and y < radius:
                in_rect = math.sqrt((x - (width - radius)) ** 2 + (y - radius) ** 2) <= radius
            elif x < radius and y >= height - radius:
                in_rect = math.sqrt((x - radius) ** 2 + (y - (height - radius)) ** 2) <= radius
            elif x >= width - radius and y >= height - radius:
                in_rect = math.sqrt((x - (width - radius)) ** 2 + (y - (height - radius)) ** 2) <= radius
            mask[y * width + x] = in_rect
    return mask


def apply_rounded_rect(pixels, width, height, corner_radius):
    """角丸矩形の外側を透明にする"""
    mask = draw_rounded_rect_mask(width, height, corner_radius)
    for i in range(len(pixels)):
        if not mask[i]:
            r, g, b, _ = pixels[i]
            pixels[i] = (r, g, b, 0)


def draw_bubble(pixels, width, height, cx, cy, radius, bubble_alpha=180):
    """シャボン玉を描画する（半透明白 + ハイライト楕円 + 輪郭線）"""
    # メインの半透明白い円
    draw_filled_circle(pixels, width, height, cx, cy, radius, (255, 255, 255, bubble_alpha))

    # ハイライト（左上方向の小さな楕円）
    highlight_rx = radius * 0.35
    highlight_ry = radius * 0.22
    highlight_cx = cx - radius * 0.28
    highlight_cy = cy - radius * 0.32
    highlight_alpha = int(255 * 0.8)
    draw_ellipse(pixels, width, height, highlight_cx, highlight_cy,
                 highlight_rx, highlight_ry, (255, 255, 255, highlight_alpha), angle_deg=-30)

    # 輪郭線
    draw_circle_outline(pixels, width, height, cx, cy, radius, (255, 255, 255, 200), thickness=2)


# ===== アイコン生成関数 =====

def generate_normal_icon(width, height):
    """通常版アイコンを生成"""
    print("  通常版 生成中...")

    # 放射グラデーション背景: 水色(#6BCDFF) → 青(#6B8FFF)
    center_color = (0x6B, 0xCD, 0xFF)
    edge_color   = (0x6B, 0x8F, 0xFF)
    pixels = radial_gradient(width, height, center_color, edge_color)

    # シャボン玉3つ（通常版: bubble_alpha=180）
    for b in BUBBLES:
        draw_bubble(pixels, width, height, b["cx"], b["cy"], b["radius"], bubble_alpha=180)

    # 角丸適用（230px radius）
    apply_rounded_rect(pixels, width, height, 230)

    return pixels


def generate_dark_icon(width, height):
    """ダークモード版アイコンを生成"""
    print("  ダークモード版 生成中...")

    # 単色背景: 濃紺(#1A2A4A)
    pixels = solid_background(width, height, (0x1A, 0x2A, 0x4A))

    # シャボン玉3つ（ダーク版: bubble_alpha=200）
    for b in BUBBLES:
        draw_bubble(pixels, width, height, b["cx"], b["cy"], b["radius"], bubble_alpha=200)

    # 角丸適用
    apply_rounded_rect(pixels, width, height, 230)

    return pixels


def generate_tinted_icon(normal_pixels, width, height):
    """ティンテッド版アイコンを生成（グレースケール変換）"""
    print("  ティンテッド版 生成中...")

    pixels = []
    for r, g, b, a in normal_pixels:
        # 輝度値（BT.601）
        luma = int(0.299 * r + 0.587 * g + 0.114 * b)
        pixels.append((luma, luma, luma, a))
    return pixels


# ===== メイン =====

def main():
    print(f"出力先: {OUTPUT_DIR}")
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    # 通常版
    print("\n[1/3] AppIcon.png")
    normal_pixels = generate_normal_icon(WIDTH, HEIGHT)
    out_path = os.path.join(OUTPUT_DIR, "AppIcon.png")
    write_png(out_path, WIDTH, HEIGHT, normal_pixels)
    print(f"  -> 書き出し完了: {out_path}")

    # ダークモード版
    print("\n[2/3] AppIcon-Dark.png")
    dark_pixels = generate_dark_icon(WIDTH, HEIGHT)
    out_path = os.path.join(OUTPUT_DIR, "AppIcon-Dark.png")
    write_png(out_path, WIDTH, HEIGHT, dark_pixels)
    print(f"  -> 書き出し完了: {out_path}")

    # ティンテッド版（通常版をグレースケール変換）
    print("\n[3/3] AppIcon-Tinted.png")
    tinted_pixels = generate_tinted_icon(normal_pixels, WIDTH, HEIGHT)
    out_path = os.path.join(OUTPUT_DIR, "AppIcon-Tinted.png")
    write_png(out_path, WIDTH, HEIGHT, tinted_pixels)
    print(f"  -> 書き出し完了: {out_path}")

    print("\n全アイコンの生成が完了したのだ！")


if __name__ == "__main__":
    main()
