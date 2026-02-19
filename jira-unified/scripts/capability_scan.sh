#!/usr/bin/env bash
set -euo pipefail

# Read-only capability inventory for Jira in acli and Jira Cloud OpenAPI.

usage() {
  cat <<'EOF'
Usage:
  capability_scan.sh

Outputs:
  1) acli jira command tree (up to depth 3)
  2) Jira OpenAPI operation and tag counts
EOF
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "missing dependency: $1" >&2
    exit 1
  }
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

require_cmd acli
require_cmd python3

echo "== acli jira command tree =="
python3 - <<'PY'
import json
import re
import subprocess

def commands(cmd: str):
    try:
        p = subprocess.run(
            f"{cmd} --help",
            shell=True,
            text=True,
            capture_output=True,
            timeout=10,
        )
    except subprocess.TimeoutExpired:
        return []
    text = p.stdout + "\n" + p.stderr
    out = []
    in_block = False
    for line in text.splitlines():
        if line.strip().startswith("Available Commands"):
            in_block = True
            continue
        if in_block:
            if not line.strip() or line.strip().startswith("Flags:"):
                break
            m = re.match(r"\s{2}([a-zA-Z0-9_-]+)\s{2,}", line)
            if m:
                out.append(m.group(1))
    return out

tree = {}
for group in commands("acli jira"):
    group_cmd = f"acli jira {group}"
    leaves = commands(group_cmd)
    tree[group] = leaves

print(json.dumps({"acli jira": tree}, indent=2))
PY

echo
echo "== jira openapi tag counts =="
python3 - <<'PY'
import collections
import json
import urllib.request

url = "https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json"
with urllib.request.urlopen(url, timeout=20) as response:
    data = json.load(response)

tag_counts = collections.Counter()
operation_count = 0
for _, methods in data.get("paths", {}).items():
    for method, operation in methods.items():
        if method.lower() not in {"get", "post", "put", "patch", "delete", "head", "options", "trace"}:
            continue
        operation_count += 1
        for tag in operation.get("tags", ["(untagged)"]):
            tag_counts[tag] += 1

print(f"operations={operation_count}, tags={len(tag_counts)}")
for tag, count in tag_counts.most_common(25):
    print(f"{tag}: {count}")
PY
