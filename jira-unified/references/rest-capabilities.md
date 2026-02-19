# Jira REST Capabilities

Source:
- Jira OpenAPI: `https://developer.atlassian.com/cloud/jira/platform/swagger-v3.v3.json`

## Coverage Snapshot

- Jira Cloud REST operations: `617`
- Jira tag groups: `99`

## Most Active Capability Groups (by operation count)

- Issues (`23`)
- Workflow schemes (`19`)
- Workflows (`18`)
- Dashboards (`17`)
- Issue security schemes (`16`)
- Field schemes (`15`)
- Issue field configurations (`15`)
- Project versions (`15`)
- Workflow scheme drafts (`14`)
- Issue custom field contexts (`13`)
- Filters (`13`)
- Projects (`13`)
- Users (`13`)

## Practical Endpoint Patterns

### Query
- Search issues (recommended path):
  - `GET /rest/api/3/search/jql`
  - Note: `/rest/api/3/search` is deprecated/removed for some tenants.
- Bulk issue lookup:
  - `POST /rest/api/3/issue/bulk`

### Issue details
- View issue:
  - `GET /rest/api/3/issue/{issueIdOrKey}`
- Comments:
  - `GET /rest/api/3/issue/{issueIdOrKey}/comment`
- Transitions:
  - `GET /rest/api/3/issue/{issueIdOrKey}/transitions`

### Project and metadata
- List projects:
  - `GET /rest/api/3/project/search`
- Project details:
  - `GET /rest/api/3/project/{projectIdOrKey}`
- Fields:
  - `GET /rest/api/3/field`

## CLI vs REST Routing Rule

1. Use `acli` first for common issue/project workflows.
2. Use REST when CLI lacks an endpoint/filter or required response fields.
3. For reads with broad data needs, combine JQL search with per-issue fetches.
4. Keep read-only default unless the user explicitly requests writes.
