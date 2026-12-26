#!/usr/bin/env python3
"""
Downloads real-world Creative Commons images from Wikimedia Commons API
(no API key, no CAPTCHA) for JalSaakshi's training & held-out evaluation:
  - bottles: real plastic/glass/reagent/water bottles
  - blurry: real out-of-focus / motion-blurred photographs
  - glare: real sun glare / lens flare / specular reflection photographs
  - backgrounds: real outdoor/school/concrete/soil/lab bench scenes
"""

import json
import os
import time
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image

CATEGORIES = {
    "bottles": [
        "plastic water bottle",
        "water bottle",
        "reagent bottle",
        "sample bottle",
        "glass bottle",
        "mineral water bottle",
    ],
    "blurry": [
        "motion blur",
        "out of focus",
        "blurred photo",
        "blurry night",
    ],
    "glare": [
        "lens flare",
        "sun glare",
        "glare reflection",
        "sunlight reflection water",
    ],
    "backgrounds": [
        "hand pump village india",
        "concrete texture",
        "wooden desk",
        "laboratory bench",
    ],
}

UA = "JalSaakshiFieldApp/1.0 (https://github.com/Adi-xt/techathon-7)"


def search_commons(query: str, limit: int = 30) -> list[dict]:
    params = urllib.parse.urlencode({
        "action": "query",
        "generator": "search",
        "gsrsearch": f"filetype:bitmap {query}",
        "gsrnamespace": 6,
        "gsrlimit": limit,
        "prop": "imageinfo",
        "iiprop": "url|mime|size",
        "iiurlwidth": 640,
        "format": "json",
    })
    url = "https://commons.wikimedia.org/w/api.php?" + params
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=20) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    pages = data.get("query", {}).get("pages", {})
    out = []
    for p in pages.values():
        infos = p.get("imageinfo") or []
        if not infos:
            continue
        info = infos[0]
        mime = info.get("mime", "")
        if mime not in ("image/jpeg", "image/png", "image/webp"):
            continue
        dl_url = info.get("thumburl") or info.get("url")
        if dl_url:
            out.append({
                "pageid": p.get("pageid"),
                "title": p.get("title", ""),
                "url": dl_url,
            })
    return out


def download_image(url: str, dest: Path) -> bool:
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            raw = resp.read()
        tmp = dest.with_suffix(".tmp")
        tmp.write_bytes(raw)
        with Image.open(tmp) as im:
            im = im.convert("RGB")
            if min(im.width, im.height) < 160:
                tmp.unlink(missing_ok=True)
                return False
            im.save(dest, "JPEG", quality=90)
        tmp.unlink(missing_ok=True)
        return True
    except Exception:
        dest.with_suffix(".tmp").unlink(missing_ok=True)
        return False


def main():
    root = Path(__file__).resolve().parents[2]
    raw_dir = root / "tool" / "ml" / "real_raw"
    raw_dir.mkdir(parents=True, exist_ok=True)

    target_per_cat = 45
    manifest = {}

    for cat, queries in CATEGORIES.items():
        cdir = raw_dir / cat
        cdir.mkdir(parents=True, exist_ok=True)
        existing = list(cdir.glob("*.jpg"))
        seen_ids = set()
        downloaded = len(existing)
        manifest[cat] = []

        for q in queries:
            if downloaded >= target_per_cat:
                break
            try:
                hits = search_commons(q, limit=30)
            except Exception as e:
                print(f"Search error for {q}: {e}")
                continue
            for h in hits:
                if downloaded >= target_per_cat:
                    break
                pid = str(h["pageid"])
                if pid in seen_ids:
                    continue
                seen_ids.add(pid)
                dest = cdir / f"{cat}_{pid}.jpg"
                if dest.exists():
                    manifest[cat].append({"file": dest.name, "title": h["title"], "url": h["url"]})
                    continue
                if download_image(h["url"], dest):
                    downloaded += 1
                    manifest[cat].append({"file": dest.name, "title": h["title"], "url": h["url"]})
                time.sleep(0.08)

        print(f"{cat}: {len(list(cdir.glob('*.jpg')))} real images ready in {cdir}")

    (raw_dir / "manifest.json").write_text(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()
