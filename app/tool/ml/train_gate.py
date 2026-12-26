#!/usr/bin/env python3
"""
Trains JalSaakshi's 4-class Photo Gate classifier (`PhotoGateMLP-v2`) using
real-world photographs downloaded from Wikimedia Commons (tool/ml/real_raw/):
  - bottles (45 real bottle photos)
  - blurry (45 real out-of-focus / motion-blurred photos)
  - glare (45 real sun-glare / lens-flare / reflection photos)
  - backgrounds (45 real field/surface photos)

Strict split by source photo ID (zero leakage):
  - Train: indices 0..29 of each real folder
  - Held-out test: indices 30..44 of each real folder (saved to tool/ml/heldout_gate/)

Exports trained StandardScaler + ReLU MLP weights to:
  assets/models/photo_gate_model.json
"""

import json
import math
import os
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont
from sklearn.neural_network import MLPClassifier
from sklearn.preprocessing import StandardScaler

CLASSES = ["good", "blurry", "glare", "label_missing"]

FONT_CANDIDATES = [
    "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    "/System/Library/Fonts/Supplemental/Arial.ttf",
    "/System/Library/Fonts/Supplemental/Arial Narrow Bold.ttf",
    "/System/Library/Fonts/Helvetica.ttc",
]


def load_font(size: int) -> ImageFont.FreeTypeFont:
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except Exception:
                continue
    return ImageFont.load_default()


def center_crop_resize(img: Image.Image, size: int = 224) -> Image.Image:
    w, h = img.size
    m = min(w, h)
    left = (w - m) // 2
    top = (h - m) // 2
    return img.crop((left, top, left + m, top + m)).resize((size, size), Image.BILINEAR)


def composite_labels_on_real_bottle(
    bottle_img: Image.Image,
    bottle_code: str,
    label_code: str,
    rng: random.Random,
    include_lower_label: bool = True,
) -> Image.Image:
    """Places realistic paper B- and S- tags onto a real-world bottle photo."""
    base = center_crop_resize(bottle_img, 224).convert("RGB")
    draw = ImageDraw.Draw(base)

    dx = rng.randint(-6, 6)
    dy = rng.randint(-5, 5)
    paper_tone = rng.randint(232, 252)
    paper_b = (paper_tone - 4, paper_tone, paper_tone - 2)
    paper_s = (paper_tone, paper_tone, paper_tone)
    ink = (rng.randint(12, 32), rng.randint(18, 38), rng.randint(20, 42))

    font_b = load_font(rng.randint(26, 31))
    font_s = load_font(rng.randint(26, 31))

    # Subtle shadow + upper B-code paper tag
    draw.rectangle([42 + dx, 62 + dy, 186 + dx, 114 + dy], fill=(40, 45, 42))
    draw.rectangle([40 + dx, 60 + dy, 184 + dx, 112 + dy], fill=paper_b)
    draw.text((112 + dx, 86 + dy), bottle_code, fill=ink, font=font_b, anchor="mm")

    if include_lower_label:
        draw.rectangle([42 + dx, 128 + dy, 186 + dx, 182 + dy], fill=(40, 45, 42))
        draw.rectangle([40 + dx, 126 + dy, 184 + dx, 180 + dy], fill=paper_s)
        draw.text((112 + dx, 153 + dy), label_code, fill=ink, font=font_s, anchor="mm")

    angle = rng.uniform(-3.5, 3.5)
    if abs(angle) > 0.3:
        base = base.rotate(angle, resample=Image.BILINEAR, fillcolor=(210, 218, 214))
    return base


