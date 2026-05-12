---
description: Onboard a new client — collect intake info, generate a brief, scaffold project folders, and outline next steps.
---

# Onboard Client

Run the full new-client kickoff workflow. This command should be used whenever the freelancer takes on a new engagement and needs both a saved brief and a clean folder structure to work from.

## Steps

1. **Collect client information.** Invoke the `client-brief-generator` skill to gather the ten standard intake fields:
   client name, industry, services, audience, brand voice, platforms, budget, timeline, competitors, and success metrics. Ask only for fields the user has not already provided in the request.

2. **Generate and save the brief.** Render the intake as a markdown table and save it to `client-briefs/<client-name>-brief.md` using the filename convention from the skill (lowercased, hyphenated, non-alphanumerics stripped).

3. **Scaffold the project folder structure.** Create the following directories at the project root, creating any that do not already exist:

   - `client-briefs/`
   - `content/drafts/`
   - `content/published/`
   - `reports/`

   If a directory already exists, leave it untouched — do not overwrite or clear it. On platforms where empty directories cannot be tracked, add an empty `.gitkeep` file inside each new folder.

4. **Summarize next steps.** End with a short, bulleted summary that includes:

   - A clickable link to the saved brief file.
   - The folders that were created (vs. already present).
   - Three to five concrete next actions tailored to the engagement (e.g., "Draft kickoff email," "Set up content calendar in `content/drafts/`," "Schedule discovery call," "Confirm invoice terms").
   - A reminder that weekly status updates can be generated with the `/weekly-report` command.

Keep the closing summary brief — the brief file itself is the primary deliverable, not the chat output.
