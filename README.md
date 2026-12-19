# Marketing Campaign Analytics

End-to-end analytics project on a real marketing-campaign dataset: interrogate it with **SQL**, cross-check in **Excel**, and present the findings as an interactive **Power BI** dashboard.

**This is an investigation, not an app.** The deliverable is the insight + the dashboard + this repo.

- **Live dashboard:** _[paste Power BI Service "Publish to web" link here — Phase 5]_
- **Dataset:** Kaggle "Marketing Campaign" (iFood/CRM), ~2,240 customers. One row = one customer, with demographics, category spend, purchase channels, and whether they accepted the last campaign (`Response`).

---

## Repo structure

```
marketing-campaign-analytics/
├── data/          # marketing_campaign.csv  (download from Kaggle)
├── sql/           # analysis.sql  — the three business-question queries
├── dashboard/     # marketing_campaign.pbix + dashboard.png + validation.xlsx
└── README.md
```

---

## The three business questions

1. **Who responds to the campaign?** — response rate by income band.
2. **How do responders differ from everyone else?** — avg income and avg total spend, responders vs non-responders. *(the core comparison)*
3. **Which channel drives purchases?** — web vs catalog vs store.

A note on data quality: the `Income` column has a few blank values — normal for real data. The income queries filter them out with `WHERE Income IS NOT NULL AND Income <> ''`.

---

## Findings

_Replace each placeholder with your real number once you've run the queries. One honest line each — if a result is boring or runs opposite to what you expected, write what you actually found._

- **Response rate:** overall ~`[__]`% responded; highest in the `[__]` segment.
- **Responders vs non:** responders averaged `[__]` income and `[__]` total spend, vs `[__]` income and `[__]` spend for non-responders.
- **Channel:** `[__]` drove the most purchases → **recommendation:** `[__]`.

---

## How it was built

| Phase | Tool | What happened |
|-------|------|---------------|
| Load  | DB Browser for SQLite | Imported the CSV (semicolon-separated) into a `campaign` table |
| Analyse | SQL | Ran the three queries in `sql/analysis.sql` |
| Validate | Excel | Reproduced the Q1 grouping with a pivot table + XLOOKUP + bar chart (`dashboard/validation.xlsx`) |
| Present | Power BI | One-page dashboard: KPI card, segment bar, responder comparison, channel mix, slicer |
| Publish | Power BI Service | Published to web for a live link |

> **Note:** "Publish to web (public)" means anyone with the link can view it. Fine for this public Kaggle demo dataset — never use that mode for real or confidential company data.
