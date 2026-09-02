---
name: glab
description: Interact with GitLab (merge requests, review comments, issues, pipelines) via the `glab` CLI, scoped to the self-hosted instance at gitlab.betty.services. Use whenever the user references a GitLab MR/issue by number or URL, or asks to "look up", "read", "summarise", "fetch comments on", "review", or "get details on" a merge request, issue, or pipeline. Also use when the user pastes a URL like https://gitlab.betty.services/code/my-bb/-/merge_requests/3935.
---

# glab

Pull GitLab data (merge requests, review comments, issues, pipelines) via the `glab` CLI. The CLI is the source of truth — don't guess MR contents from the number alone, and don't fall back to `WebFetch` on the GitLab URL (it's an authenticated internal instance; web fetch won't work).

## Prerequisites

1. `glab` must be on PATH. If `command -v glab` returns nothing, stop and tell the user to install it (https://gitlab.com/gitlab-org/cli).
2. The user must be authed to `gitlab.betty.services`. If a command fails with an auth error, tell the user to run `glab auth login --hostname gitlab.betty.services` themselves (interactive — don't run it for them).
3. **Ignore the telemetry warning.** Commands often print `Could not send telemetry data: ... 403 insufficient_scope`. This is harmless noise from a token-scope limitation, not a failure. The real output is still there.
4. A stale-version notice (`A new version of glab has been released`) may also appear — ignore it.

## Resolving the target

- Project is **auto-detected from the git remote** when you run inside a repo, so `glab mr view 3935` works with no project flag.
- For raw `api` calls you must pass the URL-encoded project path: `code/my-bb` → **`code%2Fmy-bb`**.
- From a URL like `.../code/my-bb/-/merge_requests/3935`, the MR number is `3935` and the project is `code/my-bb`.
- If the user is vague ("that MR"), ask for the number/URL — don't guess.

## Merge requests

```bash
glab mr view <id>          # title, state, author, comment count, description
glab mr diff <id>          # full diff
glab mr list               # open MRs for the current repo
```

To list changed files only:

```bash
glab mr diff <id> 2>/dev/null | grep -E '^\+\+\+'
```

## Review comments (the common ask)

`glab mr view` only shows a *count* of comments, not their bodies. To read them, hit the API. **Prefer the `discussions` endpoint over `notes`** — it groups comments and, crucially, carries the `position` object with `new_path` + `new_line` so you can map each comment to a file:line.

```bash
glab api "projects/code%2Fmy-bb/merge_requests/<id>/discussions?per_page=100" 2>/dev/null > /tmp/disc.json
python3 -c "
import json
for disc in json.load(open('/tmp/disc.json')):
    for n in disc.get('notes', []):
        if n.get('system'):            # skip 'changed the description', 'added N commits', etc.
            continue
        pos = n.get('position')
        loc = f\"{pos['new_path']}:{pos['new_line']}\" if pos else '(general)'
        print(f\"--- {n['author']['name']} @ {loc} ---\")
        print(n['body'])
        print()
"
```

Notes:
- **Always filter `system: true`** — those are activity-log entries, not human/bot comments.
- Automated review comments on this instance come from the `gitlab-ci-release` bot. When summarising, say so — a human reviewer's comment carries different weight than a bot's, and bot findings are worth a sanity-check.
- `position: null` means a general MR-level comment (not tied to a line); `position` present means an inline diff comment.
- Write to a temp file first if you're going to parse with a separate `python3`/`jq` step — piping `glab api` straight into a parser occasionally yields empty stdin here (the telemetry line goes to stderr, but be defensive).

## Issues & pipelines

```bash
glab issue view <id>
glab ci status             # pipeline status for the current branch
glab ci view               # interactive pipeline view (avoid in non-interactive runs)
```

## Reporting back

- Lead with the one-line answer to what the user asked.
- For review comments, give each as **file:line + the finding**, grouped and ranked by apparent severity. Quote the bot/reviewer text rather than heavily paraphrasing technical claims.
- Include a clickable URL when you have it.

## Don't

- Don't `WebFetch` the GitLab URL — it's an authed internal instance; use the CLI.
- Don't treat the telemetry 403 or version-upgrade notice as an error.
- Don't run write commands (`glab mr note`, `glab mr approve`, `glab mr merge`, `glab issue create`, etc.) unless the user explicitly asks. Reading is safe; writing/approving/merging is not.
- Interactive `glab` subcommands don't work in non-interactive runs — prefer the non-interactive/`--json`/`api` variants.
