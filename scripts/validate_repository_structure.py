#!/usr/bin/env python3
"""Validate root numbered folders and README/documentation invariants."""

from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[1]
NUMBERED = re.compile(r"^(\d{2})-")
INTENDED_ROOT = {
    "00-Introduction",
    "01-Cloud",
    "02-Terraform",
}


def main() -> int:
    errors: list[str] = []
    numbered = [
        path
        for path in ROOT.iterdir()
        if path.is_dir() and NUMBERED.match(path.name)
    ]

    sequences: dict[int, list[Path]] = {}
    for path in numbered:
        match = NUMBERED.match(path.name)
        sequence = int(match.group(1))
        sequences.setdefault(sequence, []).append(path)

    for sequence, folders in sorted(sequences.items()):
        if len(folders) > 1:
            names = ", ".join(folder.name for folder in folders)
            errors.append(f"Duplicate sequence {sequence:02d}: {names}")

    if sequences:
        minimum = min(sequences)
        maximum = max(sequences)
        for sequence in range(minimum, maximum + 1):
            if sequence not in sequences:
                errors.append(f"Missing sequence {sequence:02d}")

    for path in numbered:
        readme = path / "README.md"
        if not readme.exists():
            errors.append(f"Missing README.md for numbered folder: {path.name}")

    if errors:
        print("Repository structure validation failed:")
        for error in errors:
            print(f"- {error}")
        return 1

    print(f"Repository structure validation passed for {len(numbered)} numbered folders.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
