-- =====================================================================
-- Sizwe Coffee (Pty) Ltd - Final Capstone - analysis.sql
-- Dialect: SQLite (portable to SQL Server/Postgres with date-function swaps)
-- Financial year ends 30 June. FY = calendar year of the 30-June year-end.
-- Every query has an ID (Qn.n) that the board paper, deck and pack cite.
-- =====================================================================

-- ---------------------------------------------------------------
-- PHASE 1: UNDERSTAND THE BUSINESS
-- ---------------------------------------------------------------

-- Q1.1 CONTROL TOTAL: FY2025 revenue must equal R480,000,023.35
SELECT CASE WHEN CAST(substr(o.order_date,6,2) AS INT)>=7
            THEN CAST(substr(o.order_date,1,4) AS INT)+1
            ELSE CAST(substr(o.order_date,1,4) AS INT) END AS fy,
       ROUND(SUM(l.line_revenue),2) AS revenue
FROM sales_lines l JOIN sales_orders o ON o.order_id=l.order_id
GROUP BY fy;

-- Q1.2a Row counts and date ranges
SELECT 'sales_orders' t, COUNT(*) n, MIN(order_date) d0, MAX(order_date) d1 FROM sales_orders
UNION ALL SELECT 'sales_lines', COUNT(*), NULL, NULL FROM sales_lines
UNION ALL SELECT 'customers', COUNT(*), MIN(onboarded_date), MAX(onboarded_date) FROM customers
UNION ALL SELECT 'ar_ledger', COUNT(*), MIN(invoice_date), MAX(invoice_date) FROM ar_ledger
UNION ALL SELECT 'gl_transactions', COUNT(*), MIN(transaction_date), MAX(transaction_date) FROM gl_transactions
UNION ALL SELECT 'rep_visits', COUNT(*), MIN(visit_date), MAX(visit_date) FROM rep_visits
UNION ALL SELECT 'listing_fees', COUNT(*), MIN(period), MAX(period) FROM listing_fees
UNION ALL SELECT 'budget', COUNT(*), MIN(period), MAX(period) FROM budget;

-- Q1.2b INTEGRITY: orphans (lines without orders, orders without lines, orders without customers)
SELECT (SELECT COUNT(*) FROM sales_lines l LEFT JOIN sales_orders o USING(order_id) WHERE o.order_id IS NULL) AS lines_no_order,
       (SELECT COUNT(*) FROM sales_orders o LEFT JOIN sales_lines l USING(order_id) WHERE l.order_id IS NULL) AS orders_no_lines,
       (SELECT COUNT(*) FROM sales_orders o LEFT JOIN customers c USING(customer_id) WHERE c.customer_id IS NULL) AS orders_no_customer,
       (SELECT COUNT(*) FROM sales_lines l LEFT JOIN products p USING(sku) WHERE p.sku IS NULL) AS lines_no_product;

-- Q1.2c INTEGRITY (real feature or data quality?): orders dated BEFORE the customer's onboarded_date
-- Finding: 764 orders / 102 customers. Data-quality issue: onboarded_date in master is unreliable.
SELECT COUNT(*) orders_before_onboarding, COUNT(DISTINCT o.customer_id) customers
FROM sales_orders o JOIN customers c USING(customer_id) WHERE o.order_date < c.onboarded_date;

-- Q1.2d INTEGRITY: the AR ledger carries no order_id. It ties to sales per customer, not per order.
SELECT ROUND(MAX(ABS(a.amt - s.rev)),4) AS max_customer_diff
FROM (SELECT customer_id, SUM(invoice_amount) amt FROM ar_ledger GROUP BY customer_id) a
JOIN (SELECT o.customer_id, SUM(l.line_revenue) rev FROM sales_lines l JOIN sales_orders o USING(order_id) GROUP BY o.customer_id) s
USING(customer_id);

-- Q1.2e INTEGRITY: listing_fees file vs GL account 6310 (R7.2m vs R2.5m a year)
-- Finding: GL records about one third of the fees in the listing_fees file. Data-quality / completeness gap.
SELECT 'listing_fees file' src, ROUND(SUM(fee)) amt FROM listing_fees WHERE period>='2024-07'
UNION ALL
SELECT 'GL 6310 FY2025', ROUND(SUM(debit-credit)) FROM gl_transactions WHERE account_code=6310 AND period>='2024-07';

-- Q1.2f INTEGRITY: GL cost of sales posted from Purchases as well as Sales (double-count risk).
-- Finding: GL 5000 includes purchase postings; sales_lines.cogs is the clean cost-of-sales source.
SELECT source_module, ROUND(SUM(debit-credit)) amt FROM gl_transactions
WHERE CAST(account_code AS TEXT)='5000' GROUP BY source_module; -- both years: Sales R609.6m, Purchases R406.0m

-- Q1.2g INTEGRITY: unbalanced journals in the GL
SELECT journal_ref, ROUND(SUM(debit)-SUM(credit),2) diff FROM gl_transactions
GROUP BY journal_ref HAVING ABS(SUM(debit)-SUM(credit))>0.005;

