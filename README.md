# 📊 Sizwe Coffee Capstone: Margin, Cash and Where the Next R5m Should Go

![SQL](https://img.shields.io/badge/SQL-SQLite-blue) ![Python](https://img.shields.io/badge/Python-pandas-yellow) ![Excel](https://img.shields.io/badge/Excel-Financial%20Model-green) ![Power BI](https://img.shields.io/badge/Power%20BI-DAX-orange) ![Data Analytics](https://img.shields.io/badge/Data-Analytics-lightgrey)

**Workflow:** data model → data quality checks → margin diagnosis → cash diagnosis → true channel profitability → R5m investment case → board paper and Power BI report

Final capstone for the Witle Academy Data Analytics Bootcamp (2026).

---

## 🧾 Project overview

Sizwe Coffee (Pty) Ltd is a R480m coffee business selling through wholesale and subscription channels. The brief: *find out what is happening to this business, then say where the next five million should go.*

Control total used throughout: **FY2025 revenue = R480,000,023.35** (financial year ends 30 June).

---

## ❓ The problem

1. Why did gross margin fall from 34.7% to 33.0%?
2. Is discounting the cause?
3. Where is the cash going, and what changed?
4. Which part of the business really earns the most after the costs of selling?
5. Where should the next R5m go, and what could go wrong?

**Hypotheses tested**
- Discounting or input costs reduced the margin.
- A change in product mix reduced the margin.
- A change in payment terms tied up cash in debtors.

---

## 🛠 Tools and skills

**Tools:** SQL (SQLite), Python (pandas, matplotlib), Excel (formulas, financial model), Power BI (data modelling, DAX), Graphviz

**Skills:** data modelling, data quality checks, margin and mix analysis, cash and debtor analysis, channel profitability, scenario modelling (NPV, payback), board reporting and presentation

---

## 🗂 The dataset

Thirteen CSV tables covering orders, customers, products, invoices, the general ledger, listing fees and trade promotions.

| Table | Rows | What it holds |
|---|---|---|
| sales_lines | 168,172 | One product line on one order |
| sales_orders | 48,144 | One order |
| ar_ledger | 48,144 | One invoice |
| gl_transactions | 102,003 | One journal line |
| customers | 1,400 | One customer |
| rep_visits | 9,400 | One sales visit |
| listing_fees | 1,392 | Listing fees by customer, product and quarter |
| budget | 792 | Budget by period, cost centre and account |
| trade_promotions | 640 | One promotion at one customer |
| chart_of_accounts | 43 | GL accounts |
| products | 23 | One SKU |
| reps | 18 | Sales reps |
| cost_centres | 13 | Cost centres |

---

## 🧩 Data model

![ERD](images/erd.png)

13 tables. Every relationship is one-to-many (1 : N), read as "one customer has many orders". There are no one-to-one relationships. Brown tables are master data, green tables are transactions and costs. Full grain table, keys and scope: `01_ERD.pdf`.

---

## 🔍 Data quality

Nine findings, each classified as a **data-quality problem** or a **real business feature**.

**Data-quality problems**
- 764 orders are dated before the customer's onboarding date.
- Listing fees are R7.2m in the detail file but R2.5m in the general ledger.
- Trade promotions are R5.7m in the detail file but R4.7m in the ledger.
- The ledger mixes purchases (R406m) and sales postings in one account.
- 19 journals do not balance (the largest is R14,820).

**Real business features**
- 243 wholesale customers are over their credit limit (R55.8m owed).
- All 600 wholesale customers moved to 60-day terms on 1 January 2024.
- Bulk Commercial is 34% of revenue at a 19.9% margin.

**Decision:** where the ledger and the detail files disagree, the detail files are used and the gap is flagged for Finance.

---

## 📈 Findings and report

The Power BI report (`capstone_sizwe.pbix.`) has five pages: the answer, why margin fell, where the cash went, what gross margin hides, and the ask.

![Margin bridge](images/bridge.png)

![Days to pay](images/dso.png)

![Net contribution by channel](images/channel.png)

![Net contribution by product line](images/product.png)

![Venture scenarios](images/venture.png)

---

## 🔑 Key findings

1. **Margin fell because of mix, not discounting.** Gross margin fell from 34.7% to 33.0%. Effective discount moved only from 5.76% to 5.84%. Bulk Commercial grew from 25% to 34% of revenue at a 19.9% margin.
2. **Cash is stuck in longer payment terms.** Terms went from 30 to 60 days on 1 January 2024, and customers took about 85 days to pay. Wholesale debtors rose from R59.6m to R87.8m.
3. **Gross margin hides about R82m of selling cost.** Sales teams, listing fees, promotions, distribution, warehousing and debtor funding sit below gross margin.
4. **Subscription earns more per rand than wholesale.** Net contribution is 18.7% for subscription against 14.8% for wholesale. Per rand of debtors, wholesale earns about 67 cents a year and subscription about R18.
5. **The weak spot is one product line and one policy.** Wholesale still earns R49.5m, 65% of group contribution.
6. **The investment case works if it is staged.** Base case NPV is about +R4.3m at 11.5%, with payback in Year 3.

---

## ✅ Recommendations

- Approve R2.0m now for 100 new subscription accounts, and release R3.0m only when three gates are met (32+ accounts landed, CAC at or below R55k, subscription paying within 10 days).
- Reset wholesale payment terms to 45 days, which would release about R17m of cash.
- Reprice Bulk Commercial, where each 1% is worth about R1.1m a year.
- Ask Finance to reconcile the ledger to the listing-fee and promotion files before the second tranche.

---

## ⚠️ Assumptions and limits

- CAC (R50k), retention (95%), incrementality (90%), cost of funds (11.5%) and the 45-day target terms are assumptions, not data. They sit on one sheet of `04_model.xlsx`.
- Roastery capacity and market size are not in the data, so growth is limited by the sales team's onboarding rate (about 80 accounts a year).
- Wholesale net contribution by product line is approximate.

---

## 📁 Files

| File | What it is |
|---|---|
| `01_ERD.pdf` | Data model, grain, integrity gaps and scope |
| `02_analysis.sql` | Commented SQL queries |
| `03_analysis.ipynb` | Python analysis with output |
| `04_model.xlsx` | Financial model with assumptions on their own sheet |
| `capstone_sizwe.pbix.` / `capstone_sizwe.pbix.` | Power BI report and PDF copy |
| `06_board_paper.pdf` | Board paper |
| `07_presentation.pdf` | Presentation (PDF) |
| `07_presentation.pptx` | Presentation (PowerPoint, with charts) |
| `data/` | CSVs used for the Power BI report |

---

## 🤝 Let's connect

I'm a chemical engineer moving into data analytics and always open to feedback.

- LinkedIn: [fundiswa-t404305](http://www.linkedin.com/in/fundiswa-t404305)
- GitHub: [Fund13T33](https://github.com/Fund13T33)
- Email: fundiswathwala@gmail.com

