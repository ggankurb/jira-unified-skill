---
name: jira-unified
description: Read-only-first Jira Cloud operations using the official Atlassian CLI (`acli`) with REST fallback for missing filters or fields. Use when tasks involve querying, auditing, searching, viewing, or troubleshooting Jira issues and projects, or mapping CLI workflows to REST endpoints. Only run create/update/delete when the user explicitly asks.
---

# Jira Unified

## Overview

Use this skill to execute Jira Cloud workflows with two layers:
1. Use `acli` first for supported operations and safer ergonomics.
2. Use Jira REST only for capabilities not exposed well in `acli`.

Default to non-mutating workflows. Run writes only when the user explicitly asks.

## Workflow Decision Tree

1. Confirm auth and target site.
   - `acli jira auth status --json`
2. Attempt the task with `acli` first.
   - Check `references/cli-capabilities.md`
3. If CLI lacks the needed endpoint/filter/field, switch to REST.
   - Check `references/rest-capabilities.md`
4. Run read-only diagnostics first and summarize with issue links and timestamps.
5. For any create/update/delete action, present intended changes and wait for explicit confirmation.

## Prerequisites

- `acli` installed (`acli --version`)
- `jq` installed
- `curl` installed
- Jira auth configured:
  - `acli jira auth login --web`
  - or `echo '<token>' | acli jira auth login --site '<site>' --email '<email>' --token`
- For REST fallback, set:
  - `ATLASSIAN_SITE` (example `example.atlassian.net`)
  - `ATLASSIAN_EMAIL`
  - `ATLASSIAN_API_TOKEN`

## Read-Only Recipes

### Jira via CLI
- Recent assigned issues:
  - `acli jira workitem search --jql "assignee = currentUser() ORDER BY updated DESC" --limit 10 --json`
- View one issue:
  - `acli jira workitem view KEY-123 --json`
- List comments:
  - `acli jira workitem comment list --key KEY-123 --limit 20 --json`
- List projects:
  - `acli jira project list --limit 30 --json`

### Jira via REST (fallback)
- Search by JQL (current endpoint):
```bash
curl -sS -u "$ATLASSIAN_EMAIL:$ATLASSIAN_API_TOKEN" \
  --get "https://$ATLASSIAN_SITE/rest/api/3/search/jql" \
  --data-urlencode "jql=assignee = currentUser() ORDER BY updated DESC" \
  --data-urlencode "maxResults=10" \
  --data-urlencode "fields=summary,status,priority,updated"
```
- View issue details:
  - `GET /rest/api/3/issue/{issueIdOrKey}`
- List comments:
  - `GET /rest/api/3/issue/{issueIdOrKey}/comment`

## Output Contract

1. Include absolute timestamps when source data provides them.
2. Include direct issue URLs (for example `https://<site>/browse/KEY-123`).
3. State source per finding (`acli` or REST).
4. Separate observed facts from inference.
5. Call out coverage gaps (for example when fields are not returned or endpoint data is partial).

## Write Gate

Before mutation:
1. Echo exact action, target issue/project, and intended field/value changes.
2. Ask for explicit in-thread confirmation.
3. Execute only after confirmation.

## Troubleshooting

- `acli jira auth status` fails:
  - Re-authenticate with `acli jira auth login --web`
- REST returns `401/403`:
  - Verify `ATLASSIAN_EMAIL` and `ATLASSIAN_API_TOKEN` match the target site
- REST search failures on `/rest/api/3/search`:
  - Use `/rest/api/3/search/jql` instead
- Missing fields in search output:
  - Add explicit `fields=` in REST request or fetch issue details endpoint

## Bundled Resources

- `scripts/readonly_smoke_test.sh`: Read-only health check across auth, JQL search, issue view, comments, and optional REST.
- `scripts/capability_scan.sh`: Snapshot command coverage from `acli` plus Jira OpenAPI tag counts.
- `references/cli-capabilities.md`: Jira CLI command tree snapshot for routing decisions.
- `references/rest-capabilities.md`: Jira REST endpoint patterns and CLI-vs-REST routing guidance.