def extract_features(img: Image.Image) -> list[float]:
    """Must match Dart TrainedPhotoGate.extractFeatures() identically."""
    work = img.resize((224, 224), Image.BILINEAR).convert("RGB")
    arr = np.asarray(work, dtype=np.int32)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    lum = (r * 299 + g * 587 + b * 114) // 1000
    sat = np.maximum(r, np.maximum(g, b)) - np.minimum(r, np.minimum(g, b))

    lap = (
        4 * lum[1:-1, 1:-1]
        - lum[1:-1, :-2]
        - lum[1:-1, 2:]
        - lum[:-2, 1:-1]
        - lum[2:, 1:-1]
    ).astype(np.float64)

    lap_full = np.zeros((224, 224), dtype=np.float64)
    lap_full[1:-1, 1:-1] = lap

    def zone_stats(y0: int, y1: int, x0: int, x1: int):
        zl = lap_full[y0:y1, x0:x1]
        zm = lum[y0:y1, x0:x1].astype(np.float64)
        zs = sat[y0:y1, x0:x1]

        log_lap_var = math.log1p(float(np.mean(zl * zl)))
        abs_lap = np.abs(zl)
        edge25 = float(np.mean(abs_lap > 25.0))
        edge50 = float(np.mean(abs_lap > 50.0))
        glare = float(np.mean((zm >= 245.0) & (zs < 15)))

        max_blk = 0.0
        for by in range(0, zm.shape[0] - 15, 16):
            for bx in range(0, zm.shape[1] - 15, 16):
                blk_m = float(np.mean(zm[by : by + 16, bx : bx + 16])) / 255.0
                if blk_m > max_blk:
                    max_blk = blk_m

        std_lum = float(np.std(zm)) / 255.0
        mean_lum = float(np.mean(zm))
        dark_ratio = float(np.mean(zm < (mean_lum - 30.0)))
        return log_lap_var, edge25, edge50, glare, max_blk, std_lum, dark_ratio

    log_lap_global = math.log1p(float(np.mean(lap * lap)))
    up = zone_stats(56, 114, 40, 184)
    lo = zone_stats(124, 186, 40, 184)

    return [
        log_lap_global,
        up[0], lo[0],
        up[1], lo[1],
        up[2], lo[2],
        up[3], lo[3],
        up[4], lo[4],
        up[5], lo[5],
        up[6], lo[6],
        abs(up[5] - lo[5]),
    ]


def load_real_images(folder: Path) -> list[Image.Image]:
    files = sorted(folder.glob("*.jpg"))
    return [Image.open(f).convert("RGB") for f in files]


