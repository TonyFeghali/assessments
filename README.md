# Courage to Fall assessments

One small engine, many assessments. Each assessment is one settings file in `assessments/`.
Answers are saved anonymously in Supabase. No Google Sheets.

## Files
- `index.html` — the engine: questions, private result with a dot on the 2x2, big-screen tally.
- `assessments/ai-edition.json` — Courage to Fall Assessment: AI Edition (12 items, Drive x Fear).
- `config.js` — Supabase URL and public key.
- `supabase/setup.sql` — database tables and rules, run once.

## Links
| What | Link |
|---|---|
| Room (Jan 7) | `/` |
| Pilot | `/?mode=pilot` |
| Retest | same pilot link, choose "retake", same code |
| Big screen tally | `/#tally` (or `/?mode=pilot#tally` for the pilot) |
| Another event tag | add `?e=name` |
| Another assessment | add `?a=file-name` |

## New assessment
Copy `assessments/ai-edition.json`, change items, dials, cut-off, quadrant names and cards, save as a new name.
Open `/?a=new-name`. No database change needed. For a flat CSV, copy the `export_ai_edition` view in `setup.sql`, keeping its `revoke` line: without it the view is readable by anyone.
Today the engine supports one result type: two dials on a 2x2. Other shapes need engine work.

## One-time setup
### Supabase (about 10 minutes)
1. supabase.com > sign up with the team account > New project. Region: Frankfurt. Free plan. Save the database password.
2. SQL Editor > New query > paste all of `supabase/setup.sql` > Run. Expect "Success. No rows returned".
3. Project Settings > API Keys: copy the **publishable** key (or the legacy `anon` key). The Project URL is on the project home. Paste both into `config.js`.
   Never paste the secret or `service_role` key anywhere in this repository.
   If asked at project creation, keep the Data API enabled.
4. Free projects pause after 7 days without traffic. Open the dashboard the day before any live session.

### Test
Open the page, answer once, then Supabase > Table Editor > `responses`: one row should appear.

### Export
SQL Editor: `select * from export_ai_edition;` > Download CSV.

## Privacy
No names, no emails. The result shows only on the respondent's phone. The tally shows totals and anonymous dots.
