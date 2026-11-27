---
name: hunk-apply
description: "Apply the review comments the user left in a live Hunk session, reply to each, and refresh the review. Use when the user runs /hunk-apply after /hunk-diff."
argument-hint: "[extra instructions]"
disable-model-invocation: true
---

Make the changes the user asked for in their Hunk review comments, then report back inside Hunk so the next review round starts from the updated diff.

## 1. Collect pending feedback

```bash
root=$(git rev-parse --show-toplevel)
hunk session get --repo "$root" --json
hunk session comment list --repo "$root" --type all --json
```

If no session exists, tell the user to run `/hunk-diff` first. If `session list` reports no sessions while Hunk is visibly running, the sandbox is blocking the localhost daemon. Retry with the sandbox disabled.

Each note has `noteId`, `source` (`user`, `agent` or `ai`), optional `parentId`, `filePath`, `hunkIndex`, `newRange` or `oldRange`, and `body`.

A note is **pending** when:
- `source == "user"`, and
- no note with `source == "agent"` has `parentId` equal to its `noteId`.

A user note whose `parentId` points to one of your notes is a reply to your explanation. Treat it as feedback on that same anchor.

Also treat `$ARGUMENTS` as instructions for this round. If nothing is pending and `$ARGUMENTS` is empty, say so and stop.

## 2. Apply

For each pending note:
1. Read the file around the anchor line. Remember that `newRange` is on the new side and `oldRange` is on the deleted side.
2. Make the requested change. Apply notes that ask for the same thing in one coherent edit.
3. If a note is a question, answer it instead of changing code.
4. If a note is ambiguous or you disagree with it, do not guess. Reply with your question or reasoning, and leave the code alone.

Run the project's relevant checks after editing, if any exist.

## 3. Reply and refresh

Reply to every note you handled in one batch. A reply inherits its parent's anchor:

```bash
hunk session comment apply --repo "$root" --stdin --focus <<'EOF'
{"comments":[{"replyTo":"user:123","summary":"Done: renamed to fooBar in all three call sites","author":"agent"}]}
EOF
```

Keep the replies short: say what changed, or ask the question. That reply is what marks the note as handled for the next `/hunk-apply`.

Then reload the session using its current source, as reported by `session get` (usually `-- diff`, or `-- diff <ref>`):

```bash
hunk session reload --repo "$root" -- diff [target]
```

If the new changes deserve explanation, add a few new agent notes as in `/hunk-diff`.

## 4. Report

In chat, give a compact list: each note, followed by what you did or asked. Then remind the user they can comment again in Hunk and rerun `/hunk-apply`.
