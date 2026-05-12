# freelancer-toolkit

A Claude Code plugin that gives independent freelancers a small, opinionated workflow for **client onboarding, weekly reporting, and content quality control**. It bundles one skill, two slash commands, and an automatic content quality-check hook.

---

## Overview

Freelancers spend a surprising amount of time on the same handful of recurring chores: kicking off a new client with a proper brief, drafting content in the right voice, getting it edited, marking it as published, sending weekly status updates, and proof-reading along the way. `freelancer-toolkit` automates each of those:

- **Onboarding** — `/onboard-client` walks Claude through gathering ten standard intake fields, saves a tidy markdown brief, and scaffolds the project's folder structure.
- **Content creation** — `/draft-content` writes a new draft for a specific client by reading their brief for voice, audience, and platform fit. The `content-editor` subagent then does a substantive editorial pass on the draft.
- **Publishing** — `/publish` moves a finished draft from `content/drafts/` to `content/published/` and stamps it with today's date in the frontmatter.
- **Weekly reporting** — `/weekly-report` produces a date-stamped status report covering work completed, hours, blockers, and next-week plan, and drops it in `reports/`.
- **Quality control** — every time a markdown, text, or HTML file is created or edited, a PostToolUse hook quietly inspects it for low word counts, unfinished `TODO` markers, and leftover `lorem ipsum`. It only prints warnings; it never blocks your work.

The plugin is intentionally small. It's meant to live alongside your real working folder for a client engagement, not replace your project management tools.

---

## Installation

The plugin ships with both a `plugin.json` manifest and a `marketplace.json` entry, so it can be installed as a single-plugin local marketplace.

### From a local folder

From inside Claude Code:

```
/plugin marketplace add <path-to-my-freelancer-plugin>
/plugin install freelancer-toolkit@freelancer-toolkit-marketplace
```

`<path-to-my-freelancer-plugin>` is the absolute path to this plugin's root folder (the one containing `.claude-plugin/`).

### From a git repository

If the plugin is hosted in git, point the marketplace at the repository URL:

```
/plugin marketplace add https://github.com/<user>/<repo>
/plugin install freelancer-toolkit@freelancer-toolkit-marketplace
```

### Verifying the install

```
/plugin list
```

You should see `freelancer-toolkit` listed as enabled. Once installed, restart Claude Code (or run `/plugin enable freelancer-toolkit` if it was disabled) and the skill, commands, and hook become available.

### Validating the manifests

If you've cloned this plugin and want to verify both manifests parse cleanly before installing:

```
claude plugin validate <path-to-my-freelancer-plugin>
```

A successful run prints `✔ Validation passed`.

---

## Skills

### `client-brief-generator`

Collects a standard set of intake information about a new client engagement, renders it as a markdown table, and saves it to `client-briefs/<client-name>-brief.md`.

**Triggers automatically when you mention things like:** "new client," "client brief," "client onboarding," "onboard a client," "kickoff brief," "intake form," or when you paste raw discovery-call notes and ask Claude to turn them into a brief.

**Fields collected (in this order):**

1. Client name
2. Industry
3. Services
4. Audience
5. Brand voice
6. Platforms
7. Budget
8. Timeline
9. Competitors
10. Success metrics

**Behavior notes:**

- If you've already mentioned some fields in your initial message, Claude won't re-ask for them — it only follows up on the gaps, and prefers asking for several at once rather than drip-feeding questions.
- Fields that are genuinely not applicable are recorded as `N/A` rather than left blank.
- Multi-value fields (services, platforms, competitors, success metrics) are joined with commas inside the table cell. Pipe characters in values are escaped so the table renders correctly.
- The output filename is derived from the client name by lowercasing, replacing spaces with hyphens, and stripping non-alphanumeric characters: `Acme Corp` → `acme-corp-brief.md`, `Blue & Co.` → `blue-co-brief.md`.
- If a brief with the same filename already exists, Claude asks whether to overwrite, version (e.g., `acme-corp-brief-v2.md`), or cancel.

---

## Commands

### `/onboard-client`

Runs the full new-client kickoff workflow end-to-end.

**What it does:**

