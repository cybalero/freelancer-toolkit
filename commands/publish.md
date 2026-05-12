---
description: Mark a draft as published — move it from content/drafts/ to content/published/ and update its frontmatter with the publish date.
argument-hint: <draft-filename-or-path>
---

# Publish

Move a finished content draft from `content/drafts/` to `content/published/`, updating its frontmatter to record the publish date.

## Arguments

- `<draft-filename-or-path>` — required. Either the bare filename inside `content/drafts/` (e.g., `acme-corp-linkedin-post-2026-05-12.md`) or a full path. If the user omits the argument, list the files currently inside `content/drafts/` and ask which one to publish — do not auto-pick.

## Steps

1. **Resolve the source file.** Locate the draft inside `content/drafts/`. If the exact filename doesn't exist there, list the available drafts and ask the user to clarify. Never fall through to a fuzzy or partial match without explicit confirmation.

2. **Update frontmatter.** In the file's YAML frontmatter, change `status: draft` to `status: published` and add `published: <YYYY-MM-DD>` using today's date. If those fields are missing, add them. If the file has no frontmatter at all, prepend a minimal block containing `status: published` and `published: <date>`.

3. **Move the file.** Write the updated content to `content/published/<same-filename>` and remove the original from `content/drafts/`. Create `content/published/` if it does not yet exist. If a file with the same name already exists in `content/published/`, ask the user whether to overwrite, version (e.g., append `-republish`), or cancel.

4. **Confirm.** Reply with a one-line confirmation including a clickable link to the published file and the publish date. Suggest noting the publication in the next `/weekly-report`.
