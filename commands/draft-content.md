---
description: Draft a new piece of content for a client using their saved brief — brand voice, audience, platforms, and success metrics.
argument-hint: <client-name> <content-type> [topic]
---

# Draft Content

Draft a new piece of content (LinkedIn post, blog intro, email, ad copy, newsletter, etc.) for a specific client, using their saved client brief to drive voice, audience, platform fit, and CTA.

## Arguments

- `<client-name>` — required. The client the content is for, in the same slugified form used for the brief file (e.g., `acme-corp`). If a brief file does not exist for this slug, ask the user whether to onboard them first with `/onboard-client` or to proceed without a brief.
- `<content-type>` — required. One of `linkedin-post`, `blog-intro`, `email`, `ad-copy`, `newsletter`, or `other`. If `other`, ask the user to specify.
- `[topic]` — optional. A short topic or angle. If omitted, ask the user before drafting.

## Steps

1. **Load the brief.** Read `client-briefs/<client-name>-brief.md` and pull out brand voice, audience, platforms, and success metrics. If the file is missing, prompt the user before continuing — do not invent a voice or audience.

2. **Confirm the angle.** Restate the topic and content type in one sentence. If the user gave a clear topic in the original request, skip the confirmation and draft directly; otherwise wait for confirmation before writing.

3. **Draft.** Produce a single draft that:

   - Matches the brand voice from the brief.
   - Speaks to the documented audience at the right level of context.
   - Is sized for the platform: ~150–250 words for a LinkedIn post, ~300–500 words for a blog intro, ~120–200 words for an email, ~50–100 words per variant for ad copy (produce 3 variants), ~400–700 words for a newsletter.
   - Includes a clear, concrete CTA tied to one of the brief's success metrics where applicable.
   - Uses platform conventions where they exist (e.g., LinkedIn line breaks, email subject line).

4. **Save.** Write the draft to `content/drafts/<client-name>-<content-type>-<YYYY-MM-DD>.md`, with YAML frontmatter capturing client, content_type, topic, status: draft, and created date. If a file with that name already exists, append `-v2`, `-v3`, and so on.

   Template:

   ```markdown
   ---
   client: <client-name>
   content_type: <content-type>
   topic: <one-line topic>
   status: draft
   created: <YYYY-MM-DD>
   ---

   <draft body>
   ```

5. **Confirm.** Reply with a one-line confirmation including a clickable link to the saved draft. Do not re-print the full draft in chat — the file is the deliverable. Suggest running the `content-editor` agent for an editorial pass before publishing.