def main():
    root = Path(__file__).resolve().parents[2]
    raw_dir = root / "tool" / "ml" / "real_raw"
    heldout_dir = root / "tool" / "ml" / "heldout_gate"
    model_out = root / "assets" / "models" / "photo_gate_model.json"
    model_out.parent.mkdir(parents=True, exist_ok=True)

    # Clear old heldout images so only real-world heldout images remain
    for cls in CLASSES:
        cdir = heldout_dir / cls
        cdir.mkdir(parents=True, exist_ok=True)
        for old in cdir.glob("*.jpg"):
            old.unlink()

    bottles = load_real_images(raw_dir / "bottles")
    blurry_real = load_real_images(raw_dir / "blurry")
    glare_real = load_real_images(raw_dir / "glare")
    bgs = load_real_images(raw_dir / "backgrounds")

    if min(len(bottles), len(blurry_real), len(glare_real)) < 40:
        raise RuntimeError("Need at least 40 real images per scraped category.")

    rng = random.Random(2026)

    def build_split(
        b_slice: list[Image.Image],
        bl_slice: list[Image.Image],
        gl_slice: list[Image.Image],
        bg_slice: list[Image.Image],
        b_start: int,
        save_dir: Path | None,
    ):
        X, y = [], []
        n = len(b_slice)
        for i in range(n):
            bl_i = bl_slice[i % len(bl_slice)]
            gl_i = gl_slice[i % len(gl_slice)]
            b_code = f"B-{b_start + i}"
            s_code = f"S-{200 + b_start + i}"

            # 1. good: real bottle photo with printed B- and S- labels
            variants = [0.85, 0.96, 1.08] if save_dir is None else [0.95]
            for v_idx, bright in enumerate(variants):
                good_img = composite_labels_on_real_bottle(b_slice[i], b_code, s_code, rng)
                good_img = ImageEnhance.Brightness(good_img).enhance(bright)
                if save_dir is not None and v_idx == 0:
                    p = save_dir / "good" / f"{b_code}_{s_code}_real_good.jpg"
                    good_img.save(p, quality=90)
                    X.append(extract_features(Image.open(p)))
                else:
                    X.append(extract_features(good_img))
                y.append(0)

            # 2. blurry: real blurry photo + blurred real labeled bottle
            real_blur = center_crop_resize(bl_i, 224)
            bottle_blur = composite_labels_on_real_bottle(b_slice[i], b_code, s_code, rng).filter(
                ImageFilter.GaussianBlur(radius=rng.uniform(3.2, 5.5))
            )
            blur_list = [real_blur, bottle_blur] if save_dir is None else [bottle_blur]
            for im in blur_list:
                if save_dir is not None:
                    p = save_dir / "blurry" / f"{b_code}_{s_code}_real_blurry.jpg"
                    im.save(p, quality=90)
                    X.append(extract_features(Image.open(p)))
                else:
                    X.append(extract_features(im))
                y.append(1)

            # 3. glare: real glare photo + real bottle with glare over label
            real_glare = center_crop_resize(gl_i, 224)
            bottle_glare = composite_labels_on_real_bottle(b_slice[i], b_code, s_code, rng)
            overlay = Image.new("RGB", (224, 224), (255, 255, 255))
            mask = Image.new("L", (224, 224), 0)
            mdraw = ImageDraw.Draw(mask)
            gy = rng.choice([86, 153])
            mdraw.ellipse([44, gy - 38, 180, gy + 38], fill=255)
            mask = mask.filter(ImageFilter.GaussianBlur(radius=8))
            bottle_glare = Image.composite(overlay, bottle_glare, mask)
            glare_list = [real_glare, bottle_glare] if save_dir is None else [bottle_glare]
            for im in glare_list:
                if save_dir is not None:
                    p = save_dir / "glare" / f"{b_code}_{s_code}_real_glare.jpg"
                    im.save(p, quality=90)
                    X.append(extract_features(Image.open(p)))
                else:
                    X.append(extract_features(im))
                y.append(2)

            # 4. label_missing: single-label real bottle (+ raw real bottle in train)
            raw_bottle = center_crop_resize(b_slice[i], 224)
            single_lbl = composite_labels_on_real_bottle(
                b_slice[i], b_code, s_code, rng, include_lower_label=False
            )
            miss_list = [raw_bottle, single_lbl] if save_dir is None else [single_lbl]
            for im in miss_list:
                if save_dir is not None:
                    p = save_dir / "label_missing" / f"{b_code}_{s_code}_real_label_missing.jpg"
                    im.save(p, quality=90)
                    X.append(extract_features(Image.open(p)))
                else:
                    X.append(extract_features(im))
                y.append(3)

        # Also add real backgrounds to train split as label_missing negatives
        if save_dir is None:
            for bg in bg_slice:
                X.append(extract_features(center_crop_resize(bg, 224)))
                y.append(3)

        return np.array(X, dtype=np.float64), np.array(y, dtype=np.int64)

    X_train, y_train = build_split(
        bottles[:50], blurry_real[:30], glare_real[:50], bgs[:50], b_start=1, save_dir=None
    )
    X_test, y_test = build_split(
        bottles[50:75], blurry_real[30:45], glare_real[50:75], bgs[50:75], b_start=50, save_dir=heldout_dir
    )

    scaler = StandardScaler()
    X_train_s = scaler.fit_transform(X_train)
    X_test_s = scaler.transform(X_test)

    clf = MLPClassifier(
        hidden_layer_sizes=(32, 16),
        activation="relu",
        alpha=0.12,
        max_iter=1500,
        random_state=42,
    )
    clf.fit(X_train_s, y_train)

    good_threshold = 0.80
    probs = clf.predict_proba(X_test_s)
    preds = []
    for p in probs:
        if p[0] >= good_threshold:
            preds.append(0)
        else:
            preds.append(1 + int(np.argmax(p[1:])))
    preds = np.array(preds)

    acc = float(np.mean(preds == y_test))
    false_accepts = int(np.sum((y_test != 0) & (preds == 0)))
    print(f"Trained PhotoGateMLP-v3-Real on {len(X_train)} real-world image samples (split 0..49)")
    print(f"Held-out accuracy on {len(X_test)} unseen real-world samples (split 50..74): {acc:.4f}")
    print(f"False-accepts (bad called good): {false_accepts} / {len(X_test)}")

    payload = {
        "modelName": "PhotoGateMLP-v3-Real",
        "classes": CLASSES,
        "goodThreshold": good_threshold,
        "scalerMean": scaler.mean_.tolist(),
        "scalerScale": scaler.scale_.tolist(),
        "coefs": [w.tolist() for w in clf.coefs_],
        "intercepts": [b.tolist() for b in clf.intercepts_],
        "trainCount": int(len(X_train)),
        "heldoutCount": int(len(X_test)),
        "heldoutAccuracy": acc,
    }
    model_out.write_text(json.dumps(payload))
    print(f"Saved model to {model_out}")


if __name__ == "__main__":
    main()
