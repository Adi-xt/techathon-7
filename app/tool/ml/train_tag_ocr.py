#!/usr/bin/env python3
"""
Trains JalSaakshi's 13-class Tag Character Recognizer (`TagCharMLP-v2-Real`)
on character crops rendered onto real-world Wikimedia paper/bottle texture
patches (tool/ml/real_raw/) with multiple fonts, rotations, blur, and noise.

Exports trained MLP weights to:
  assets/models/tag_ocr_model.json
"""

import json
import os
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from sklearn.neural_network import MLPClassifier

CHARS = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "B", "S", "-"]
CHAR_W = 16
CHAR_H = 24

FONT_CANDIDATES = [
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    "/System/Library/Fonts/Supplemental/Arial.ttf",
    "/System/Library/Fonts/Supplemental/Arial Narrow Bold.ttf",
    "/System/Library/Fonts/Helvetica.ttc",
    "/System/Library/Fonts/Supplemental/Courier New Bold.ttf",
    "/System/Library/Fonts/Supplemental/Verdana Bold.ttf",
]


def available_fonts() -> list[str]:
    return [f for f in FONT_CANDIDATES if os.path.exists(f)]


def normalize_glyph(patch: np.ndarray) -> np.ndarray:
    pmin = float(np.min(patch))
    pmax = float(np.max(patch))
    if pmax - pmin < 15.0:
        return np.zeros((CHAR_H * CHAR_W,), dtype=np.float64)

    inv = np.clip((pmax - patch) / (pmax - pmin), 0.0, 1.0)
    inv[inv < 0.18] = 0.0

    h, w = inv.shape
    scale = min((CHAR_W - 2) / max(1, w), (CHAR_H - 2) / max(1, h))
    nw = max(1, min(CHAR_W, int(round(w * scale))))
    nh = max(1, min(CHAR_H, int(round(h * scale))))

    pil = Image.fromarray((inv * 255).astype(np.uint8), mode="L")
    resized = pil.resize((nw, nh), Image.BILINEAR)

    canvas = Image.new("L", (CHAR_W, CHAR_H), 0)
    ox = (CHAR_W - nw) // 2
    oy = (CHAR_H - nh) // 2
    canvas.paste(resized, (ox, oy))
    return np.asarray(canvas, dtype=np.float64).reshape(-1) / 255.0


def render_char_sample(
    ch: str,
    font_path: str,
    real_textures: list[Image.Image],
    rng: random.Random,
) -> np.ndarray:
    size = rng.randint(24, 52)
    font = ImageFont.truetype(font_path, size)
    paper = rng.randint(220, 255)
    ink = rng.randint(10, 55)

    # Blend subtle real-world paper/surface texture into background
    if real_textures and rng.random() < 0.6:
        tex = rng.choice(real_textures).resize((80, 80), Image.BILINEAR)
        tex_arr = np.asarray(tex, dtype=np.float32)
        tex_norm = (tex_arr - np.mean(tex_arr)) * 0.12 + paper
        bg_arr = np.clip(tex_norm, 190, 255).astype(np.uint8)
        img = Image.fromarray(bg_arr, mode="L")
    else:
        img = Image.new("L", (80, 80), paper)

    draw = ImageDraw.Draw(img)
    draw.text((40, 40), ch, fill=ink, font=font, anchor="mm")

    angle = rng.uniform(-5.0, 5.0)
    img = img.rotate(angle, resample=Image.BILINEAR, fillcolor=paper)
    if rng.random() < 0.45:
        img = img.filter(ImageFilter.GaussianBlur(radius=rng.uniform(0.3, 1.1)))

    arr = np.asarray(img, dtype=np.float32)
    noise = np.random.default_rng(rng.randint(0, 10**6)).normal(0, 3.0, arr.shape)
    arr = np.clip(arr + noise, 0, 255)

    thresh = paper - (paper - ink) * 0.35
    ys, xs = np.where(arr < thresh)
    if len(xs) == 0 or len(ys) == 0:
        return np.zeros((CHAR_H * CHAR_W,), dtype=np.float64)
    crop = arr[ys.min() : ys.max() + 1, xs.min() : xs.max() + 1]
    return normalize_glyph(crop)


def main():
    root = Path(__file__).resolve().parents[2]
    raw_bgs = sorted((root / "tool" / "ml" / "real_raw" / "backgrounds").glob("*.jpg"))[:50]
    textures = [Image.open(p).convert("L") for p in raw_bgs]
    model_out = root / "assets" / "models" / "tag_ocr_model.json"
    model_out.parent.mkdir(parents=True, exist_ok=True)

    fonts = available_fonts()
    if not fonts:
        raise RuntimeError("No system fonts found for OCR training.")

    rng = random.Random(2026)
    X, y = [], []
    samples_per_class = 550

    for c_idx, ch in enumerate(CHARS):
        for _ in range(samples_per_class):
            fpath = rng.choice(fonts)
            vec = render_char_sample(ch, fpath, textures, rng)
            if float(np.sum(vec)) > 0.5:
                X.append(vec)
                y.append(c_idx)

    X = np.array(X, dtype=np.float64)
    y = np.array(y, dtype=np.int64)

    idx = np.arange(len(X))
    np.random.default_rng(42).shuffle(idx)
    split = int(len(X) * 0.85)
    X_train, y_train = X[idx[:split]], y[idx[:split]]
    X_val, y_val = X[idx[split:]], y[idx[split:]]

    clf = MLPClassifier(
        hidden_layer_sizes=(128, 64),
        activation="relu",
        alpha=0.004,
        max_iter=500,
        random_state=42,
    )
    clf.fit(X_train, y_train)
    val_acc = float(clf.score(X_val, y_val))
    print(f"Trained TagCharMLP-v3-Real on {len(X_train)} real-textured crops (13 classes)")
    print(f"Character validation accuracy ({len(X_val)} crops): {val_acc:.4f}")

    payload = {
        "modelName": "TagCharMLP-v3-Real",
        "classes": CHARS,
        "charWidth": CHAR_W,
        "charHeight": CHAR_H,
        "coefs": [w.tolist() for w in clf.coefs_],
        "intercepts": [b.tolist() for b in clf.intercepts_],
        "trainCount": int(len(X_train)),
        "valAccuracy": val_acc,
    }
    model_out.write_text(json.dumps(payload))
    print(f"Saved model to {model_out}")


if __name__ == "__main__":
    main()
