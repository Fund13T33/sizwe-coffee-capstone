# Sizwe Coffee (Pty) Ltd: Final Capstone

Witle Academy Data Analytics Bootcamp. Brief: find out what is happening to this business, then say where the next R5 million should go.

**Answer in three sentences**
1. Gross margin fell from 34.7% to 33.0% because of product mix: Bulk Commercial grew from 25% to 34% of revenue at a 19.9% margin. Discounting and input costs did not change.
2. On 1 January 2024 all wholesale customers moved from 30 to 60-day terms and took about 85 days, so wholesale debtors rose from R59.6m to R87.8m.
3. After the costs of winning, serving and financing customers, subscription earns 18.7% and wholesale 14.8%, so the R5m goes into 100 new subscription accounts, released in two tranches.

Control total: FY2025 revenue = R480,000,023.35 (financial year ends 30 June).

## Files

| File | What it is |
|---|---|
| `01_ERD.pdf` | Data model, grain, keys, integrity gaps (data-quality problem or real feature), scope statement |
| `02_analysis.sql` | Commented SQL, query IDs Q1.1 to Q4.3 |
| `03_analysis.ipynb` | Python analysis, run with output visible |
| `04_model.xlsx` | Financial model: assumptions on their own sheet, channel contribution, payment terms, venture cash flows, sensitivity |
| `05_pack.pbix` | Power BI report (5 pages). `05_pack.pdf` is the same evidence as a PDF |
| `06_board_paper.pdf` | Board paper, 4 pages |
| `07_presentation.pdf` | Presentation, 15 minutes |
| `data/` | CSVs used to build the Power BI report |

## How to trace a number
Every figure in the board paper maps to a query (Q-reference), a notebook section or a model sheet: see `05_pack.pdf`.

## Assumptions that are not in the data
CAC R50k per account, 95% retention, 90% incrementality, 11.5% cost of funds, 45-day target terms, cost allocation drivers (distribution by orders, warehousing by units). All are on the Assumptions sheet of `04_model.xlsx`.

## Known limits
- Roastery capacity and market size are not in the data, so growth is limited by the sales team's onboarding rate (about 80 accounts a year).
- Listing fees (R7.2m) and trade promotions (R5.7m) do not tie to the GL (R2.5m and R4.7m). The detailed files are used.
- Wholesale net contribution by product line is approximate.
