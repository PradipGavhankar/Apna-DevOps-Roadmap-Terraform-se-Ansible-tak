#!/usr/bin/env python3
"""Safe helpers for creating, renaming and reordering repository folders."""

from __future__ import annotations

import argparse
import re
import shutil
import sys
from pathlib import Path
from urllib.parse import unquote


ROOT = Path(__file__).resolve().parents[1]
SEQUENCE_DIR = re.compile(r"^(\d+)-")


def top_level_sequence_dirs() -> list[Path]:
    return sorted(
        (
            path
            for path in ROOT.iterdir()
            if path.is_dir()
            and not path.name.startswith(".")
            and SEQUENCE_DIR.match(path.name)
        ),
        key=lambda path: int(SEQUENCE_DIR.match(path.name).group(1)),
    )


def rewrite_markdown_links(rename_map: dict[Path, Path]) -> int:
    changed = 0
    link_pattern = re.compile(r"(!?\[[^\]]*\]\()([^)\n]+)(\))")

    for markdown in ROOT.rglob("*"):
        if (
            not markdown.is_file()
            or markdown.suffix.lower() != ".md"
            or ".git" in markdown.parts
        ):
            continue

        text = markdown.read_text(encoding="utf-8")

        def replace_link(match: re.Match[str]) -> str:
            nonlocal changed
            prefix, body, suffix = match.groups()
            body = body.strip()
            angle_wrapped = body.startswith("<") and body.endswith(">")
            if angle_wrapped:
                body_inner = body[1:-1]
            else:
                body_inner = body

            parts = body_inner.split(maxsplit=1)
            target = parts[0]
            title = f" {parts[1]}" if len(parts) == 2 else ""
            if (
                target.startswith(("http://", "https://", "#", "mailto:"))
                or "://" in target
            ):
                return match.group(0)

            target_path = unquote(target.split("#", 1)[0])
            fragment = "#" + target.split("#", 1)[1] if "#" in target else ""
            old_absolute = (markdown.parent / target_path).resolve()

            new_absolute = None
            for old, new in rename_map.items():
                try:
                    old_relative = old_absolute.relative_to(old)
                    new_absolute = new / old_relative
                    break
                except ValueError:
                    continue

            if new_absolute is None:
                return match.group(0)

            relative = new_absolute.relative_to(markdown.parent) if False else Path(
                __import__("os").path.relpath(new_absolute, markdown.parent)
            )
            relative_text = relative.as_posix()
            if not relative_text.startswith("."):
                relative_text = "./" + relative_text
            rewritten = "<" + relative_text + fragment + ">" if angle_wrapped else relative_text + fragment + title
            changed += 1
            return prefix + rewritten + suffix

        updated = link_pattern.sub(replace_link, text)
        if updated != text:
            markdown.write_text(updated, encoding="utf-8")

    return changed


def rename_folder(old: str, new: str, dry_run: bool = False) -> int:
    old_path = (ROOT / old).resolve()
    new_path = (ROOT / new).resolve()
    if not old_path.is_dir():
        raise ValueError(f"Folder does not exist: {old}")
    if old_path == new_path:
        return 0
    if new_path.exists():
        raise ValueError(f"Destination already exists: {new}")
    if ROOT not in old_path.parents or ROOT not in new_path.parents:
        raise ValueError("Folders must stay under the repository root")

    print(f"{old} -> {new}")
    if dry_run:
        return 1

    temp = ROOT / f".folder-rename-{old_path.name}-{new_path.name}"
    if temp.exists():
        shutil.rmtree(temp)
    old_path.rename(temp)
    temp.rename(new_path)
    return rewrite_markdown_links({old_path: new_path})


def create_folder(name: str) -> None:
    folder = ROOT / name
    if folder.exists():
        raise ValueError(f"Folder already exists: {name}")
    folder.mkdir(parents=False)
    readme = folder / "README.md"
    readme.write_text(
        "\n".join(
            [
                f"# {name}",
                "",
                "## 1. Introduction",
                "यह नया learning module है।",
                "",
                "## 2. Why is it required?",
                "अपनी real-world problem को हल करने के लिए यह module बनाएं।",
                "",
                "## 3. Architecture",
                "Required architecture और workflow यहां document करें।",
                "",
                "## 4. Prerequisites",
                "- Terraform",
                "- Required provider CLI",
                "- Least-privilege credentials",
                "",
                "## 5. Implementation",
                "Working example यहां रखें।",
                "",
                "## 6. Validation",
                "```bash",
                "terraform fmt -check -recursive",
                "terraform init -backend=false",
                "terraform validate",
                "```",
                "",
                "## 7. Security",
                "Secrets commit न करें और least privilege का उपयोग करें।",
                "",
                "## 8. Cost Optimization",
                "Cost impacting resources और cleanup plan यहां रखें।",
                "",
            ]
        ),
        encoding="utf-8",
    )
    print(f"Created {name}/README.md")


def reorder_folder(folder_name: str, position: int, dry_run: bool = False) -> int:
    directories = top_level_sequence_dirs()
    matches = [path for path in directories if path.name == folder_name]
    if not matches:
        matches = [path for path in directories if path.name.startswith(f"{folder_name}-")]
    if len(matches) != 1:
        raise ValueError(f"Expected one matching numbered folder, found {len(matches)}")

    selected = matches[0]
    remaining = [path for path in directories if path != selected]
    if position < 0:
        position = 0
    if position > len(directories):
        position = len(directories)

    ordered = remaining[:position] + [selected] + remaining[position:]
    suffixes = [SEQUENCE_DIR.match(path.name).group(1) for path in directories]
    ordered_names = [re.sub(r"^\d+-", f"{i:02d}-", path.name) for i, path in enumerate(ordered)]

    planned: list[tuple[Path, Path]] = []
    for path, name in zip(ordered, ordered_names):
        if name != path.name:
            planned.append((path, ROOT / name))

    if dry_run:
        for old, new in planned:
            print(f"{old.name} -> {new.name}")
        return len(planned)

    temp_paths: dict[Path, Path] = {}
    for index, (old, _) in enumerate(planned):
        temp = ROOT / f".reorder-{index}-{old.name}"
        if temp.exists():
            shutil.rmtree(temp)
        old.rename(temp)
        temp_paths[temp] = old

    rename_map: dict[Path, Path] = {}
    for temp, old in temp_paths.items():
        new = next(new for source, new in planned if source == old)
        temp.rename(new)
        rename_map[old] = new

    link_changes = rewrite_markdown_links(rename_map)
    print(f"Reordered {selected.name}; sequence now has {len(directories)} directories")
    print(f"Updated {link_changes} Markdown link targets")
    return link_changes


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    subcommands = parser.add_subparsers(dest="command", required=True)

    create = subcommands.add_parser("create-folder")
    create.add_argument("name")

    rename = subcommands.add_parser("rename-folder")
    rename.add_argument("old")
    rename.add_argument("new")
    rename.add_argument("--dry-run", action="store_true")

    reorder = subcommands.add_parser("reorder")
    reorder.add_argument("folder")
    reorder.add_argument("position", type=int)
    reorder.add_argument("--dry-run", action="store_true")
    return parser


def main() -> int:
    args = build_parser().parse_args()
    try:
        if args.command == "create-folder":
            create_folder(args.name)
        elif args.command == "rename-folder":
            rename_folder(args.old, args.new, args.dry_run)
        elif args.command == "reorder":
            reorder_folder(args.folder, args.position, args.dry_run)
        return 0
    except (OSError, ValueError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
