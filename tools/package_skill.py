#!/usr/bin/env python3
"""
Package a skill folder into a distributable .skill archive.
"""

from __future__ import annotations

import sys
import zipfile
from pathlib import Path

from quick_validate import validate_skill


def package_skill(skill_path: Path, output_dir: Path | None = None) -> Path:
    ok, msg = validate_skill(skill_path)
    if not ok:
        raise ValueError(f"Validation failed: {msg}")

    out_dir = output_dir or Path.cwd()
    out_dir.mkdir(parents=True, exist_ok=True)
    artifact = out_dir / f"{skill_path.name}.skill"

    with zipfile.ZipFile(artifact, "w", zipfile.ZIP_DEFLATED) as archive:
        for file_path in skill_path.rglob("*"):
            if file_path.is_file():
                arcname = file_path.relative_to(skill_path.parent)
                archive.write(file_path, arcname)

    return artifact


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: package_skill.py <skill-directory> [output-directory]")
        return 1

    skill_path = Path(sys.argv[1]).resolve()
    if not skill_path.exists() or not skill_path.is_dir():
        print(f"Skill directory not found: {skill_path}")
        return 1

    output_dir = Path(sys.argv[2]).resolve() if len(sys.argv) >= 3 else None

    try:
        artifact = package_skill(skill_path, output_dir)
    except ValueError as exc:
        print(str(exc))
        return 1

    print(f"Packaged: {artifact}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