-- Q1.2h REAL FEATURE: customers over credit limit at 30 Jun 2025 (credit limits are not enforced)
WITH op AS (SELECT customer_id, SUM(invoice_amount) bal FROM ar_ledger
            WHERE invoice_date<='2025-06-30' AND (settlement_date IS NULL OR settlement_date>'2025-06-30') GROUP BY customer_id)
SELECT COUNT(*) customers_over_limit, ROUND(SUM(op.bal)) balance_of_those
FROM op JOIN customers c USING(customer_id) WHERE c.channel='Wholesale' AND op.bal>c.credit_limit;

-- ---------------------------------------------------------------
-- PHASE 2: DIAGNOSE THE MARGIN
-- ---------------------------------------------------------------
CREATE TEMP VIEW v_lines AS
SELECT l.*, o.customer_id, o.order_date, o.channel, p.product_line, p.list_price, p.unit_cost,
       CASE WHEN CAST(substr(o.order_date,6,2) AS INT)>=7 THEN CAST(substr(o.order_date,1,4) AS INT)+1
            ELSE CAST(substr(o.order_date,1,4) AS INT) END AS fy
FROM sales_lines l JOIN sales_orders o USING(order_id) JOIN products p USING(sku);

-- Q2.1 Total, then by channel: gross margin FY2024 vs FY2025
SELECT fy, ROUND(SUM(line_revenue)) revenue, ROUND(1-SUM(cogs)/SUM(line_revenue),4) gm FROM v_lines GROUP BY fy;
SELECT fy, channel, ROUND(SUM(line_revenue)) revenue, ROUND(1-SUM(cogs)/SUM(line_revenue),4) gm FROM v_lines GROUP BY fy, channel;
-- Rules out: channel mix. Both channels fell by the same 1.7 pts.

-- Q2.2 By product line: revenue share and margin
SELECT fy, product_line, ROUND(SUM(line_revenue)) revenue,
       ROUND(SUM(line_revenue)*1.0/SUM(SUM(line_revenue)) OVER (PARTITION BY fy),4) rev_share,
       ROUND(1-SUM(cogs)/SUM(line_revenue),4) gm
FROM v_lines GROUP BY fy, product_line ORDER BY product_line, fy;
-- Rules in: Bulk Commercial share 25.0% -> 33.6%, margin flat at 19.9%. Every other line's margin is flat too.

-- Q2.3 DISCOUNTING TEST: average discount, price realisation and discount share of revenue
SELECT fy, ROUND(1-SUM(line_revenue)/SUM(units*unit_price),4) avg_discount,
       ROUND(SUM(unit_price*units)/SUM(list_price*units),4) price_vs_list
FROM v_lines GROUP BY fy;
SELECT fy, channel, ROUND(1-SUM(line_revenue)/SUM(units*unit_price),4) avg_discount FROM v_lines GROUP BY fy, channel;
-- Rules out: discounting. 5.76% -> 5.84%; list price realised 100%.

-- Q2.4 Standard cost vs booked cost (is it a cost-inflation story?)
SELECT fy, ROUND(SUM(cogs)) booked_cogs, ROUND(SUM(units*unit_cost)) standard_cogs FROM v_lines GROUP BY fy;
-- Rules out: input-cost inflation. Booked cost is within 0.9% of standard in both years.

-- ---------------------------------------------------------------
-- PHASE 3: FOLLOW THE CASH
-- ---------------------------------------------------------------

-- Q3.1 THE CAUSE: payment terms on wholesale invoices by quarter. Changed 30 -> 60 days on 1 Jan 2024.
SELECT strftime('%Y',a.invoice_date)||'Q'||((CAST(strftime('%m',a.invoice_date) AS INT)+2)/3) q,
       a.payment_terms, COUNT(*) invoices,
       ROUND(AVG(julianday(a.settlement_date)-julianday(a.invoice_date)),1) avg_days_to_pay,
       ROUND(AVG(julianday(a.settlement_date)-julianday(a.due_date)),1) avg_days_past_due
FROM ar_ledger a JOIN customers c USING(customer_id)
WHERE c.channel='Wholesale' GROUP BY q, a.payment_terms ORDER BY q;

-- Q3.2 Days to pay by channel and FY
SELECT CASE WHEN CAST(substr(a.invoice_date,6,2) AS INT)>=7 THEN CAST(substr(a.invoice_date,1,4) AS INT)+1
            ELSE CAST(substr(a.invoice_date,1,4) AS INT) END fy, c.channel,
       ROUND(AVG(julianday(a.settlement_date)-julianday(a.invoice_date)),1) avg_days_to_pay,
       COUNT(*) invoices
FROM ar_ledger a JOIN customers c USING(customer_id) WHERE a.settlement_date IS NOT NULL GROUP BY fy, c.channel;

