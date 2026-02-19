#!/usr/bin/env python3
"""
Minimal skill validation for SKILL.md frontmatter and naming.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

import yaml


def validate_skill(skill_path: Path) -> tuple[bool, str]:
    skill_md = skill_path / "SKILL.md"
    if not skill_md.exists():
        return False, "SKILL.md not found"

    content = skill_md.read_text(encoding="utf-8")
    if not content.startswith("---"):
        return False, "No YAML frontmatter found"

    match = re.match(r"^---\n(.*?)\n---", content, re.DOTALL)
    if not match:
        return False, "Invalid frontmatter format"

    try:
        frontmatter = yaml.safe_load(match.group(1))
    except yaml.YAMLError as exc:
        return False, f"Invalid YAML in frontmatter: {exc}"

    if not isinstance(frontmatter, dict):
        return False, "Frontmatter must be a YAML dictionary"

    allowed_keys = {"name", "description", "license", "allowed-tools", "metadata"}
    unknown = set(frontmatter.keys()) - allowed_keys
    if unknown:
        return False, (
            "Unexpected frontmatter key(s): "
            + ", ".join(sorted(unknown))
            + ". Allowed keys: "
            + ", ".join(sorted(allowed_keys))
        )

    name = str(frontmatter.get("name", "")).strip()
    if not name:
        return False, "Missing 'name' in frontmatter"
    if not re.fullmatch(r"[a-z0-9-]+", name):
        return False, "name must be hyphen-case with lowercase letters, digits, or hyphens"
    if name.startswith("-") or name.endswith("-") or "--" in name:
        return False, "name cannot start/end with hyphen or include consecutive hyphens"
    if len(name) > 64:
        return False, "name too long (max 64 chars)"

    description = str(frontmatter.get("description", "")).strip()
    if not description:
        return False, "Missing 'description' in frontmatter"
    if "<" in description or ">" in description:
        return False, "description cannot contain angle brackets"
    if len(description) > 1024:
        return False, "description too long (max 1024 chars)"

    if skill_path.name != name:
        return False, f"Directory name '{skill_path.name}' must match skill name '{name}'"

    return True, "Skill is valid"


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: quick_validate.py <skill-directory>")
        return 1

    skill_path = Path(sys.argv[1]).resolve()
    if not skill_path.exists() or not skill_path.is_dir():
        print(f"Skill directory not found: {skill_path}")
        return 1

    ok, msg = validate_skill(skill_path)
    print(msg)
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
