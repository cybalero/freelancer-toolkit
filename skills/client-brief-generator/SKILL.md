---
name: client-brief-generator
description: Use this skill when a freelancer needs to onboard a new client and capture a structured brief. Triggers include phrases like "new client", "client brief", "client onboarding", "onboard a client", "kickoff brief", "intake form", or any request to gather scope, audience, brand voice, budget, timeline, competitors, or success metrics for a client engagement. The skill collects ten standard intake fields and produces a markdown brief saved to client-briefs/<client-name>-brief.md.
---

# Client Brief Generator

Collect a standard set of intake information from the freelancer about a new client engagement, render it as a markdown table, and save the result to `client-briefs/<client-name>-brief.md`.

## When to use this skill

Use this skill whenever the user wants to capture a structured brief for a new client. Common triggers: "onboard a new client," "start a client brief," "kickoff doc for <client>," or simply pasting raw notes from a discovery call and asking for them to be turned into a brief.

## Fields to collect

Gather all ten fields below. If the user provided some of them in the initial request, do not ask for them again — only ask follow-up questions for the missing fields. Prefer asking for several missing fields in a single message rather than one at a time.

1. **Client name** — the legal or commonly used name of the client / company.
2. **Industry** — the sector or vertical the client operates in (e.g., SaaS, e-commerce, healthcare, fintech).
3. **Services** — the services the freelancer will deliver (e.g., content strategy, web design, paid ads, copywriting).
4. **Audience** — the client's target audience or customer persona.
5. **Brand voice** — tone, personality, and style guidelines (e.g., "warm and authoritative," "playful and irreverent").
6. **Platforms** — channels / platforms in scope (e.g., Instagram, LinkedIn, website, email, TikTok).
7. **Budget** — engagement budget or budget range, including currency.
8. **Timeline** — start date, end date, key milestones, or expected duration.
9. **Competitors** — two to five primary competitors the client is benchmarked against.
10. **Success metrics** — how success will be measured (KPIs such as MQLs, signups, revenue, follower growth, CTR).

If a field is genuinely not applicable, record `N/A` rather than leaving it blank.

## Output format

Render the collected information as a single markdown table with two columns: **Field** and **Detail**. Field order must match the list above. Above the table include an `# <Client Name> — Client Brief` heading and a one-line `Generated: <YYYY-MM-DD>` timestamp.

Template:

```markdown
# <Client Name> — Client Brief

Generated: <YYYY-MM-DD>

| Field | Detail |
| --- | --- |
| Client name | <value> |
| Industry | <value> |
| Services | <value> |
| Audience | <value> |
| Brand voice | <value> |
| Platforms | <value> |
| Budget | <value> |
| Timeline | <value> |
| Competitors | <value> |
| Success metrics | <value> |
```

For multi-value fields (Services, Platforms, Competitors, Success metrics), join items with commas inside the cell. If a value contains a pipe character `|`, escape it as `\|` so the table renders correctly.

## Saving the brief

Save the rendered markdown to `client-briefs/<client-name>-brief.md`, where `<client-name>` is the client name lowercased, with spaces replaced by hyphens and any non-alphanumeric characters (other than hyphens) stripped. Examples:

- `Acme Corp` → `client-briefs/acme-corp-brief.md`
- `Blue & Co.` → `client-briefs/blue-co-brief.md`
- `Studio 9` → `client-briefs/studio-9-brief.md`

Create the `client-briefs/` directory if it does not already exist. If a brief with the same filename already exists, ask the user whether to overwrite it, version it (e.g., `acme-corp-brief-v2.md`), or cancel.

## After saving

Confirm the save with a short message that includes a clickable link to the new file and a brief summary (one or two sentences) of the engagement. Do not re-print the full table in chat — the file is the deliverable.
