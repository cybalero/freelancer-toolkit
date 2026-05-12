---
description: Generate a weekly status report covering work completed, hours, blockers, and next-week plan, saved to reports/weekly-report-<date>.md.
---

# Weekly Report

Generate a structured weekly status report for the freelancer's current client engagement(s) and save it to the `reports/` directory.

## Steps

1. **Determine the report date.** Use today's date in `YYYY-MM-DD` format. If the user passed a different date as an argument (e.g., `/weekly-report 2026-05-08`), use that instead. The reporting week is the seven-day window ending on the report date.

2. **Collect the four required sections.** Ask the user for any of the following that are not already supplied in their message. Prefer combining missing items into a single follow-up rather than asking one at a time.

   - **Work completed this week** — bulleted list of tasks, deliverables, and milestones hit during the reporting window. Include client/project context where relevant.
   - **Hours logged** — total hours for the week, broken down by client or workstream if more than one. Include a brief note on how the time was distributed (e.g., "12h design, 5h client comms").
   - **Blockers** — anything slowing progress: open questions, awaiting approvals, missing assets, scope ambiguity, tooling issues. If there are no blockers, write "None."
   - **Plan for next week** — bulleted list of priorities, deliverables, and meetings for the upcoming week.

3. **Render the report.** Use this template:

   ```markdown
   # Weekly Report — <YYYY-MM-DD>

   ## Work completed
   - <item>
   - <item>

   ## Hours
   - Total: <N> hours
   - Breakdown: <client/workstream: hours, ...>

   ## Blockers
   - <item, or "None">

   ## Plan for next week
   - <item>
   - <item>
   ```

4. **Save the report.** Write the rendered markdown to `reports/weekly-report-<YYYY-MM-DD>.md`. Create the `reports/` directory if it does not exist. If a file already exists at that path, ask the user whether to overwrite it, append a suffix (e.g., `weekly-report-2026-05-12-v2.md`), or cancel.

5. **Confirm.** Reply with a one-line confirmation that includes a clickable link to the saved file and the total hours for the week. Do not re-print the full report in chat.
