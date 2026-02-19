# Jira CLI Capabilities (`acli`)

Snapshot source: `acli version 1.3.13-stable`

## Jira Command Tree

```text
acli jira
  auth
    login
    logout
    status
    switch
  board
    create
    delete
    get
    list-sprints
    search
  dashboard
    search
  field
    create
    delete
  filter
    change-owner
    get
    get-columns
    list
    search
    update
  project
    archive
    create
    delete
    list
    restore
    update
    view
  sprint
    create
    delete
    update
    view
  workitem
    archive
    assign
    attachment
      delete
      list
    clone
    comment
      create
      delete
      list
      update
      visibility
    create
    delete
    edit
    link
      create
      delete
      list
      type
    search
    transition
    unarchive
    view
    watcher
      list
      remove
```

## Read-Only Commands to Prefer

- `acli jira auth status`
- `acli jira workitem search`
- `acli jira workitem view`
- `acli jira workitem comment list`
- `acli jira project list`
- `acli jira project view`
- `acli jira filter list`
- `acli jira dashboard search`

## Routing Rule

1. Use `acli` when the command exists and output fields are sufficient.
2. Use REST for missing filters, pagination constraints, expansions, or unsupported resources.
3. Stay read-only by default unless the user asks for mutation.
