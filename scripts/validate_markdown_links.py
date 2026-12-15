#!/usr/bin/env python3
"""Validate relative Markdown links without network access."""

from pathlib import Path
from urllib.parse import unquote
import re
import sys


ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    broken: list[tuple[Path, str]] = []
    pattern = re.compile(r"!?\[[^\]]*\]\(([^)\n]+)\)")

    for markdown in ROOT.rglob("*"):
        if (
            not markdown.is_file()
            or markdown.suffix.lower() != ".md"
            or ".git" in markdown.parts
        ):
            continue

        text = markdown.read_text(encoding="utf-8")
        for raw in pattern.findall(text):
            raw = raw.strip()
            if raw.startswith("<") and raw.endswith(">"):
                raw = raw[1:-1]
            target = raw.split(maxsplit=1)[0]
            if target.startswith(("http://", "https://", "#", "mailto:")):
                continue
            target = unquote(target.split("#", 1)[0])
            if not target:
                continue
            resolved = (markdown.parent / target).resolve()
            if not resolved.exists():
                broken.append((markdown, target))

    if broken:
        print("Broken relative Markdown links:")
        for markdown, target in broken:
            print(f"- {markdown.relative_to(ROOT)} -> {target}")
        return 1

    print("Relative Markdown link validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
