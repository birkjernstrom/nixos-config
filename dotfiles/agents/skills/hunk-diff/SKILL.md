---
name: hunk-diff
description: "Open the changes you made in a Hunk diff review pane and annotate them. Use when the user runs /hunk-diff or asks to review your changes in Hunk."
argument-hint: "[git ref or range, e.g. main or HEAD~2]"
disable-model-invocation: true
---

Open a live Hunk review of the changes you made in this session and leave short notes that explain them. The user reviews in Hunk, writes their own line comments with `c`, then runs `/hunk-apply` so you can act on them.

Never run interactive Hunk commands (`hunk diff`, `hunk show`) in your own shell; they need a TTY. Launch them in a tmux pane and drive them with `hunk session *`.

## 1. Pick the diff target

- `$ARGUMENTS` set: use it as the target (`hunk diff <target>`).
- Otherwise, if your changes are all uncommitted: the working tree (`hunk diff`).
- Otherwise, if you committed during this session: the commit before your first one, e.g. `hunk diff <base-sha>`. It shows commits plus uncommitted work.

Untracked files are included by default. If unrelated files that existed before you started show up, scope the review with `-- <pathspec...>`.

## 2. Find or open the session

```bash
root=$(git rev-parse --show-toplevel)
hunk session list --json
```

Match a session by `repoRoot == $root`.

- **Session exists**: `hunk session reload --repo "$root" -- diff [target] [-- <pathspec...>]`
- **No session, inside tmux** (`$TMUX` is set):
  ```bash
  tmux split-window -h -l 65% -c "$root" "hunk diff --watch --agent-notes [target] [-- <pathspec...>]"
  ```
  Then poll `hunk session list --json` for up to about five seconds until it is registered.
- **No session, outside tmux**: tell the user to run `hunk diff --watch [target]` in another terminal, then stop.

If `session list` reports no sessions while Hunk is visibly running, the sandbox is blocking the localhost daemon. Retry with the sandbox disabled.

## 3. Annotate

1. `hunk session review --repo "$root" --json` for the file and hunk structure.
2. Write one batch of notes and apply it with `--focus` so agent notes are visible:
   ```bash
   hunk session comment apply --repo "$root" --stdin --focus <<'EOF'
   {"comments":[{"filePath":"src/x.ts","newLine":42,"summary":"Why this changed","rationale":"Optional detail","author":"agent"}]}
   EOF
   ```
3. Anchor each note on the line it explains (`newLine`, or `oldLine` for deletions). Cover intent, non-obvious decisions, risks and open questions. Skip mechanical hunks, and use at most one note per logical change.
4. Navigate to the first note: `hunk session navigate --repo "$root" --next-comment`.

## 4. Hand off

Tell the user in a line or two:
- what is open, and how many notes you left
- in Hunk, `c` comments on the current line and `a` toggles agent notes; they can reply to your notes too
- run `/hunk-apply` when done, with optional extra instructions

For the full CLI, run `hunk skill show hunk-review`.