-- Q3.3 DEBTORS AT YEAR-END (invoice dated on/before year-end and not settled by year-end)
SELECT '2024-06-30' ye, c.channel, ROUND(SUM(a.invoice_amount)) open_debtors FROM ar_ledger a JOIN customers c USING(customer_id)
WHERE a.invoice_date<='2024-06-30' AND (a.settlement_date IS NULL OR a.settlement_date>'2024-06-30') GROUP BY c.channel
UNION ALL
SELECT '2025-06-30', c.channel, ROUND(SUM(a.invoice_amount)) FROM ar_ledger a JOIN customers c USING(customer_id)
WHERE a.invoice_date<='2025-06-30' AND (a.settlement_date IS NULL OR a.settlement_date>'2025-06-30') GROUP BY c.channel;

-- Q3.4 Debtors overdue at 30 Jun 2025 (past due date)
SELECT ROUND(SUM(invoice_amount)) overdue FROM ar_ledger
WHERE invoice_date<='2025-06-30' AND (settlement_date IS NULL OR settlement_date>'2025-06-30') AND due_date<'2025-06-30';

-- Q3.5 COSTS OF SELLING THAT NEVER REACH COGS (FY2025) - by cost centre
-- Sales team CC-400 (wholesale) / CC-410 (subscription); distribution CC-320; warehousing CC-300/310; trade spend 6300; listing fees file
SELECT cost_centre, account_code, ROUND(SUM(debit-credit)) amt FROM gl_transactions
WHERE period>='2024-07' AND (cost_centre IN ('CC-400','CC-410','CC-320','CC-300','CC-310')
      OR account_code IN (6300,6310)) GROUP BY cost_centre, account_code ORDER BY cost_centre, account_code;
SELECT ROUND(SUM(fee)) listing_fees_fy25 FROM listing_fees WHERE period>='2024-07';
SELECT channel, COUNT(*) visits FROM rep_visits r JOIN customers USING(customer_id) WHERE visit_date>='2024-07-01' GROUP BY channel;

-- ---------------------------------------------------------------
-- PHASE 4: THE VENTURE CASE (channel x product-line contribution is built in the notebook and
-- model from Q2/Q3 pools; per-channel orders and units used as allocation drivers below)
-- ---------------------------------------------------------------

-- Q4.1 Allocation drivers FY2025: orders and units by channel
SELECT channel, COUNT(DISTINCT order_id) orders, SUM(units) units, ROUND(SUM(line_revenue)) revenue, ROUND(SUM(line_revenue-cogs)) gross_margin
FROM v_lines WHERE fy=2025 GROUP BY channel;

-- Q4.2 Bulk Commercial concentration: top customer share
SELECT customer_id, ROUND(SUM(line_revenue)) bulk_rev FROM v_lines WHERE fy=2025 AND product_line='Bulk Commercial'
GROUP BY customer_id ORDER BY bulk_rev DESC LIMIT 5;

-- Q4.3 Subscription unit economics: revenue per account and order cadence
SELECT COUNT(DISTINCT o.customer_id) accounts, COUNT(*)/COUNT(DISTINCT o.customer_id)/2.0 orders_per_account_per_yr
FROM sales_orders o WHERE o.channel='Subscription';
SELECT ROUND(SUM(line_revenue)/COUNT(DISTINCT customer_id)) rev_per_account FROM v_lines WHERE fy=2025 AND channel='Subscription';
-- Onboarding run-rate (all channels in customers table)
SELECT channel, substr(onboarded_date,1,4) yr, COUNT(*) n FROM customers GROUP BY channel, yr ORDER BY channel, yr;

-- Q3.6 Trade promotions (added once trade_promotions.csv was supplied)
-- a) FY2025 promo cost by mechanic (fy = year of start_date, 1 Jul to 30 Jun). Total R5,733,763; all 640 rows are wholesale customers
SELECT mechanic, COUNT(*) promos, ROUND(SUM(cost)) cost
FROM trade_promotions WHERE start_date >= '2024-07-01' AND start_date < '2025-07-01'
GROUP BY mechanic ORDER BY cost DESC;
-- b) Integrity: every promo joins to a customer and a SKU; channel is Wholesale for all
SELECT c.channel, COUNT(*) n, SUM(p.sku IS NULL) orphan_sku
FROM trade_promotions t JOIN customers c USING(customer_id) LEFT JOIN products p USING(sku) GROUP BY c.channel;
-- c) Promo file vs GL 6300 (trade and marketing): file R5.73m vs GL R4.68m, gap R1.06m. Data-quality finding, unexplained
SELECT ROUND(SUM(debit-credit)) gl_6300 FROM gl_transactions
WHERE account_code='6300' AND transaction_date >= '2024-07-01' AND transaction_date < '2025-07-01';
-- d) FY2025 promo cost by product line: Single Origin takes R2.9m of R5.7m (51%) on 17% of wholesale revenue
SELECT p.product_line, ROUND(SUM(t.cost)) promo_cost
FROM trade_promotions t JOIN products p USING(sku)
WHERE t.start_date >= '2024-07-01' AND t.start_date < '2025-07-01' GROUP BY p.product_line ORDER BY promo_cost DESC;
