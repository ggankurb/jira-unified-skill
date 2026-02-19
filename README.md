# Jira Unified Skill

Production-ready Codex skill for Jira Cloud operations using:
- `acli` first
- Jira REST API as fallback for coverage gaps
- read-only default behavior with explicit write gating

## What is in this repo

- `jira-unified/SKILL.md`: trigger metadata and execution workflow
- `jira-unified/scripts/readonly_smoke_test.sh`: non-mutating Jira auth/search/view/comments check
- `jira-unified/scripts/capability_scan.sh`: CLI and OpenAPI coverage snapshot
- `jira-unified/references/`: CLI and REST routing references
- `tools/quick_validate.py`: validates SKILL frontmatter and basic structure
- `tools/package_skill.py`: packages the skill into a distributable `.skill` file

## Quick start

1. Clone this repository.
2. Copy `jira-unified` into your Codex skills folder (`$CODEX_HOME/skills`).
3. Run validation:

```bash
python3 tools/quick_validate.py jira-unified
```

4. Optionally package for distribution:

```bash
python3 tools/package_skill.py jira-unified dist
```

## Optional smoke tests

```bash
bash jira-unified/scripts/readonly_smoke_test.sh --help
bash jira-unified/scripts/capability_scan.sh --help
```

Run the smoke test live only after authenticating with Jira:

```bash
acli jira auth login --web
bash jira-unified/scripts/readonly_smoke_test.sh --limit 3
```

For REST checks in the smoke test, set:
- `ATLASSIAN_SITE`
- `ATLASSIAN_EMAIL`
- `ATLASSIAN_API_TOKEN`

## Security posture

- No destructive commands are executed by default.
- No secrets are stored in repository files.
- Scripts never print token values.