1. Invokes the `client-brief-generator` skill to gather the ten intake fields (asking only for fields you haven't already supplied).
2. Renders and saves the brief to `client-briefs/<client-name>-brief.md`.
3. Scaffolds the project folder structure, creating any of the following that don't already exist (existing folders are left untouched):
   - `client-briefs/`
   - `content/drafts/`
   - `content/published/`
   - `reports/`
4. Replies with a short summary: a clickable link to the saved brief, which folders were created vs. already present, three to five concrete next actions tailored to the engagement, and a reminder that `/weekly-report` can be used for status updates.

### `/draft-content <client-name> <content-type> [topic]`

Drafts a new piece of content for a specific client, using their saved brief to drive voice, audience, platform, and CTA.

**Arguments:**

- `<client-name>` — the slugified client name (the form used in `client-briefs/<client-name>-brief.md`, e.g., `acme-corp`). If no brief exists for the slug, Claude asks whether to run `/onboard-client` first or proceed without one.
- `<content-type>` — one of `linkedin-post`, `blog-intro`, `email`, `ad-copy`, `newsletter`, or `other`.
- `[topic]` — optional one-line topic or angle. If omitted, Claude asks for it before drafting.

**Behavior notes:**

- Claude reads `client-briefs/<client-name>-brief.md` and grounds the draft in the documented brand voice, audience, and platforms.
- Length targets are platform-aware: ~150–250 words for a LinkedIn post, ~300–500 for a blog intro, ~120–200 for an email, ~50–100 per variant for ad copy (three variants), ~400–700 for a newsletter.
- The CTA is tied to one of the success metrics from the brief whenever possible.
- Output goes to `content/drafts/<client-name>-<content-type>-<YYYY-MM-DD>.md` with YAML frontmatter (`client`, `content_type`, `topic`, `status: draft`, `created`). Same-day collisions are versioned with `-v2`, `-v3`, etc.
- After saving, Claude suggests handing the draft to the `content-editor` agent for a polish pass.

### `/publish <draft-filename-or-path>`

Marks a draft as published — moves it from `content/drafts/` to `content/published/` and updates the frontmatter with today's date.

**Arguments:**

- `<draft-filename-or-path>` — the bare filename inside `content/drafts/` (e.g., `acme-corp-linkedin-post-2026-05-12.md`) or a full path. If omitted, Claude lists the available drafts and asks which one to publish.

**Behavior notes:**

- The frontmatter `status` flips from `draft` to `published`, and a `published: <YYYY-MM-DD>` field is added (or updated).
- If the file has no frontmatter, a minimal block is prepended.
- The file is removed from `content/drafts/` after being written to `content/published/`.
- Filename collisions in `content/published/` prompt for overwrite / version (e.g., add `-republish`) / cancel.

### `/weekly-report [date]`

Generates a structured weekly status report and saves it to `reports/weekly-report-<YYYY-MM-DD>.md`.

**Arguments:**

- Optional date in `YYYY-MM-DD` format. If omitted, today's date is used. The reporting window is the seven-day period ending on that date.

**Sections in the report:**

- **Work completed** — bulleted list of tasks, deliverables, and milestones hit during the week, with client/project context where relevant.
- **Hours** — total for the week, broken down by client or workstream if more than one.
- **Blockers** — anything slowing progress (open questions, awaiting approvals, missing assets, scope ambiguity, tooling issues), or "None."
- **Plan for next week** — bulleted list of priorities, deliverables, and meetings.

Claude asks for any of these sections you haven't already supplied in your message, combining missing items into a single follow-up rather than asking one at a time. If a report file already exists at the target path, you're offered overwrite / version (e.g., `weekly-report-2026-05-12-v2.md`) / cancel.

---

## Agents

### `content-editor`

A subagent that performs a substantive editorial pass on a content draft — checking brand voice consistency, audience fit, structure, clarity, and CTA strength.

**When it runs:**

- Proactively, after `/draft-content` saves a new file.
- On demand, whenever you ask Claude to "edit," "proofread," "polish," or "critique" a file in `content/drafts/` (or anywhere else you point it).

**What it does:**

1. Reads the draft and tries to locate the matching client brief in `client-briefs/`. If no brief is found, it proceeds anyway but flags the gap at the top of its summary.
2. Evaluates the draft along six dimensions: voice consistency, audience fit, structure, clarity, CTA strength, and mechanics (typos, repetition, inconsistent brand-name capitalization).
3. Applies inline edits directly to the file with the `Edit` tool — preserving the author's intent, the frontmatter, and the `status: draft` field. (Publication is a separate step handled by `/publish`.)
4. Replies with a short three-to-six-bullet summary grouped by category, ending in one explicit recommendation: *ship as-is*, *ship after the inline edits*, or *send back for a substantive rework*.

**What it won't do:**

- Invent new angles, change the topic, or rewrite the piece from scratch unless you explicitly ask.
- Edit a draft that is materially incomplete (one paragraph, full of `TODO`s, mid-thought) — it'll tell you to finish the draft first and explain what's missing.

The agent is allowed to use `Read`, `Edit`, `Write`, `Grep`, and `Glob`. It does not need network or shell access.

---

## MCP setup

This plugin does not ship with any MCP servers, and no MCP configuration is required to use it. The skill and commands work entirely with Claude's built-in file tools (Read, Write, Edit).

If you separately install MCP servers (for example, an Asana or Google Calendar connector) the plugin's workflows will happily coexist with them — `/onboard-client` and `/weekly-report` will still write their markdown files locally, and you can ask Claude to also push the brief into your project management tool of choice.

---

## Hooks

### `PostToolUse` — content quality check

Configured in `hooks/hooks.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash ${CLAUDE_PLUGIN_ROOT}/hooks/quality-check.sh"
          }
        ]
      }
    ]
  }
}
```

After Claude uses `Write` or `Edit` on any file, this hook runs `hooks/quality-check.sh`. The script:

1. Reads the JSON hook payload from stdin and extracts the touched file's path (using `jq` if available, falling back to a tiny `python3` snippet, then to `grep` as a last resort — so it works on minimal systems too).
2. Filters by extension: only `.md`, `.txt`, and `.html` files are inspected. Everything else exits silently.
3. Inspects the file for three common problems:
   - **Low word count** — fewer than 200 words.
   - **Placeholder copy** — the phrase `lorem ipsum` (case-insensitive).
   - **Unresolved `TODO`** — the literal token `TODO` as a standalone word (false-positive-safe — it won't trigger on "todoist" or "stodos").
4. If any of those trip, the script prints a `[quality-check]` block to **stderr** with the file path and a bulleted list of warnings.

The hook is **non-blocking by design**: it always exits 0, so a failed check never aborts the tool call or rolls back the file. Think of it as a friendly proof-reader, not a gate.

---

## Usage examples

### Example 1 — Onboarding a new client

```
You: /onboard-client Acme Corp, a B2B SaaS company. I'm doing content
     strategy and LinkedIn posts. Budget is $4k/mo, 3-month engagement.

Claude: Got it — got 4 of the 10 fields. To finish the brief I still need:
        audience, brand voice, platforms (beyond LinkedIn, if any),
        competitors, and success metrics.
        Quick answers and I'll save the brief.

You:  Audience is mid-market RevOps leaders. Voice: warm but data-driven.
      Just LinkedIn and their blog. Competitors: Gong, Clari, Mutiny.
      Success = MQLs and demo bookings.

Claude: Saved → [client-briefs/acme-corp-brief.md](client-briefs/acme-corp-brief.md)

        Folders:
        - Created: client-briefs/, content/drafts/, content/published/, reports/
        - Already present: (none)

        Next steps:
        - Draft a kickoff email with proposed first-week deliverables
        - Audit Acme's existing LinkedIn presence + top-3 competitor posts
        - Set up content calendar in content/drafts/
        - Confirm invoice terms and net-payment window
        - Schedule a 30-min discovery call to validate audience assumptions

        Tip: run /weekly-report each Friday to drop a status update in reports/.
```

### Example 2 — Drafting a LinkedIn post

```
You: /draft-content acme-corp linkedin-post why mid-market RevOps teams
     should stop optimizing dashboards and start optimizing decisions

Claude: Read brief for Acme Corp (voice: warm but data-driven; audience:
        mid-market RevOps leaders; CTA tied to demo bookings).

        Saved → content/drafts/acme-corp-linkedin-post-2026-05-12.md (218 words)

        Want me to hand this to the content-editor agent for a polish pass?
```

### Example 3 — Editing a draft with the content-editor agent

```
You: Yes, run the editor on it.

Claude (content-editor): ⚠ Voice/audience feedback grounded in the Acme Corp brief.

        Voice
        - Two sentences drifted into vendor-pitch register ("unlock," "leverage")
          — replaced with concrete verbs ("see," "decide").

        Structure
        - Opening was a stat with no hook — rewrote as a question that names
          the audience's specific frustration.
        - Final paragraph buried the CTA — moved it up one line and tied it
          directly to demo bookings.

        Mechanics
        - "RevOps" was inconsistently capitalized ("revops" in two places).

        Recommendation: ship after the inline edits.
```

### Example 4 — Publishing the draft

```
You: /publish acme-corp-linkedin-post-2026-05-12.md

Claude: Published → content/published/acme-corp-linkedin-post-2026-05-12.md
        (published: 2026-05-12)

        Don't forget to log this in Friday's /weekly-report.
```

### Example 5 — Generating a weekly report

```
You: /weekly-report
     This week: published 3 LinkedIn posts for Acme, finalized content
     calendar through June, kicked off competitor audit. ~14h total.
     No blockers. Next week: ship the audit deck, draft 4 more posts.

Claude: Saved → reports/weekly-report-2026-05-12.md  (14 hours)
```

### Example 6 — Backdating a report

```
You: /weekly-report 2026-05-08
```

Claude generates the report for the week ending 2026-05-08 and saves it as `reports/weekly-report-2026-05-08.md`.

### Example 7 — Quality-check warning

```
You: Draft a short landing page intro for Acme and save it as
     content/drafts/acme-hero.md.

Claude: [writes the file]

[quality-check] /Users/cynde/work/acme/content/drafts/acme-hero.md
  - Low word count: 84 words (recommended minimum: 200).
  - Unresolved "TODO" marker found.
```

The file is still saved — the hook is informational. You can ask Claude to expand the draft or resolve the `TODO`, and the warning will quietly go away on the next save.

---

## Plugin structure

```
my-freelancer-plugin/
├── .claude-plugin/
│   ├── plugin.json           # plugin manifest
│   └── marketplace.json      # single-plugin marketplace entry
├── agents/
│   └── content-editor.md     # editorial-pass subagent
├── commands/
│   ├── draft-content.md      # /draft-content
│   ├── onboard-client.md     # /onboard-client
│   ├── publish.md            # /publish
│   └── weekly-report.md      # /weekly-report
├── hooks/
│   ├── hooks.json            # PostToolUse registration
│   └── quality-check.sh      # content quality script
├── skills/
│   └── client-brief-generator/
│       └── SKILL.md
└── README.md
```

---

## Author

Cynde Balero — cynde.balero@gmail.com
