#!/usr/bin/env bash
set -euo pipefail

# Non-mutating validation for Jira access via acli and optional REST fallback.

usage() {
  cat <<'EOF'
Usage:
  readonly_smoke_test.sh [--limit N]

Options:
  --limit N   Number of issues/comments to fetch per query (default: 3)
  --help      Show this message

Optional environment variables (for REST checks):
  ATLASSIAN_SITE
  ATLASSIAN_EMAIL
  ATLASSIAN_API_TOKEN
EOF
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "missing dependency: $1" >&2
    exit 1
  }
}

limit=3
while [[ $# -gt 0 ]]; do
  case "$1" in
    --limit)
      if [[ $# -lt 2 ]]; then
        echo "--limit requires a numeric value" >&2
        exit 1
      fi
      limit="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! [[ "$limit" =~ ^[0-9]+$ ]]; then
  echo "--limit must be a non-negative integer" >&2
  exit 1
fi

require_cmd acli
require_cmd jq
require_cmd curl

echo "== auth status (cli) =="
auth_json="$(acli jira auth status --json)"
echo "$auth_json" | jq -r '{status, site: (.site // .sites[0].site // .sites[0].url // "unknown")}'

echo
echo "== jira: recent assigned work items (cli) =="
jira_json="$(acli jira workitem search --jql 'assignee = currentUser() ORDER BY updated DESC' --limit "$limit" --json)"
echo "$jira_json" | jq -r '.[]? | "\(.key)\t\(.fields.status.name // "unknown")\t\(.fields.summary // "")"'

first_issue_key="$(echo "$jira_json" | jq -r '.[0].key // empty')"
if [[ -n "$first_issue_key" ]]; then
  echo
  echo "== jira: view first issue (cli) =="
  acli jira workitem view "$first_issue_key" --json | jq -r '{key, status: .fields.status.name, summary: .fields.summary, updated: .fields.updated}'

  echo
  echo "== jira: comments on first issue (cli) =="
  comments_json="$(acli jira workitem comment list --key "$first_issue_key" --limit "$limit" --json)"
  if echo "$comments_json" | jq -e 'type=="array"' >/dev/null 2>&1; then
    echo "$comments_json" | jq -r '"count=\(length)"'
  else
    echo "$comments_json" | jq -r '"count=\(.total // (.results | length) // 0)"'
  fi
fi

if [[ -n "${ATLASSIAN_SITE:-}" && -n "${ATLASSIAN_EMAIL:-}" && -n "${ATLASSIAN_API_TOKEN:-}" ]]; then
  echo
  echo "== jira: recent assigned work items (rest) =="
  jira_rest="$(curl -sS -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
    --get "https://$ATLASSIAN_SITE/rest/api/3/search/jql" \
    --data-urlencode "jql=assignee = currentUser() ORDER BY updated DESC" \
    --data-urlencode "maxResults=$limit" \
    --data-urlencode "fields=summary,status,priority,updated")"
  echo "$jira_rest" | jq -r '.issues[]? | "\(.key)\t\(.fields.status.name // "unknown")\t\(.fields.summary // "")"'
else
  echo
  echo "REST checks skipped (set ATLASSIAN_SITE, ATLASSIAN_EMAIL, ATLASSIAN_API_TOKEN to enable)."
fi

echo
echo "readonly smoke test complete"
