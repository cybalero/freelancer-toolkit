---
description: Research a topic and draft a piece of content (blog post, social post, email, etc.) on it, saved to content/drafts/.
argument-hint: "[topic or brief]"
---

# Research and Write

Research a topic the freelancer needs to write about, then produce a first draft of the piece and save it to `content/drafts/`. Use this for blog posts, LinkedIn articles, Instagram or TikTok captions, email newsletters, landing-page copy, or any other content asset where research has to precede writing.

## Steps

1. **Parse the request.** Treat any text passed as an argument as the topic or brief. If no argument was provided, ask the user for the topic in one short follow-up.

2. **Confirm the format and constraints.** Before researching, gather any of the following that aren't already obvious from the request. Ask for missing items in a single message rather than one at a time.

   - **Format** — blog post, LinkedIn post, IG caption, TikTok script, email newsletter, landing-page section, thread, etc.
   - **Target audience** — who the piece is for. Default to the audience in the active client brief if one is loaded.
   - **Length** — word count or rough range. If unspecified, use sensible defaults: blog post 800–1,200 words; LinkedIn post 150–250 words; IG caption 80–150 words; email 200–400 words; TikTok script 90–150 words.
   - **Brand voice** — pull from the client's brief in `client-briefs/` if it exists. Otherwise ask.
   - **Call to action** — what the reader should do next (visit a page, buy, subscribe, comment, etc.). Optional.
   - **Sources to prioritize or avoid** — e.g., "use industry reports, avoid competitor blogs."
   - **Client / project** — used for the filename and for pulling brand voice. Optional; defaults to "general" if no active client.

3. **Research.** Use web search to gather current, credible information on the topic. Aim for three to six distinct, recent sources (prefer the last 18 months for fast-moving topics). Capture for each source: the title, the publisher / author, the URL, the publish date if available, and one or two key takeaways relevant to the brief.

   Skip or down-weight sources that are obviously promotional, low-quality, or that contradict the consensus without strong evidence. If the topic is contested, note where credible sources disagree rather than picking a side.

4. **Outline.** Before drafting, produce a quick internal outline (hook → key points → CTA) tailored to the format. For long-form pieces (blog, newsletter), share the outline with the user and ask for green-light before writing the full draft. For short-form pieces (caption, post), skip the outline check and go straight to drafting.

5. **Draft the piece.** Write in the requested brand voice and length. Lead with the hook, organize the body around the outline, and end with the CTA if one was specified. Cite sources inline as Markdown links where claims rest on a specific source. Avoid filler, hedge language, and AI-tell phrases like "delve into," "in today's fast-paced world," "navigate the complexities," etc.

6. **Save the draft.** Write the rendered markdown to `content/drafts/<slug>-<YYYY-MM-DD>.md`, where `<slug>` is the topic (or client + topic) lowercased, with spaces replaced by hyphens and non-alphanumerics stripped. Examples:

   - Topic "Clean beauty trends 2026" → `content/drafts/clean-beauty-trends-2026-2026-05-12.md`
   - Client "Northwind Botanicals" + topic "Retinol myths" → `content/drafts/northwind-botanicals-retinol-myths-2026-05-12.md`

   Create the `content/drafts/` directory if it does not exist. If a file with the same name already exists, append `-v2` (then `-v3`, etc.) rather than overwriting.

   Prepend the draft with YAML frontmatter:

   ```yaml
   ---
   title: <Working title>
   client: <client name or "general">
   format: <blog | linkedin | ig-caption | tiktok-script | email | other>
   target_length: <words or range>
   audience: <one-line description>
   status: draft
   created: <YYYY-MM-DD>
   sources:
     - title: <source title>
       url: <https://...>
       publisher: <publisher / author>
       date: <publish date or "n/a">
   ---
   ```

7. **Confirm.** Reply with a one-line confirmation that includes a clickable link to the draft and a two-sentence summary covering the hook and the angle taken. Do not re-print the full draft in chat — the file is the deliverable.

## Notes

- Do not invent statistics, quotes, or specific named studies. If a useful number or quote isn't found in research, either omit it or write `[stat to verify]` and flag it in the confirmation.
- If the user wants the piece reworked, edit the existing draft in place rather than creating a new version, unless they explicitly ask for a v2.
- Pair well with `/onboard-client` (for setting up the brief and folders) and `/publish` (for moving an approved draft to `content/published/`).
