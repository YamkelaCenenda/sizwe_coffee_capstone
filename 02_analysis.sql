-- SIZWE COFFEE | FINAL DATA ANALYTICS CAPSTONE
-- Reporting period: 1 July 2023 to 30 June 2025
-- Source: 03_analysis.ipynb
-- Databricks SQL; select the catalog and schema containing the sizwe_* tables.
-- Execute statements in order. Historical benchmarks and model assumptions are retained as in the notebook.
-- Notebook language directives removed; SQL logic preserved.

-- ========================================================================
-- PHASE 1
-- ========================================================================

-- Notebook cell 4
-- PHASE 1: DATA PROFILING
-- Section 2.2: Core Table Row Counts

SELECT 'sizwe_sales_orders' AS table_name,
       COUNT(*) AS row_count
FROM sizwe_sales_orders

UNION ALL

SELECT 'sizwe_sales_lines', COUNT(*)
FROM sizwe_sales_lines

UNION ALL

SELECT 'sizwe_products', COUNT(*)
FROM sizwe_products

UNION ALL

SELECT 'sizwe_customers', COUNT(*)
FROM sizwe_customers

UNION ALL

SELECT 'sizwe_reps', COUNT(*)
FROM sizwe_reps

UNION ALL

SELECT 'sizwe_rep_visits', COUNT(*)
FROM sizwe_rep_visits

UNION ALL

SELECT 'sizwe_ar_ledger_clean', COUNT(*)
FROM sizwe_ar_ledger_clean

UNION ALL

SELECT 'sizwe_listing_fees', COUNT(*)
FROM sizwe_listing_fees

UNION ALL

SELECT 'sizwe_trade_promotions', COUNT(*)
FROM sizwe_trade_promotions

UNION ALL

SELECT 'sizwe_gl_transactions', COUNT(*)
FROM sizwe_gl_transactions

UNION ALL

SELECT 'sizwe_chart_of_accounts', COUNT(*)
FROM sizwe_chart_of_accounts

UNION ALL

SELECT 'sizwe_cost_centres', COUNT(*)
FROM sizwe_cost_centres

UNION ALL

SELECT 'sizwe_stock_on_hand', COUNT(*)
FROM sizwe_stock_on_hand

ORDER BY table_name;

-- Notebook cell 7
-- PHASE 1: DATA PROFILING
-- Section 2.3: GL Date Range Validation

SELECT
    COUNT(*) AS total_transactions,
    MIN(transaction_date) AS earliest_date,
    MAX(transaction_date) AS latest_date,
    SUM(
        CASE
            WHEN transaction_date IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_transaction_dates
FROM sizwe_gl_transactions;

-- Notebook cell 9
-- PHASE 1: DATA PROFILING
-- Section 2.3.2: Sales and Receivables Date Ranges

SELECT
    'Sales Orders' AS dataset,
    COUNT(*) AS total_records,
    MIN(order_date) AS earliest_date,
    MAX(order_date) AS latest_date,
    COUNT(*) - COUNT(order_date) AS missing_dates
FROM sizwe_sales_orders

UNION ALL

SELECT
    'Accounts Receivable' AS dataset,
    COUNT(*) AS total_records,
    MIN(invoice_date) AS earliest_date,
    MAX(invoice_date) AS latest_date,
    COUNT(*) - COUNT(invoice_date) AS missing_dates
FROM sizwe_ar_ledger_clean;

-- Notebook cell 11
-- PHASE 1: DATA PROFILING
-- Section 2.3.3: Commercial Activity Date Ranges

SELECT
    'Rep Visits' AS dataset,
    COUNT(*) AS total_records,
    MIN(visit_date) AS earliest_date,
    MAX(visit_date) AS latest_date,
    COUNT(*) - COUNT(visit_date) AS missing_dates
FROM sizwe_rep_visits

UNION ALL

SELECT
    'Listing Fees',
    COUNT(*),
    MIN(period),
    MAX(period),
    COUNT(*) - COUNT(period)
FROM sizwe_listing_fees

UNION ALL

SELECT
    'Trade Promotions',
    COUNT(*),
    MIN(start_date),
    MAX(end_date),
    SUM(
        CASE
            WHEN start_date IS NULL
              OR end_date IS NULL
            THEN 1
            ELSE 0
        END
    )
FROM sizwe_trade_promotions

ORDER BY dataset;

-- Notebook cell 13
-- PHASE 1: DATA PROFILING
-- Section 2.3.4: Inventory, Budget and Supplier Date Ranges

SELECT
    'Stock on Hand' AS dataset,
    COUNT(*) AS total_records,
    MIN(snapshot_date) AS earliest_date,
    MAX(snapshot_date) AS latest_date,
    COUNT(*) - COUNT(snapshot_date) AS missing_dates
FROM sizwe_stock_on_hand

UNION ALL

SELECT
    'Budget',
    COUNT(*),
    MIN(period),
    MAX(period),
    COUNT(*) - COUNT(period)
FROM sizwe_budget_clean

UNION ALL

SELECT
    'AP Invoices',
    COUNT(*),
    MIN(invoice_date),
    MAX(invoice_date),
    COUNT(*) - COUNT(invoice_date)
FROM sizwe_ap_invoices

UNION ALL

SELECT
    'AP Payments',
    COUNT(*),
    MIN(payment_date),
    MAX(payment_date),
    COUNT(*) - COUNT(payment_date)
FROM sizwe_ap_payments

ORDER BY dataset;

-- Notebook cell 16
-- PHASE 1: DATA PROFILING
-- Section 2.4.1: Accounts Receivable Missing Values

SELECT
    COUNT(*) AS total_invoices,

    COUNT(*) - COUNT(invoice_no)
        AS missing_invoice_numbers,

    COUNT(*) - COUNT(customer_id)
        AS missing_customer_ids,

    COUNT(*) - COUNT(invoice_amount)
        AS missing_invoice_amounts,

    COUNT(*) - COUNT(due_date)
        AS missing_due_dates,

    COUNT(*) - COUNT(settlement_date)
        AS missing_settlement_dates,

    COUNT(*) - COUNT(amount_settled)
        AS missing_settlement_amounts

FROM sizwe_ar_ledger_clean;

-- Notebook cell 17
-- PHASE 1: DATA PROFILING
-- Section 2.4.1: Settlement Date Investigation

SELECT
    COUNT(*) AS invoices_without_settlement_date,

    SUM(
        CASE
            WHEN amount_settled = 0 THEN 1
            ELSE 0
        END
    ) AS zero_settlement_amount,

    SUM(
        CASE
            WHEN amount_settled > 0
             AND amount_settled < invoice_amount
            THEN 1
            ELSE 0
        END
    ) AS partially_settled,

    SUM(
        CASE
            WHEN amount_settled >= invoice_amount
            THEN 1
            ELSE 0
        END
    ) AS fully_settled_without_date

FROM sizwe_ar_ledger_clean

WHERE settlement_date IS NULL;

-- Notebook cell 19
-- PHASE 1: DATA PROFILING
-- Section 2.4.2: Sales Missing Value Profiling

SELECT
    'Sales Orders' AS dataset,
    COUNT(*) AS total_records,

    COUNT(*) - COUNT(order_id)
        AS missing_primary_keys,

    COUNT(*) - COUNT(customer_id)
        AS missing_customer_ids,

    COUNT(*) - COUNT(rep_id)
        AS missing_rep_ids,

    COUNT(*) - COUNT(channel)
        AS missing_channels,

    COUNT(*) - COUNT(order_date)
        AS missing_dates,

    CAST(NULL AS BIGINT)
        AS missing_skus,

    CAST(NULL AS BIGINT)
        AS missing_units,

    CAST(NULL AS BIGINT)
        AS missing_revenue,

    CAST(NULL AS BIGINT)
        AS missing_cogs

FROM sizwe_sales_orders

UNION ALL

SELECT
    'Sales Lines',
    COUNT(*),

    COUNT(*) - COUNT(order_id),

    CAST(NULL AS BIGINT),

    CAST(NULL AS BIGINT),

    CAST(NULL AS BIGINT),

    CAST(NULL AS BIGINT),

    COUNT(*) - COUNT(sku),

    COUNT(*) - COUNT(units),

    COUNT(*) - COUNT(line_revenue),

    COUNT(*) - COUNT(cogs)

FROM sizwe_sales_lines;

-- Notebook cell 21
-- PHASE 1: DATA PROFILING
-- Section 2.4.3: Supplier Missing Value Profiling

SELECT
    'AP Invoices' AS dataset,
    COUNT(*) AS total_records,

    COUNT(*) - COUNT(invoice_no)
        AS missing_invoice_numbers,

    COUNT(*) - COUNT(vendor_id)
        AS missing_vendor_ids,

    COUNT(*) - COUNT(invoice_date)
        AS missing_invoice_dates,

    COUNT(*) - COUNT(amount)
        AS missing_amounts,

    COUNT(*) - COUNT(note)
        AS missing_notes

FROM sizwe_ap_invoices

UNION ALL

SELECT
    'AP Payments',
    COUNT(*),

    COUNT(*) - COUNT(invoice_no),

    COUNT(*) - COUNT(vendor_id),

    COUNT(*) - COUNT(payment_date),

    COUNT(*) - COUNT(amount),

    CAST(NULL AS BIGINT)

FROM sizwe_ap_payments;

-- Notebook cell 23
-- PHASE 1: DATA PROFILING
-- Section 2.4.4: General Ledger Schema Verification

DESCRIBE TABLE sizwe_gl_transactions;

-- Notebook cell 24
-- PHASE 1: DATA PROFILING
-- Section 2.4.4: General Ledger Missing Values

SELECT
    COUNT(*) AS total_transactions,

    COUNT(*) - COUNT(transaction_id)
        AS missing_transaction_ids,

    COUNT(*) - COUNT(transaction_date)
        AS missing_transaction_dates,

    COUNT(*) - COUNT(period)
        AS missing_periods,

    COUNT(*) - COUNT(account_code)
        AS missing_account_codes,

    COUNT(*) - COUNT(cost_centre)
        AS missing_cost_centres,

    COUNT(*) - COUNT(description)
        AS missing_descriptions,

    COUNT(*) - COUNT(debit)
        AS missing_debits,

    COUNT(*) - COUNT(credit)
        AS missing_credits,

    COUNT(*) - COUNT(journal_ref)
        AS missing_journal_references,

    COUNT(*) - COUNT(source_module)
        AS missing_source_modules

FROM sizwe_gl_transactions;

-- Notebook cell 26
-- PHASE 1: DATA PROFILING
-- Section 2.4.5: Remaining Dataset Schema Review

DESCRIBE TABLE sizwe_products;
DESCRIBE TABLE sizwe_customers;
DESCRIBE TABLE sizwe_reps;
DESCRIBE TABLE sizwe_rep_visits;
DESCRIBE TABLE sizwe_listing_fees;
DESCRIBE TABLE sizwe_trade_promotions;
DESCRIBE TABLE sizwe_chart_of_accounts;
DESCRIBE TABLE sizwe_cost_centres;
DESCRIBE TABLE sizwe_stock_on_hand;

-- Notebook cell 27
-- PHASE 1: DATA PROFILING
-- Section 2.4.5: Consolidated Missing Value Profiling
-- Remaining nine operational and reference tables

WITH completeness AS (

    SELECT
        'sizwe_products' AS dataset,
        COUNT(*) AS total_records,
        SUM(
            CASE WHEN sku IS NULL
                OR product_name IS NULL
                OR product_line IS NULL
                OR pack_size IS NULL
                OR list_price IS NULL
                OR unit_cost IS NULL
                OR is_active IS NULL
            THEN 1 ELSE 0 END
        ) AS records_with_missing_values,
        SUM(
            CAST(sku IS NULL AS INT) +
            CAST(product_name IS NULL AS INT) +
            CAST(product_line IS NULL AS INT) +
            CAST(pack_size IS NULL AS INT) +
            CAST(list_price IS NULL AS INT) +
            CAST(unit_cost IS NULL AS INT) +
            CAST(is_active IS NULL AS INT)
        ) AS total_missing_cells
    FROM sizwe_products

    UNION ALL

    SELECT
        'sizwe_customers',
        COUNT(*),
        SUM(CASE WHEN
            customer_id IS NULL OR
            trading_name IS NULL OR
            channel IS NULL OR
            segment IS NULL OR
            province IS NULL OR
            credit_limit IS NULL OR
            payment_terms IS NULL OR
            onboarded_date IS NULL OR
            rep_id IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(customer_id IS NULL AS INT) +
            CAST(trading_name IS NULL AS INT) +
            CAST(channel IS NULL AS INT) +
            CAST(segment IS NULL AS INT) +
            CAST(province IS NULL AS INT) +
            CAST(credit_limit IS NULL AS INT) +
            CAST(payment_terms IS NULL AS INT) +
            CAST(onboarded_date IS NULL AS INT) +
            CAST(rep_id IS NULL AS INT)
        )
    FROM sizwe_customers

    UNION ALL

    SELECT
        'sizwe_reps',
        COUNT(*),
        SUM(CASE WHEN
            rep_id IS NULL OR
            rep_name IS NULL OR
            territory IS NULL OR
            hire_date IS NULL OR
            target_monthly IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(rep_id IS NULL AS INT) +
            CAST(rep_name IS NULL AS INT) +
            CAST(territory IS NULL AS INT) +
            CAST(hire_date IS NULL AS INT) +
            CAST(target_monthly IS NULL AS INT)
        )
    FROM sizwe_reps

    UNION ALL

    SELECT
        'sizwe_rep_visits',
        COUNT(*),
        SUM(CASE WHEN
            visit_id IS NULL OR
            rep_id IS NULL OR
            customer_id IS NULL OR
            visit_date IS NULL OR
            outcome IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(visit_id IS NULL AS INT) +
            CAST(rep_id IS NULL AS INT) +
            CAST(customer_id IS NULL AS INT) +
            CAST(visit_date IS NULL AS INT) +
            CAST(outcome IS NULL AS INT)
        )
    FROM sizwe_rep_visits

    UNION ALL

    SELECT
        'sizwe_listing_fees',
        COUNT(*),
        SUM(CASE WHEN
            customer_id IS NULL OR
            sku IS NULL OR
            period IS NULL OR
            fee IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(customer_id IS NULL AS INT) +
            CAST(sku IS NULL AS INT) +
            CAST(period IS NULL AS INT) +
            CAST(fee IS NULL AS INT)
        )
    FROM sizwe_listing_fees

    UNION ALL

    SELECT
        'sizwe_trade_promotions',
        COUNT(*),
        SUM(CASE WHEN
            promo_id IS NULL OR
            customer_id IS NULL OR
            sku IS NULL OR
            start_date IS NULL OR
            end_date IS NULL OR
            mechanic IS NULL OR
            cost IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(promo_id IS NULL AS INT) +
            CAST(customer_id IS NULL AS INT) +
            CAST(sku IS NULL AS INT) +
            CAST(start_date IS NULL AS INT) +
            CAST(end_date IS NULL AS INT) +
            CAST(mechanic IS NULL AS INT) +
            CAST(cost IS NULL AS INT)
        )
    FROM sizwe_trade_promotions

    UNION ALL

    SELECT
        'sizwe_chart_of_accounts',
        COUNT(*),
        SUM(CASE WHEN
            account_code IS NULL OR
            account_name IS NULL OR
            account_type IS NULL OR
            reporting_line IS NULL OR
            is_active IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(account_code IS NULL AS INT) +
            CAST(account_name IS NULL AS INT) +
            CAST(account_type IS NULL AS INT) +
            CAST(reporting_line IS NULL AS INT) +
            CAST(is_active IS NULL AS INT)
        )
    FROM sizwe_chart_of_accounts

    UNION ALL

    SELECT
        'sizwe_cost_centres',
        COUNT(*),
        SUM(CASE WHEN
            cost_centre IS NULL OR
            description IS NULL OR
            `function` IS NULL OR
            headcount IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(cost_centre IS NULL AS INT) +
            CAST(description IS NULL AS INT) +
            CAST(`function` IS NULL AS INT) +
            CAST(headcount IS NULL AS INT)
        )
    FROM sizwe_cost_centres

    UNION ALL

    SELECT
        'sizwe_stock_on_hand',
        COUNT(*),
        SUM(CASE WHEN
            snapshot_date IS NULL OR
            sku IS NULL OR
            site IS NULL OR
            quantity IS NULL OR
            value IS NULL
            THEN 1 ELSE 0 END),
        SUM(
            CAST(snapshot_date IS NULL AS INT) +
            CAST(sku IS NULL AS INT) +
            CAST(site IS NULL AS INT) +
            CAST(quantity IS NULL AS INT) +
            CAST(value IS NULL AS INT)
        )
    FROM sizwe_stock_on_hand
)

SELECT
    dataset,
    total_records,
    records_with_missing_values,
    total_missing_cells,
    ROUND(
        100.0 * records_with_missing_values /
        NULLIF(total_records, 0), 2
    ) AS pct_records_affected
FROM completeness
ORDER BY dataset;

-- Notebook cell 31
-- PHASE 1: KEY VALIDATION
-- Section 3.1: Sales Orders Primary Key

SELECT
    COUNT(*) AS total_records,

    COUNT(DISTINCT order_id)
        AS distinct_order_ids,

    SUM(
        CASE WHEN order_id IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_order_ids,

    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_or_null_key_count

FROM sizwe_sales_orders;

-- Notebook cell 33
-- PHASE 1: KEY VALIDATION
-- Section 3.2: Sales Lines Composite Primary Key

WITH key_counts AS (
    SELECT
        order_id,
        line_no,
        COUNT(*) AS occurrences
    FROM sizwe_sales_lines
    GROUP BY order_id, line_no
)

SELECT
    (SELECT COUNT(*)
     FROM sizwe_sales_lines)
        AS total_sales_lines,

    (SELECT COUNT(*)
     FROM key_counts)
        AS distinct_composite_keys,

    (SELECT COUNT(*)
     FROM sizwe_sales_lines
     WHERE order_id IS NULL OR line_no IS NULL)
        AS missing_key_components,

    (SELECT COALESCE(SUM(occurrences - 1), 0)
     FROM key_counts
     WHERE occurrences > 1)
        AS duplicate_composite_key_rows;

-- Notebook cell 35
-- PHASE 1: KEY VALIDATION
-- Section 3.3: Consolidated Primary Key Validation
-- Single-column keys only

WITH key_validation AS (

    SELECT
        'Products' AS dataset,
        COUNT(*) AS total_records,
        COUNT(DISTINCT sku) AS distinct_keys,
        COUNT(*) - COUNT(sku) AS missing_keys
    FROM sizwe_products

    UNION ALL

    SELECT
        'Customers',
        COUNT(*),
        COUNT(DISTINCT customer_id),
        COUNT(*) - COUNT(customer_id)
    FROM sizwe_customers

    UNION ALL

    SELECT
        'Sales Representatives',
        COUNT(*),
        COUNT(DISTINCT rep_id),
        COUNT(*) - COUNT(rep_id)
    FROM sizwe_reps

    UNION ALL

    SELECT
        'Representative Visits',
        COUNT(*),
        COUNT(DISTINCT visit_id),
        COUNT(*) - COUNT(visit_id)
    FROM sizwe_rep_visits

    UNION ALL

    SELECT
        'Trade Promotions',
        COUNT(*),
        COUNT(DISTINCT promo_id),
        COUNT(*) - COUNT(promo_id)
    FROM sizwe_trade_promotions

    UNION ALL

    SELECT
        'Chart of Accounts',
        COUNT(*),
        COUNT(DISTINCT account_code),
        COUNT(*) - COUNT(account_code)
    FROM sizwe_chart_of_accounts

    UNION ALL

    SELECT
        'Cost Centres',
        COUNT(*),
        COUNT(DISTINCT cost_centre),
        COUNT(*) - COUNT(cost_centre)
    FROM sizwe_cost_centres

    UNION ALL

    SELECT
        'General Ledger',
        COUNT(*),
        COUNT(DISTINCT transaction_id),
        COUNT(*) - COUNT(transaction_id)
    FROM sizwe_gl_transactions
)

SELECT
    dataset,
    total_records,
    distinct_keys,
    missing_keys,
    total_records - distinct_keys - missing_keys
        AS duplicate_key_rows,
    CASE
        WHEN total_records = distinct_keys
         AND missing_keys = 0
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END AS validation_status

FROM key_validation
ORDER BY dataset;

-- Notebook cell 37
-- PHASE 1: KEY VALIDATION
-- Section 3.4: Composite Key Validation
-- Listing fees and stock snapshots

WITH listing_key_counts AS (
    SELECT
        customer_id,
        sku,
        period,
        COUNT(*) AS occurrences
    FROM sizwe_listing_fees
    GROUP BY customer_id, sku, period
),

stock_key_counts AS (
    SELECT
        snapshot_date,
        sku,
        site,
        COUNT(*) AS occurrences
    FROM sizwe_stock_on_hand
    GROUP BY snapshot_date, sku, site
),

key_validation AS (
    SELECT
        'Listing Fees' AS dataset,
        (SELECT COUNT(*) FROM sizwe_listing_fees)
            AS total_records,
        (SELECT COUNT(*) FROM listing_key_counts)
            AS distinct_composite_keys,
        (SELECT COUNT(*)
         FROM sizwe_listing_fees
         WHERE customer_id IS NULL
            OR sku IS NULL
            OR period IS NULL)
            AS missing_key_components,
        (SELECT COALESCE(SUM(occurrences - 1), 0)
         FROM listing_key_counts
         WHERE occurrences > 1)
            AS duplicate_key_rows

    UNION ALL

    SELECT
        'Stock on Hand',
        (SELECT COUNT(*) FROM sizwe_stock_on_hand),
        (SELECT COUNT(*) FROM stock_key_counts),
        (SELECT COUNT(*)
         FROM sizwe_stock_on_hand
         WHERE snapshot_date IS NULL
            OR sku IS NULL
            OR site IS NULL),
        (SELECT COALESCE(SUM(occurrences - 1), 0)
         FROM stock_key_counts
         WHERE occurrences > 1)
)

SELECT
    dataset,
    total_records,
    distinct_composite_keys,
    missing_key_components,
    duplicate_key_rows,
    CASE
        WHEN missing_key_components = 0
         AND duplicate_key_rows = 0
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END AS validation_status
FROM key_validation;

-- Notebook cell 39
-- PHASE 1: FOREIGN KEY VALIDATION
-- Section 3.5.1: Sales Relationship Integrity
-- Checks for unmatched foreign key references

SELECT
    'Sales Lines -> Sales Orders' AS relationship,
    COUNT(*) AS total_child_records,
    SUM(CASE WHEN o.order_id IS NULL
        THEN 1 ELSE 0 END) AS unmatched_records
FROM sizwe_sales_lines l
LEFT JOIN sizwe_sales_orders o
    ON l.order_id = o.order_id

UNION ALL

SELECT
    'Sales Lines -> Products',
    COUNT(*),
    SUM(CASE WHEN p.sku IS NULL
        THEN 1 ELSE 0 END)
FROM sizwe_sales_lines l
LEFT JOIN sizwe_products p
    ON l.sku = p.sku

UNION ALL

SELECT
    'Sales Orders -> Customers',
    COUNT(*),
    SUM(CASE WHEN c.customer_id IS NULL
        THEN 1 ELSE 0 END)
FROM sizwe_sales_orders o
LEFT JOIN sizwe_customers c
    ON o.customer_id = c.customer_id

UNION ALL

SELECT
    'Sales Orders -> Representatives',
    COUNT(*),
    SUM(CASE WHEN r.rep_id IS NULL
        THEN 1 ELSE 0 END)
FROM sizwe_sales_orders o
LEFT JOIN sizwe_reps r
    ON o.rep_id = r.rep_id;

-- Notebook cell 41
-- PHASE 1: FOREIGN KEY VALIDATION
-- Section 3.5.2: Accounts Receivable Integrity

WITH ar_customer_validation AS (
    SELECT
        COUNT(*) AS total_records,
        COUNT(c.customer_id) AS matched_records
    FROM sizwe_ar_ledger_clean a
    LEFT JOIN sizwe_customers c
        ON a.customer_id = c.customer_id
),

ar_invoice_validation AS (
    SELECT
        COUNT(*) AS total_records,
        COUNT(o.order_id) AS matched_records
    FROM sizwe_ar_ledger_clean a
    LEFT JOIN sizwe_sales_orders o
        ON a.invoice_no = o.order_id
),

ar_key_validation AS (
    SELECT
        COUNT(*) AS total_records,
        COUNT(DISTINCT invoice_no) AS distinct_keys,
        SUM(CASE WHEN invoice_no IS NULL
            THEN 1 ELSE 0 END) AS missing_keys
    FROM sizwe_ar_ledger_clean
)

SELECT
    'AR Ledger -> Customers' AS validation,
    total_records,
    matched_records,
    total_records - matched_records AS unmatched_records,
    CASE
        WHEN total_records = matched_records
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END AS validation_status
FROM ar_customer_validation

UNION ALL

SELECT
    'AR Invoice -> Sales Order',
    total_records,
    matched_records,
    total_records - matched_records,
    CASE
        WHEN total_records = matched_records
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END
FROM ar_invoice_validation

UNION ALL

SELECT
    'AR Invoice Number Uniqueness',
    total_records,
    distinct_keys,
    total_records - distinct_keys,
    CASE
        WHEN total_records = distinct_keys
         AND missing_keys = 0
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END
FROM ar_key_validation;

-- Notebook cell 42
-- Section 3.5.2: Investigate AR-to-Order Mapping
-- Compare identifier formats and examples

SELECT
    'AR Invoice Numbers' AS source,
    CAST(invoice_no AS STRING) AS identifier
FROM sizwe_ar_ledger_clean
WHERE invoice_no IS NOT NULL
LIMIT 5;

-- Notebook cell 43
-- Investigate identifier examples for AR-to-order mapping.
SELECT
    'Sales Order IDs' AS source,
    CAST(order_id AS STRING) AS identifier
FROM sizwe_sales_orders
WHERE order_id IS NOT NULL
LIMIT 5;

-- Notebook cell 44
-- Section 3.5.2: Investigate Invoice-to-Order Mapping
-- Test the proposed numeric identifier offset

WITH ar_identifiers AS (
    SELECT
        invoice_no,
        customer_id,
        TRY_CAST(
            REGEXP_EXTRACT(invoice_no, '^INV-([0-9]+)$', 1)
            AS BIGINT
        ) AS invoice_number
    FROM sizwe_ar_ledger_clean
),

order_identifiers AS (
    SELECT
        order_id,
        customer_id,
        TRY_CAST(
            REGEXP_EXTRACT(order_id, '^SO-([0-9]+)$', 1)
            AS BIGINT
        ) AS order_number
    FROM sizwe_sales_orders
)

SELECT
    COUNT(*) AS total_ar_records,

    SUM(CASE
        WHEN a.invoice_number IS NULL
        THEN 1 ELSE 0
    END) AS invalid_invoice_formats,

    SUM(CASE
        WHEN o.order_id IS NOT NULL
        THEN 1 ELSE 0
    END) AS matched_by_numeric_offset,

    SUM(CASE
        WHEN o.order_id IS NULL
        THEN 1 ELSE 0
    END) AS unmatched_records,

    SUM(CASE
        WHEN o.order_id IS NOT NULL
         AND a.customer_id = o.customer_id
        THEN 1 ELSE 0
    END) AS matched_customer_ids,

    SUM(CASE
        WHEN o.order_id IS NOT NULL
         AND NOT (a.customer_id <=> o.customer_id)
        THEN 1 ELSE 0
    END) AS customer_mismatches

FROM ar_identifiers a

LEFT JOIN order_identifiers o
    ON a.invoice_number = o.order_number + 100000;

-- Notebook cell 45
-- Section 3.5.2: Investigate AR-to-Order
-- Date alignment of inferred identifier matches

WITH ar_identifiers AS (
    SELECT
        invoice_no,
        customer_id,
        invoice_date,
        TRY_CAST(
            REGEXP_EXTRACT(invoice_no, '^INV-([0-9]+)$', 1)
            AS BIGINT
        ) AS invoice_number
    FROM sizwe_ar_ledger_clean
),

order_identifiers AS (
    SELECT
        order_id,
        customer_id,
        order_date,
        TRY_CAST(
            REGEXP_EXTRACT(order_id, '^SO-([0-9]+)$', 1)
            AS BIGINT
        ) AS order_number
    FROM sizwe_sales_orders
)

SELECT
    COUNT(*) AS total_matched_identifiers,

    SUM(CASE
        WHEN a.invoice_date = o.order_date
        THEN 1 ELSE 0
    END) AS matching_dates,

    SUM(CASE
        WHEN a.invoice_date <> o.order_date
        THEN 1 ELSE 0
    END) AS different_dates,

    SUM(CASE
        WHEN a.customer_id = o.customer_id
         AND a.invoice_date = o.order_date
        THEN 1 ELSE 0
    END) AS matching_customer_and_date

FROM ar_identifiers a

INNER JOIN order_identifiers o
    ON a.invoice_number = o.order_number + 100000;

-- Notebook cell 47
-- PHASE 1: FOREIGN KEY VALIDATION
-- Section 3.5.3: Commercial Relationships

WITH relationship_checks AS (

    -- Customer -> Sales Representative
    SELECT
        'Customers -> Representatives' AS relationship,
        COUNT(*) AS total_child_records,
        SUM(CASE WHEN r.rep_id IS NULL
            THEN 1 ELSE 0 END) AS unmatched_records
    FROM sizwe_customers c
    LEFT JOIN sizwe_reps r
        ON c.rep_id = r.rep_id

    UNION ALL

    -- Rep Visits -> Representatives
    SELECT
        'Rep Visits -> Representatives',
        COUNT(*),
        SUM(CASE WHEN r.rep_id IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_rep_visits v
    LEFT JOIN sizwe_reps r
        ON v.rep_id = r.rep_id

    UNION ALL

    -- Rep Visits -> Customers
    SELECT
        'Rep Visits -> Customers',
        COUNT(*),
        SUM(CASE WHEN c.customer_id IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_rep_visits v
    LEFT JOIN sizwe_customers c
        ON v.customer_id = c.customer_id

    UNION ALL

    -- Trade Promotions -> Customers
    SELECT
        'Trade Promotions -> Customers',
        COUNT(*),
        SUM(CASE WHEN c.customer_id IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_trade_promotions p
    LEFT JOIN sizwe_customers c
        ON p.customer_id = c.customer_id

    UNION ALL

    -- Trade Promotions -> Products
    SELECT
        'Trade Promotions -> Products',
        COUNT(*),
        SUM(CASE WHEN pr.sku IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_trade_promotions p
    LEFT JOIN sizwe_products pr
        ON p.sku = pr.sku

    UNION ALL

    -- Listing Fees -> Customers
    SELECT
        'Listing Fees -> Customers',
        COUNT(*),
        SUM(CASE WHEN c.customer_id IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_listing_fees f
    LEFT JOIN sizwe_customers c
        ON f.customer_id = c.customer_id

    UNION ALL

    -- Listing Fees -> Products
    SELECT
        'Listing Fees -> Products',
        COUNT(*),
        SUM(CASE WHEN pr.sku IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_listing_fees f
    LEFT JOIN sizwe_products pr
        ON f.sku = pr.sku

    UNION ALL

    -- Stock on Hand -> Products
    SELECT
        'Stock on Hand -> Products',
        COUNT(*),
        SUM(CASE WHEN pr.sku IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_stock_on_hand s
    LEFT JOIN sizwe_products pr
        ON s.sku = pr.sku
)

SELECT
    relationship,
    total_child_records,
    unmatched_records,
    CASE
        WHEN unmatched_records = 0
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END AS validation_status
FROM relationship_checks
ORDER BY relationship;

-- Notebook cell 49
-- PHASE 1: FOREIGN KEY VALIDATION
-- Section 3.5.4: Financial Relationship Integrity

WITH relationship_checks AS (

    -- General Ledger -> Chart of Accounts
    SELECT
        'GL -> Chart of Accounts' AS relationship,
        COUNT(*) AS total_child_records,
        SUM(CASE WHEN a.account_code IS NULL
            THEN 1 ELSE 0 END) AS unmatched_records
    FROM sizwe_gl_transactions g
    LEFT JOIN sizwe_chart_of_accounts a
        ON g.account_code = a.account_code

    UNION ALL

    -- General Ledger -> Cost Centres
    SELECT
        'GL -> Cost Centres',
        COUNT(*),
        SUM(CASE WHEN c.cost_centre IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_gl_transactions g
    LEFT JOIN sizwe_cost_centres c
        ON g.cost_centre = c.cost_centre

    UNION ALL

    -- AP Payments -> AP Invoices
    -- Composite reference: vendor_id + invoice_no
    SELECT
        'AP Payments -> AP Invoices',
        COUNT(*),
        SUM(CASE WHEN i.invoice_no IS NULL
            THEN 1 ELSE 0 END)
    FROM sizwe_ap_payments p
    LEFT JOIN (
        SELECT DISTINCT vendor_id, invoice_no
        FROM sizwe_ap_invoices
    ) i
        ON p.vendor_id = i.vendor_id
       AND p.invoice_no = i.invoice_no
)

SELECT
    relationship,
    total_child_records,
    unmatched_records,
    CASE
        WHEN unmatched_records = 0
        THEN 'PASS'
        ELSE 'REQUIRES INVESTIGATION'
    END AS validation_status
FROM relationship_checks
ORDER BY relationship;

-- Notebook cell 50
-- Section 3.5.4: Investigate Unmatched AP Payments
-- Check whether unmatched invoice numbers exist
-- under a different vendor

WITH unmatched_payments AS (
    SELECT
        p.vendor_id,
        p.invoice_no,
        p.payment_date,
        p.amount
    FROM sizwe_ap_payments p
    LEFT ANTI JOIN (
        SELECT DISTINCT vendor_id, invoice_no
        FROM sizwe_ap_invoices
    ) i
        ON p.vendor_id = i.vendor_id
       AND p.invoice_no = i.invoice_no
)

SELECT
    COUNT(*) AS unmatched_payment_records,

    COUNT(DISTINCT p.invoice_no)
        AS distinct_unmatched_invoice_numbers,

    SUM(CASE
        WHEN i.invoice_no IS NOT NULL
        THEN 1 ELSE 0
    END) AS invoice_numbers_found_under_other_vendors,

    SUM(CASE
        WHEN i.invoice_no IS NULL
        THEN 1 ELSE 0
    END) AS invoice_numbers_not_found,

    ROUND(SUM(p.amount), 2)
        AS total_unmatched_payment_amount

FROM unmatched_payments p

LEFT JOIN (
    SELECT DISTINCT invoice_no
    FROM sizwe_ap_invoices
) i
    ON p.invoice_no = i.invoice_no;

-- Notebook cell 57
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.5: Listing Fee Date Coverage
-- Financial reporting period: Jul 2023 - Jun 2025

WITH reporting_months AS (
    SELECT
        EXPLODE(
            SEQUENCE(
                DATE '2023-07-01',
                DATE '2025-06-01',
                INTERVAL 1 MONTH
            )
        ) AS reporting_month
),

monthly_listing_fees AS (
    SELECT
        DATE_TRUNC('MONTH', period)
            AS reporting_month,
        COUNT(*) AS listing_fee_records,
        ROUND(SUM(fee), 2) AS total_listing_fees
    FROM sizwe_listing_fees
    GROUP BY DATE_TRUNC('MONTH', period)
)

SELECT
    DATE_FORMAT(m.reporting_month, 'yyyy-MM')
        AS reporting_month,

    COALESCE(f.listing_fee_records, 0)
        AS listing_fee_records,

    COALESCE(f.total_listing_fees, 0)
        AS total_listing_fees,

    CASE
        WHEN f.reporting_month IS NULL
        THEN 'NO RECORDS'
        ELSE 'RECORDS AVAILABLE'
    END AS coverage_status

FROM reporting_months m

LEFT JOIN monthly_listing_fees f
    ON m.reporting_month = f.reporting_month

ORDER BY m.reporting_month;

-- Notebook cell 59
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.6: Revenue Reconstruction
-- Compare recorded revenue with units x list price

WITH revenue_validation AS (
    SELECT
        CASE
            WHEN o.order_date >= DATE '2023-07-01'
             AND o.order_date < DATE '2024-07-01'
                THEN 'FY2024'
            WHEN o.order_date >= DATE '2024-07-01'
             AND o.order_date < DATE '2025-07-01'
                THEN 'FY2025'
        END AS financial_year,

        l.line_revenue AS recorded_revenue,

        l.units * p.list_price
            AS reconstructed_revenue

    FROM sizwe_sales_lines l

    INNER JOIN sizwe_sales_orders o
        ON l.order_id = o.order_id

    INNER JOIN sizwe_products p
        ON l.sku = p.sku

    WHERE o.order_date >= DATE '2023-07-01'
      AND o.order_date < DATE '2025-07-01'
)

SELECT
    financial_year,

    COUNT(*) AS sales_lines,

    ROUND(SUM(recorded_revenue), 2)
        AS total_recorded_revenue,

    ROUND(SUM(reconstructed_revenue), 2)
        AS total_reconstructed_revenue,

    ROUND(
        SUM(recorded_revenue)
        - SUM(reconstructed_revenue), 2
    ) AS revenue_difference,

    ROUND(
        100.0 * (
            SUM(recorded_revenue)
            - SUM(reconstructed_revenue)
        ) / NULLIF(SUM(reconstructed_revenue), 0),
        2
    ) AS difference_percentage

FROM revenue_validation

GROUP BY financial_year
ORDER BY financial_year;

-- Notebook cell 60
-- Section 4.6: Investigate Revenue Differences
-- Compare realised unit prices with list prices

WITH pricing_analysis AS (
    SELECT
        l.units,
        l.line_revenue,
        p.list_price,

        CASE
            WHEN l.units > 0
            THEN l.line_revenue / l.units
        END AS realised_unit_price

    FROM sizwe_sales_lines l
    INNER JOIN sizwe_products p
        ON l.sku = p.sku
)

SELECT
    COUNT(*) AS total_sales_lines,

    SUM(CASE
        WHEN units <= 0 OR units IS NULL
        THEN 1 ELSE 0
    END) AS invalid_unit_quantities,

    SUM(CASE
        WHEN realised_unit_price < list_price - 0.01
        THEN 1 ELSE 0
    END) AS below_list_price_lines,

    SUM(CASE
        WHEN ABS(realised_unit_price - list_price) <= 0.01
        THEN 1 ELSE 0
    END) AS at_list_price_lines,

    SUM(CASE
        WHEN realised_unit_price > list_price + 0.01
        THEN 1 ELSE 0
    END) AS above_list_price_lines,

    ROUND(AVG(
        CASE WHEN units > 0
        THEN realised_unit_price
        END
    ), 2) AS average_realised_unit_price,

    ROUND(AVG(list_price), 2)
        AS average_list_price

FROM pricing_analysis;

-- Notebook cell 62
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.7: General Ledger Balancing
-- Financial reporting period: Jul 2023 - Jun 2025

WITH gl_balancing AS (
    SELECT
        CASE
            WHEN transaction_date >= DATE '2023-07-01'
             AND transaction_date < DATE '2024-07-01'
                THEN 'FY2024'
            WHEN transaction_date >= DATE '2024-07-01'
             AND transaction_date < DATE '2025-07-01'
                THEN 'FY2025'
        END AS financial_year,

        debit,
        credit

    FROM sizwe_gl_transactions

    WHERE transaction_date >= DATE '2023-07-01'
      AND transaction_date < DATE '2025-07-01'
)

SELECT
    financial_year,

    COUNT(*) AS gl_transactions,

    ROUND(SUM(debit), 2)
        AS total_debits,

    ROUND(SUM(credit), 2)
        AS total_credits,

    ROUND(SUM(debit) - SUM(credit), 2)
        AS debit_credit_difference,

    CASE
        WHEN ABS(SUM(debit) - SUM(credit)) < 0.01
            THEN 'BALANCED'
        ELSE 'NOT BALANCED'
    END AS balancing_status

FROM gl_balancing

GROUP BY financial_year
ORDER BY financial_year;

-- Notebook cell 63
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.7: Monthly GL Balancing Investigation
-- Identify periods contributing to FY2025 imbalance

SELECT
    DATE_FORMAT(
        DATE_TRUNC('MONTH', transaction_date),
        'yyyy-MM'
    ) AS reporting_month,

    COUNT(*) AS gl_transactions,

    ROUND(SUM(debit), 2)
        AS total_debits,

    ROUND(SUM(credit), 2)
        AS total_credits,

    ROUND(
        SUM(debit) - SUM(credit), 2
    ) AS debit_credit_difference

FROM sizwe_gl_transactions

WHERE transaction_date >= DATE '2024-07-01'
  AND transaction_date < DATE '2025-07-01'

GROUP BY DATE_TRUNC('MONTH', transaction_date)

ORDER BY reporting_month;

-- Notebook cell 64
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.7: February 2025 Journal Investigation
-- Identify journal references with unequal debits and credits

SELECT
    journal_ref,

    COUNT(*) AS gl_transactions,

    ROUND(SUM(debit), 2)
        AS total_debits,

    ROUND(SUM(credit), 2)
        AS total_credits,

    ROUND(
        SUM(debit) - SUM(credit), 2
    ) AS debit_credit_difference

FROM sizwe_gl_transactions

WHERE transaction_date >= DATE '2025-02-01'
  AND transaction_date < DATE '2025-03-01'

GROUP BY journal_ref

HAVING ABS(SUM(debit) - SUM(credit)) > 0.01

ORDER BY
    ABS(SUM(debit) - SUM(credit)) DESC;

-- Notebook cell 65
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.7: Inspect Identified Journal Exception

SELECT
    transaction_id,
    transaction_date,
    period,
    journal_ref,
    account_code,
    cost_centre,
    description,
    debit,
    credit,
    source_module

FROM sizwe_gl_transactions

WHERE journal_ref = 'JV-ACC-2025-02'

ORDER BY transaction_date, transaction_id;

-- Notebook cell 67
-- PHASE 1: DATA QUALITY ASSESSMENT
-- Section 4.8: Customer Visit Coverage
-- Reporting period: Jul 2023 - Jun 2025

WITH customer_visits AS (
    SELECT
        customer_id,
        COUNT(*) AS visit_count
    FROM sizwe_rep_visits
    WHERE visit_date >= DATE '2023-07-01'
      AND visit_date < DATE '2025-07-01'
    GROUP BY customer_id
),

coverage AS (
    SELECT
        c.customer_id,
        c.channel,
        COALESCE(v.visit_count, 0) AS visit_count
    FROM sizwe_customers c
    LEFT JOIN customer_visits v
        ON c.customer_id = v.customer_id
)

SELECT
    channel,

    COUNT(*) AS total_customers,

    SUM(
        CASE WHEN visit_count > 0
        THEN 1 ELSE 0 END
    ) AS customers_with_visits,

    SUM(
        CASE WHEN visit_count = 0
        THEN 1 ELSE 0 END
    ) AS customers_without_visits,

    ROUND(
        100.0 * SUM(
            CASE WHEN visit_count > 0
            THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS visit_coverage_percentage,

    SUM(visit_count) AS total_recorded_visits

FROM coverage

GROUP BY channel

ORDER BY channel;

-- Notebook cell 69
-- PHASE 1: FY2025 REVENUE RECONCILIATION
-- Section 5.1: Sales Revenue by Channel
-- FY2025: 01 July 2024 - 30 June 2025

SELECT
    o.channel,

    COUNT(DISTINCT o.order_id)
        AS total_orders,

    COUNT(*) AS total_sales_lines,

    ROUND(SUM(l.line_revenue), 2)
        AS total_revenue,

    ROUND(SUM(l.cogs), 2)
        AS total_cogs,

    ROUND(
        SUM(l.line_revenue) - SUM(l.cogs), 2
    ) AS gross_profit,

    ROUND(
        100.0 * (
            SUM(l.line_revenue) - SUM(l.cogs)
        ) / NULLIF(SUM(l.line_revenue), 0),
        2
    ) AS gross_margin_percentage

FROM sizwe_sales_orders o

INNER JOIN sizwe_sales_lines l
    ON o.order_id = l.order_id

WHERE o.order_date >= DATE '2024-07-01'
  AND o.order_date < DATE '2025-07-01'

GROUP BY o.channel
ORDER BY total_revenue DESC;

-- Notebook cell 70
-- PHASE 1: FY2025 REVENUE RECONCILIATION
-- Section 5.2: Identify GL Revenue Accounts

SELECT
    account_code,
    account_name,
    account_type,
    reporting_line,
    is_active

FROM sizwe_chart_of_accounts

WHERE LOWER(account_type) LIKE '%revenue%'
   OR LOWER(account_type) LIKE '%income%'
   OR LOWER(reporting_line) LIKE '%revenue%'
   OR LOWER(reporting_line) LIKE '%sales%'

ORDER BY account_code;

-- Notebook cell 71
-- PHASE 1: FY2025 REVENUE RECONCILIATION
-- Section 5.3: GL Revenue and Discounts
-- FY2025: July 2024 - June 2025

SELECT
    g.account_code,
    a.account_name,
    a.account_type,

    COUNT(*) AS gl_transactions,

    ROUND(SUM(g.debit), 2)
        AS total_debits,

    ROUND(SUM(g.credit), 2)
        AS total_credits,

    ROUND(
        SUM(g.credit) - SUM(g.debit), 2
    ) AS net_credit_balance

FROM sizwe_gl_transactions g

INNER JOIN sizwe_chart_of_accounts a
    ON g.account_code = a.account_code

WHERE g.transaction_date >= DATE '2024-07-01'
  AND g.transaction_date < DATE '2025-07-01'

  AND g.account_code IN (4000, 4010, 4100)

GROUP BY
    g.account_code,
    a.account_name,
    a.account_type

ORDER BY g.account_code;

-- ========================================================================
-- PHASE 2
-- ========================================================================

-- Notebook cell 76
-- PHASE 2 | 2.2 Channel Gross Margin Comparison
-- FY2024 vs FY2025

SELECT
    CASE
        WHEN o.order_date >= '2023-07-01'
         AND o.order_date < '2024-07-01'
            THEN 'FY2024'
        WHEN o.order_date >= '2024-07-01'
         AND o.order_date < '2025-07-01'
            THEN 'FY2025'
    END AS financial_year,
    o.channel,
    ROUND(SUM(l.line_revenue), 2) AS revenue,
    ROUND(SUM(l.cogs), 2) AS cogs,
    ROUND(SUM(l.line_revenue - l.cogs), 2) AS gross_profit,
    ROUND(
        100.0 * SUM(l.line_revenue - l.cogs)
        / NULLIF(SUM(l.line_revenue), 0),
        2
    ) AS gross_margin_pct
FROM sizwe_sales_orders o
INNER JOIN sizwe_sales_lines l
    ON o.order_id = l.order_id
WHERE o.order_date >= '2023-07-01'
  AND o.order_date < '2025-07-01'
GROUP BY
    CASE
        WHEN o.order_date >= '2023-07-01'
         AND o.order_date < '2024-07-01'
            THEN 'FY2024'
        WHEN o.order_date >= '2024-07-01'
         AND o.order_date < '2025-07-01'
            THEN 'FY2025'
    END,
    o.channel
ORDER BY financial_year, o.channel;

-- Notebook cell 78
-- PHASE 2 | 2.3 Product-Line Margin Analysis
-- Compare FY2024 and FY2025 performance by product line.

WITH product_performance AS (
    SELECT
        CASE
            WHEN o.order_date < '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END AS financial_year,
        p.product_line,
        SUM(l.line_revenue) AS revenue,
        SUM(l.cogs) AS cogs
    FROM sizwe_sales_orders o
    INNER JOIN sizwe_sales_lines l
        ON o.order_id = l.order_id
    INNER JOIN sizwe_products p
        ON l.sku = p.sku
    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'
    GROUP BY
        CASE
            WHEN o.order_date < '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END,
        p.product_line
)

SELECT
    financial_year,
    product_line,
    ROUND(revenue, 2) AS revenue,
    ROUND(cogs, 2) AS cogs,
    ROUND(revenue - cogs, 2) AS gross_profit,
    ROUND(
        100.0 * (revenue - cogs)
        / NULLIF(revenue, 0), 2
    ) AS gross_margin_pct,
    ROUND(
        100.0 * revenue
        / SUM(revenue) OVER (
            PARTITION BY financial_year
        ), 2
    ) AS revenue_share_pct
FROM product_performance
ORDER BY product_line, financial_year;

-- Notebook cell 80
-- PHASE 2 | 2.4 Discounting Analysis
-- Test whether discounting increased between FY2024 and FY2025.

SELECT
    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    COUNT(*) AS total_sales_lines,

    ROUND(AVG(l.discount_pct), 2)
        AS avg_discount_pct,

    ROUND(
        100.0 * SUM(
            CASE WHEN l.discount_pct > 0 THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS discounted_lines_pct,

    ROUND(
        SUM(l.line_revenue * l.discount_pct)
        / NULLIF(SUM(l.line_revenue), 0), 2
    ) AS revenue_weighted_discount_pct

FROM sizwe_sales_orders o
INNER JOIN sizwe_sales_lines l
    ON o.order_id = l.order_id

WHERE o.order_date >= '2023-07-01'
  AND o.order_date < '2025-07-01'

GROUP BY
    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END

ORDER BY financial_year;

-- Notebook cell 81
-- PHASE 2 | Verify discount_pct storage format

SELECT
    MIN(discount_pct) AS minimum_discount,
    MAX(discount_pct) AS maximum_discount,
    ROUND(AVG(discount_pct), 4) AS average_discount,
    COUNT(DISTINCT discount_pct) AS distinct_discount_values
FROM sizwe_sales_lines;

-- Notebook cell 82
-- PHASE 2 | 2.4 Precise Year-on-Year Discount Analysis
-- Discount values are stored as decimal fractions.

WITH annual_discounts AS (
    SELECT
        CASE
            WHEN o.order_date < '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END AS financial_year,

        AVG(l.discount_pct) * 100
            AS avg_discount_pct,

        SUM(l.line_revenue * l.discount_pct)
            / NULLIF(SUM(l.line_revenue), 0) * 100
            AS weighted_discount_pct,

        100.0 * SUM(
            CASE WHEN l.discount_pct > 0 THEN 1 ELSE 0 END
        ) / COUNT(*) AS discounted_lines_pct

    FROM sizwe_sales_orders o
    INNER JOIN sizwe_sales_lines l
        ON o.order_id = l.order_id
    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'
    GROUP BY
        CASE
            WHEN o.order_date < '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END
)

SELECT
    financial_year,
    ROUND(avg_discount_pct, 4) AS avg_discount_pct,
    ROUND(weighted_discount_pct, 4)
        AS weighted_discount_pct,
    ROUND(discounted_lines_pct, 4)
        AS discounted_lines_pct,

    ROUND(
        avg_discount_pct
        - LAG(avg_discount_pct) OVER (
            ORDER BY financial_year
        ), 4
    ) AS avg_discount_change_pp,

    ROUND(
        weighted_discount_pct
        - LAG(weighted_discount_pct) OVER (
            ORDER BY financial_year
        ), 4
    ) AS weighted_discount_change_pp

FROM annual_discounts
ORDER BY financial_year;

-- Notebook cell 84
-- PHASE 2 | 2.5 Margin Decomposition
-- Separate product-mix effects from within-product margin effects.

WITH annual_products AS (
    SELECT
        CASE
            WHEN o.order_date < '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END AS financial_year,
        p.sku,
        SUM(l.line_revenue) AS revenue,
        SUM(l.line_revenue - l.cogs) AS gross_profit
    FROM sizwe_sales_orders o
    JOIN sizwe_sales_lines l
        ON o.order_id = l.order_id
    JOIN sizwe_products p
        ON l.sku = p.sku
    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'
    GROUP BY 1, 2
),
product_metrics AS (
    SELECT
        financial_year,
        sku,
        revenue / SUM(revenue) OVER (
            PARTITION BY financial_year
        ) AS revenue_share,
        gross_profit / NULLIF(revenue, 0) AS margin
    FROM annual_products
),
comparison AS (
    SELECT
        a.sku,
        a.revenue_share AS share_2024,
        b.revenue_share AS share_2025,
        a.margin AS margin_2024,
        b.margin AS margin_2025
    FROM product_metrics a
    JOIN product_metrics b
        ON a.sku = b.sku
    WHERE a.financial_year = 'FY2024'
      AND b.financial_year = 'FY2025'
)
SELECT
    ROUND(
        SUM((share_2025 - share_2024) * margin_2024)
        * 100, 4
    ) AS product_mix_effect_pp,

    ROUND(
        SUM(share_2025 * (margin_2025 - margin_2024))
        * 100, 4
    ) AS within_product_effect_pp,

    ROUND(
        SUM(
            (share_2025 - share_2024) * margin_2024
            + share_2025 * (margin_2025 - margin_2024)
        ) * 100, 4
    ) AS total_margin_change_pp
FROM comparison;

-- Notebook cell 86
-- PHASE 2 | 2.6 Bulk Commercial Growth Investigation
-- Compare sales volume and realised selling price.
-- FY2024 vs FY2025

SELECT
    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    p.product_line,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(l.units), 0) AS units_sold,

    ROUND(SUM(l.line_revenue), 2) AS revenue,

    ROUND(
        SUM(l.line_revenue)
        / NULLIF(SUM(l.units), 0), 2
    ) AS realised_price_per_unit,

    ROUND(SUM(l.cogs), 2) AS cogs,

    ROUND(
        100.0 * SUM(l.line_revenue - l.cogs)
        / NULLIF(SUM(l.line_revenue), 0), 2
    ) AS gross_margin_pct

FROM sizwe_sales_orders o
JOIN sizwe_sales_lines l
    ON o.order_id = l.order_id
JOIN sizwe_products p
    ON l.sku = p.sku

WHERE o.order_date >= '2023-07-01'
  AND o.order_date < '2025-07-01'
  AND p.product_line = 'Bulk Commercial'

GROUP BY
    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END,
    p.product_line

ORDER BY financial_year;

-- Notebook cell 87
-- PHASE 2 | 2.6.1 Bulk Commercial SKU Analysis
-- Identify products driving volume and revenue growth.

SELECT
    p.sku,

    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    SUM(l.units) AS units_sold,

    ROUND(SUM(l.line_revenue), 2) AS revenue,

    ROUND(
        SUM(l.line_revenue)
        / NULLIF(SUM(l.units), 0), 2
    ) AS realised_price_per_unit,

    ROUND(
        100.0 * SUM(l.line_revenue - l.cogs)
        / NULLIF(SUM(l.line_revenue), 0), 2
    ) AS gross_margin_pct

FROM sizwe_sales_orders o
JOIN sizwe_sales_lines l
    ON o.order_id = l.order_id
JOIN sizwe_products p
    ON l.sku = p.sku

WHERE o.order_date >= '2023-07-01'
  AND o.order_date < '2025-07-01'
  AND p.product_line = 'Bulk Commercial'

GROUP BY
    p.sku,
    CASE
        WHEN o.order_date < '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END

ORDER BY p.sku, financial_year;

-- Notebook cell 88
-- PHASE 2 | 2.6.2 Bulk Commercial Customer Growth
-- Identify customers contributing most to revenue growth.

WITH customer_revenue AS (
    SELECT
        o.customer_id,

        SUM(
            CASE WHEN o.order_date < '2024-07-01'
                 THEN l.line_revenue ELSE 0 END
        ) AS revenue_2024,

        SUM(
            CASE WHEN o.order_date >= '2024-07-01'
                 THEN l.line_revenue ELSE 0 END
        ) AS revenue_2025

    FROM sizwe_sales_orders o
    JOIN sizwe_sales_lines l
        ON o.order_id = l.order_id
    JOIN sizwe_products p
        ON l.sku = p.sku

    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'
      AND p.product_line = 'Bulk Commercial'

    GROUP BY o.customer_id
)

SELECT
    customer_id,
    ROUND(revenue_2024, 2) AS revenue_2024,
    ROUND(revenue_2025, 2) AS revenue_2025,
    ROUND(revenue_2025 - revenue_2024, 2)
        AS revenue_change
FROM customer_revenue
ORDER BY revenue_change DESC
LIMIT 10;

-- Notebook cell 89
-- PHASE 2 | 2.6.3 Customer Concentration
-- Analyse customer growth distribution and concentration.

WITH customer_sales AS (
    SELECT
        o.customer_id,
        SUM(CASE
            WHEN o.order_date < '2024-07-01'
            THEN l.line_revenue ELSE 0
        END) AS revenue_2024,
        SUM(CASE
            WHEN o.order_date >= '2024-07-01'
            THEN l.line_revenue ELSE 0
        END) AS revenue_2025
    FROM sizwe_sales_orders o
    JOIN sizwe_sales_lines l
        ON o.order_id = l.order_id
    JOIN sizwe_products p
        ON l.sku = p.sku
    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'
      AND p.product_line = 'Bulk Commercial'
    GROUP BY o.customer_id
),
customer_changes AS (
    SELECT
        *,
        revenue_2025 - revenue_2024 AS revenue_change,
        ROW_NUMBER() OVER (
            ORDER BY revenue_2025 - revenue_2024 DESC
        ) AS growth_rank
    FROM customer_sales
)
SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN revenue_2024 = 0 AND revenue_2025 > 0
        THEN 1 ELSE 0
    END) AS new_customers,

    SUM(CASE
        WHEN revenue_2024 > 0 AND revenue_2025 > revenue_2024
        THEN 1 ELSE 0
    END) AS growing_existing_customers,

    SUM(CASE
        WHEN revenue_2024 > 0 AND revenue_2025 < revenue_2024
        THEN 1 ELSE 0
    END) AS declining_customers,

    SUM(CASE
        WHEN revenue_2024 > 0 AND revenue_2025 = 0
        THEN 1 ELSE 0
    END) AS lost_customers,

    ROUND(SUM(revenue_change), 2)
        AS total_revenue_growth,

    ROUND(SUM(CASE
        WHEN growth_rank <= 1
        THEN revenue_change ELSE 0
    END), 2) AS top_1_growth,

    ROUND(SUM(CASE
        WHEN growth_rank <= 10
        THEN revenue_change ELSE 0
    END), 2) AS top_10_growth,

    ROUND(
        100.0 * SUM(CASE
            WHEN growth_rank <= 10
            THEN revenue_change ELSE 0
        END) / NULLIF(SUM(revenue_change), 0),
        2
    ) AS top_10_share_of_net_growth_pct

FROM customer_changes;

-- ========================================================================
-- PHASE 3
-- ========================================================================

-- Notebook cell 93
-- PHASE 3 | 3.1 Receivables Data Validation
-- Confirm invoice coverage, settlement dates and balances.

SELECT
    COUNT(*) AS total_invoices,

    COUNT(DISTINCT invoice_no) AS unique_invoices,

    MIN(invoice_date) AS earliest_invoice_date,
    MAX(invoice_date) AS latest_invoice_date,

    MIN(settlement_date) AS earliest_settlement_date,
    MAX(settlement_date) AS latest_settlement_date,

    SUM(CASE
        WHEN settlement_date IS NULL
        THEN 1 ELSE 0
    END) AS invoices_without_settlement_date,

    ROUND(SUM(invoice_amount), 2) AS total_invoiced,

    ROUND(SUM(amount_settled), 2) AS total_settled,

    ROUND(
        SUM(invoice_amount - COALESCE(amount_settled, 0)),
        2
    ) AS remaining_balance

FROM sizwe_ar_ledger_clean;

-- Notebook cell 94
-- PHASE 3 | 3.1.1 Outstanding Receivables Verification
-- Examine invoices with unpaid balances.

SELECT
    COUNT(*) AS outstanding_invoices,

    ROUND(SUM(invoice_amount), 2)
        AS outstanding_invoice_value,

    ROUND(SUM(COALESCE(amount_settled, 0)), 2)
        AS payments_against_outstanding_invoices,

    ROUND(
        SUM(invoice_amount - COALESCE(amount_settled, 0)),
        2
    ) AS outstanding_balance,

    SUM(CASE
        WHEN amount_settled > 0
        THEN 1 ELSE 0
    END) AS partially_paid_invoices,

    SUM(CASE
        WHEN settlement_date IS NOT NULL
        THEN 1 ELSE 0
    END) AS outstanding_with_settlement_date

FROM sizwe_ar_ledger_clean

WHERE invoice_amount - COALESCE(amount_settled, 0) > 0.01;

-- Notebook cell 96
-- PHASE 3 | 3.2 Collection Performance
-- Compare FY2024 and FY2025 settlement periods.
-- Only fully settled invoices are included.

WITH settled_invoices AS (
    SELECT
        CASE
            WHEN invoice_date >= '2023-07-01'
             AND invoice_date < '2024-07-01'
                THEN 'FY2024'
            WHEN invoice_date >= '2024-07-01'
             AND invoice_date < '2025-07-01'
                THEN 'FY2025'
        END AS financial_year,

        invoice_no,
        invoice_amount,

        DATEDIFF(
            settlement_date,
            invoice_date
        ) AS days_to_collect

    FROM sizwe_ar_ledger_clean

    WHERE settlement_date IS NOT NULL
      AND amount_settled >= invoice_amount - 0.01
)

SELECT
    financial_year,

    COUNT(*) AS settled_invoices,

    ROUND(SUM(invoice_amount), 2)
        AS settled_invoice_value,

    ROUND(AVG(days_to_collect), 2)
        AS avg_collection_days,

    ROUND(
        SUM(days_to_collect * invoice_amount)
        / NULLIF(SUM(invoice_amount), 0),
        2
    ) AS weighted_collection_days

FROM settled_invoices

WHERE financial_year IS NOT NULL

GROUP BY financial_year
ORDER BY financial_year;

-- Notebook cell 98
-- PHASE 3 | 3.2.1 Payment Terms Analysis
-- Compare contractual credit terms across FY2024 and FY2025.

WITH invoice_terms AS (
    SELECT
        CASE
            WHEN invoice_date >= '2023-07-01'
             AND invoice_date < '2024-07-01'
                THEN 'FY2024'
            WHEN invoice_date >= '2024-07-01'
             AND invoice_date < '2025-07-01'
                THEN 'FY2025'
        END AS financial_year,

        payment_terms,
        invoice_amount

    FROM sizwe_ar_ledger_clean
)

SELECT
    financial_year,
    payment_terms,

    COUNT(*) AS invoice_count,

    ROUND(SUM(invoice_amount), 2)
        AS invoice_value,

    ROUND(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY financial_year
        ),
        2
    ) AS pct_of_invoices,

    ROUND(
        100.0 * SUM(invoice_amount)
        / SUM(SUM(invoice_amount)) OVER (
            PARTITION BY financial_year
        ),
        2
    ) AS pct_of_invoice_value

FROM invoice_terms

WHERE financial_year IS NOT NULL

GROUP BY
    financial_year,
    payment_terms

ORDER BY
    financial_year,
    payment_terms;

-- Notebook cell 100
-- PHASE 3 | 3.2.2 Payment Timeliness
-- Compare actual payment behaviour against due dates.
-- Financial year is determined by invoice date.
-- Only fully settled invoices are included.

WITH payment_performance AS (
    SELECT
        CASE
            WHEN invoice_date >= '2023-07-01'
             AND invoice_date < '2024-07-01'
                THEN 'FY2024'
            WHEN invoice_date >= '2024-07-01'
             AND invoice_date < '2025-07-01'
                THEN 'FY2025'
        END AS financial_year,

        invoice_amount,
        payment_terms,

        DATEDIFF(settlement_date, invoice_date)
            AS collection_days,

        DATEDIFF(settlement_date, due_date)
            AS days_past_due

    FROM sizwe_ar_ledger_clean

    WHERE settlement_date IS NOT NULL
      AND amount_settled >= invoice_amount - 0.01
)

SELECT
    financial_year,
    payment_terms,

    COUNT(*) AS settled_invoices,

    ROUND(AVG(collection_days), 2)
        AS avg_collection_days,

    ROUND(AVG(days_past_due), 2)
        AS avg_days_relative_to_due_date,

    SUM(CASE
        WHEN days_past_due > 0 THEN 1
        ELSE 0
    END) AS late_paid_invoices,

    ROUND(
        100.0 * SUM(CASE
            WHEN days_past_due > 0 THEN 1
            ELSE 0
        END) / COUNT(*),
        2
    ) AS pct_paid_late,

    ROUND(
        SUM(CASE
            WHEN days_past_due > 0
            THEN invoice_amount
            ELSE 0
        END),
        2
    ) AS late_paid_invoice_value

FROM payment_performance

WHERE financial_year IS NOT NULL

GROUP BY financial_year, payment_terms

ORDER BY financial_year, payment_terms;

-- Notebook cell 102
-- PHASE 3 | 3.2.3 Year-End Receivables Ageing
-- Reporting date: 30 June 2025
-- Ageing is measured relative to contractual due dates.

WITH outstanding_receivables AS (
    SELECT
        invoice_no,
        customer_id,

        invoice_amount - COALESCE(amount_settled, 0)
            AS outstanding_balance,

        DATEDIFF(DATE '2025-06-30', due_date)
            AS days_overdue

    FROM sizwe_ar_ledger_clean

    WHERE invoice_date <= DATE '2025-06-30'
      AND invoice_amount - COALESCE(amount_settled, 0) > 0.01
),

ageing AS (
    SELECT
        *,
        CASE
            WHEN days_overdue <= 0 THEN 'Not yet overdue'
            WHEN days_overdue <= 30 THEN '1-30 days'
            WHEN days_overdue <= 60 THEN '31-60 days'
            WHEN days_overdue <= 90 THEN '61-90 days'
            WHEN days_overdue > 90 THEN '90+ days'
            ELSE 'Unknown due date'
        END AS ageing_bucket

    FROM outstanding_receivables
)

SELECT
    ageing_bucket,

    COUNT(*) AS outstanding_invoices,

    ROUND(SUM(outstanding_balance), 2)
        AS outstanding_balance,

    ROUND(
        100.0 * SUM(outstanding_balance)
        / SUM(SUM(outstanding_balance)) OVER (),
        2
    ) AS pct_of_outstanding_balance

FROM ageing

GROUP BY ageing_bucket

ORDER BY
    CASE ageing_bucket
        WHEN 'Not yet overdue' THEN 1
        WHEN '1-30 days' THEN 2
        WHEN '31-60 days' THEN 3
        WHEN '61-90 days' THEN 4
        WHEN '90+ days' THEN 5
        ELSE 6
    END;

-- Notebook cell 104
-- PHASE 3 | 3.3.1 Channel Receivables Exposure
-- Compare outstanding and overdue balances by sales channel.
-- Reporting date: 30 June 2025.

WITH channel_receivables AS (
    SELECT
        c.channel,
        a.invoice_no,
        a.invoice_amount,
        a.due_date,

        a.invoice_amount - COALESCE(a.amount_settled, 0)
            AS outstanding_balance

    FROM sizwe_ar_ledger_clean AS a

    LEFT JOIN sizwe_customers AS c
        ON a.customer_id = c.customer_id

    WHERE a.invoice_date >= DATE '2024-07-01'
      AND a.invoice_date < DATE '2025-07-01'
)

SELECT
    channel,

    COUNT(*) AS total_invoices,

    ROUND(SUM(invoice_amount), 2)
        AS total_invoice_value,

    SUM(CASE
        WHEN outstanding_balance > 0.01
        THEN 1 ELSE 0
    END) AS outstanding_invoices,

    ROUND(SUM(outstanding_balance), 2)
        AS outstanding_balance,

    ROUND(
        SUM(CASE
            WHEN due_date < DATE '2025-06-30'
            THEN outstanding_balance
            ELSE 0
        END), 2
    ) AS overdue_balance,

    ROUND(
        100.0 * SUM(outstanding_balance)
        / NULLIF(SUM(invoice_amount), 0), 2
    ) AS pct_invoice_value_outstanding,

    ROUND(
        100.0 * SUM(CASE
            WHEN due_date < DATE '2025-06-30'
            THEN outstanding_balance
            ELSE 0
        END)
        / NULLIF(SUM(outstanding_balance), 0), 2
    ) AS pct_outstanding_overdue

FROM channel_receivables

GROUP BY channel
ORDER BY outstanding_balance DESC;

-- Notebook cell 106
-- PHASE 3 | 3.3.2 Customer Concentration and Credit Exposure
-- Identify the top 10 customers by outstanding receivables
-- Reporting date: 30 June 2025

WITH customer_receivables AS (
    SELECT
        customer_id,

        COUNT(*) AS outstanding_invoices,

        SUM(invoice_amount - COALESCE(amount_settled, 0))
            AS outstanding_balance,

        SUM(
            CASE
                WHEN due_date < DATE '2025-06-30'
                THEN invoice_amount - COALESCE(amount_settled, 0)
                ELSE 0
            END
        ) AS overdue_balance

    FROM sizwe_ar_ledger_clean

    WHERE invoice_date <= DATE '2025-06-30'
      AND invoice_amount - COALESCE(amount_settled, 0) > 0.01

    GROUP BY customer_id
)

SELECT
    a.customer_id,
    c.trading_name,
    c.channel,
    c.credit_limit,
    a.outstanding_invoices,

    ROUND(a.outstanding_balance, 2)
        AS outstanding_balance,

    ROUND(a.overdue_balance, 2)
        AS overdue_balance,

    ROUND(
        100.0 * a.outstanding_balance
        / SUM(a.outstanding_balance) OVER (), 2
    ) AS pct_total_receivables,

    ROUND(
        100.0 * a.outstanding_balance
        / NULLIF(c.credit_limit, 0), 2
    ) AS credit_limit_utilisation_pct,

    CASE
        WHEN c.credit_limit IS NULL THEN 'Unknown limit'
        WHEN a.outstanding_balance > c.credit_limit
            THEN 'Above credit limit'
        ELSE 'Within credit limit'
    END AS credit_status

FROM customer_receivables AS a

LEFT JOIN sizwe_customers AS c
    ON a.customer_id = c.customer_id

ORDER BY a.outstanding_balance DESC

LIMIT 10;

-- Notebook cell 108
-- PHASE 3 | 3.3.3 Portfolio-Wide Credit Limit Assessment
-- Reporting date: 30 June 2025

WITH customer_balances AS (
    SELECT
        customer_id,
        SUM(invoice_amount - COALESCE(amount_settled, 0))
            AS outstanding_balance

    FROM sizwe_ar_ledger_clean

    WHERE invoice_date <= DATE '2025-06-30'
      AND invoice_amount - COALESCE(amount_settled, 0) > 0.01

    GROUP BY customer_id
),

credit_assessment AS (
    SELECT
        a.customer_id,
        c.channel,
        c.credit_limit,
        a.outstanding_balance,

        CASE
            WHEN c.credit_limit IS NULL
              OR c.credit_limit < 0 THEN 'Unknown limit'
            WHEN a.outstanding_balance > c.credit_limit
                THEN 'Above credit limit'
            ELSE 'Within credit limit'
        END AS credit_status,

        CASE
            WHEN c.credit_limit >= 0
            THEN GREATEST(
                a.outstanding_balance - c.credit_limit, 0
            )
            ELSE NULL
        END AS excess_credit_exposure

    FROM customer_balances AS a

    LEFT JOIN sizwe_customers AS c
        ON a.customer_id = c.customer_id
)

SELECT
    channel,
    COUNT(*) AS customers_with_outstanding_balances,

    SUM(CASE
        WHEN credit_status = 'Above credit limit'
        THEN 1 ELSE 0
    END) AS customers_above_credit_limit,

    SUM(CASE
        WHEN credit_status = 'Within credit limit'
        THEN 1 ELSE 0
    END) AS customers_within_credit_limit,

    SUM(CASE
        WHEN credit_status = 'Unknown limit'
        THEN 1 ELSE 0
    END) AS customers_with_unknown_limits,

    ROUND(
        100.0 * SUM(CASE
            WHEN credit_status = 'Above credit limit'
            THEN 1 ELSE 0
        END)
        / NULLIF(COUNT(*), 0), 2
    ) AS pct_customers_above_limit,

    ROUND(SUM(outstanding_balance), 2)
        AS total_outstanding_balance,

    ROUND(SUM(CASE
        WHEN credit_status = 'Above credit limit'
        THEN outstanding_balance ELSE 0
    END), 2) AS balance_of_customers_above_limit,

    ROUND(SUM(excess_credit_exposure), 2)
        AS total_excess_credit_exposure

FROM credit_assessment

GROUP BY channel
ORDER BY total_outstanding_balance DESC;

-- Notebook cell 110
-- PHASE 3 | 3.3.4 Year-on-Year Receivables Comparison
-- Reconstruct outstanding receivables at each financial year-end.

WITH reporting_dates AS (
    SELECT 'FY2024' AS financial_year,
           DATE '2024-06-30' AS reporting_date

    UNION ALL

    SELECT 'FY2025',
           DATE '2025-06-30'
),

historical_receivables AS (
    SELECT
        r.financial_year,
        r.reporting_date,
        a.invoice_no,
        a.customer_id,
        a.due_date,
        a.invoice_amount AS outstanding_balance

    FROM reporting_dates AS r

    INNER JOIN sizwe_ar_ledger_clean AS a
        ON a.invoice_date <= r.reporting_date

    WHERE a.settlement_date IS NULL
       OR a.settlement_date > r.reporting_date
)

SELECT
    financial_year,

    COUNT(*) AS outstanding_invoices,

    COUNT(DISTINCT customer_id)
        AS outstanding_customers,

    ROUND(SUM(outstanding_balance), 2)
        AS total_outstanding_balance,

    ROUND(SUM(CASE
        WHEN due_date >= reporting_date
        THEN outstanding_balance
        ELSE 0
    END), 2) AS not_yet_overdue,

    ROUND(SUM(CASE
        WHEN due_date < reporting_date
        THEN outstanding_balance
        ELSE 0
    END), 2) AS overdue_balance,

    ROUND(
        100.0 * SUM(CASE
            WHEN due_date < reporting_date
            THEN outstanding_balance
            ELSE 0
        END)
        / NULLIF(SUM(outstanding_balance), 0), 2
    ) AS pct_outstanding_overdue

FROM historical_receivables

GROUP BY financial_year
ORDER BY financial_year;

-- Notebook cell 112
-- PHASE 3 | 3.4.1 Listing Fees
-- Quantify expenditure and assess reporting coverage.

SELECT
    CASE
        WHEN period BETWEEN DATE '2023-07-01'
                        AND DATE '2024-06-30'
            THEN 'FY2024'

        WHEN period BETWEEN DATE '2024-07-01'
                        AND DATE '2025-06-30'
            THEN 'FY2025'

        ELSE 'Outside Reporting Period'
    END AS financial_year,

    MIN(period) AS earliest_period,

    MAX(period) AS latest_period,

    COUNT(DISTINCT DATE_TRUNC('MONTH', period))
        AS months_covered,

    COUNT(*) AS listing_fee_records,

    COUNT(DISTINCT customer_id)
        AS customers_with_listing_fees,

    COUNT(DISTINCT sku)
        AS products_with_listing_fees,

    ROUND(SUM(fee), 2)
        AS total_listing_fees

FROM sizwe_listing_fees

GROUP BY 1
ORDER BY 1;

-- Notebook cell 113
-- PHASE 3 | 3.4.1 Quarterly Listing Fee Coverage
-- Verify reporting frequency and consistency.

SELECT
    CASE
        WHEN period < DATE '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    period AS reporting_period,

    COUNT(*) AS listing_fee_records,

    COUNT(DISTINCT customer_id)
        AS customers,

    COUNT(DISTINCT sku)
        AS products,

    ROUND(SUM(fee), 2)
        AS total_listing_fees

FROM sizwe_listing_fees

WHERE period BETWEEN DATE '2023-07-01'
                 AND DATE '2025-06-30'

GROUP BY 1, 2
ORDER BY reporting_period;

-- Notebook cell 115
-- PHASE 3 | 3.4.2 Listing Fee Distribution
-- Identify commercial cost exposure by channel and segment.

WITH listing_fee_summary AS (
    SELECT
        CASE
            WHEN l.period < DATE '2024-07-01'
                THEN 'FY2024'
            ELSE 'FY2025'
        END AS financial_year,

        COALESCE(c.channel, 'Unmatched') AS channel,
        COALESCE(c.segment, 'Unmatched') AS segment,

        COUNT(DISTINCT l.customer_id)
            AS customers_with_listing_fees,

        COUNT(*) AS listing_fee_records,

        SUM(l.fee) AS total_listing_fees

    FROM sizwe_listing_fees AS l

    LEFT JOIN sizwe_customers AS c
        ON l.customer_id = c.customer_id

    WHERE l.period BETWEEN DATE '2023-07-01'
                       AND DATE '2025-06-30'

    GROUP BY 1, 2, 3
)

SELECT
    financial_year,
    channel,
    segment,
    customers_with_listing_fees,
    listing_fee_records,

    ROUND(total_listing_fees, 2)
        AS total_listing_fees,

    ROUND(
        100.0 * total_listing_fees /
        NULLIF(SUM(total_listing_fees) OVER (
            PARTITION BY financial_year
        ), 0), 2
    ) AS pct_of_annual_listing_fees

FROM listing_fee_summary

ORDER BY financial_year, total_listing_fees DESC;

-- Notebook cell 117
-- PHASE 3 | 3.4.3 Trade Promotion Expenditure
-- Quantify annual expenditure and assess reporting coverage.

SELECT
    CASE
        WHEN start_date BETWEEN DATE '2023-07-01'
                            AND DATE '2024-06-30'
            THEN 'FY2024'

        WHEN start_date BETWEEN DATE '2024-07-01'
                            AND DATE '2025-06-30'
            THEN 'FY2025'

        ELSE 'Outside Reporting Period'
    END AS financial_year,

    MIN(start_date) AS earliest_start_date,

    MAX(end_date) AS latest_end_date,

    COUNT(DISTINCT promo_id)
        AS total_promotions,

    COUNT(DISTINCT customer_id)
        AS customers_with_promotions,

    COUNT(DISTINCT sku)
        AS products_promoted,

    ROUND(SUM(cost), 2)
        AS total_promotion_cost,

    ROUND(AVG(cost), 2)
        AS average_cost_per_promotion,

    SUM(CASE
        WHEN start_date <= DATE '2024-06-30'
         AND end_date > DATE '2024-06-30'
        THEN 1
        WHEN start_date <= DATE '2025-06-30'
         AND end_date > DATE '2025-06-30'
        THEN 1
        ELSE 0
    END) AS promotions_crossing_year_end

FROM sizwe_trade_promotions

GROUP BY 1
ORDER BY 1;

-- Notebook cell 118
-- PHASE 3 | 3.4.3 Trade Promotion Cost Allocation
-- Allocate promotion costs according to active days
-- falling within each financial year.

WITH financial_years AS (
    SELECT
        'FY2024' AS financial_year,
        DATE '2023-07-01' AS fy_start,
        DATE '2024-06-30' AS fy_end

    UNION ALL

    SELECT
        'FY2025',
        DATE '2024-07-01',
        DATE '2025-06-30'
),

promotion_allocation AS (
    SELECT
        f.financial_year,
        p.promo_id,
        p.customer_id,
        p.cost,

        DATEDIFF(p.end_date, p.start_date) + 1
            AS total_promotion_days,

        DATEDIFF(
            LEAST(p.end_date, f.fy_end),
            GREATEST(p.start_date, f.fy_start)
        ) + 1 AS days_within_financial_year

    FROM sizwe_trade_promotions AS p

    INNER JOIN financial_years AS f
        ON p.start_date <= f.fy_end
        AND p.end_date >= f.fy_start
)

SELECT
    financial_year,

    COUNT(DISTINCT promo_id)
        AS active_promotions,

    COUNT(DISTINCT customer_id)
        AS customers_with_promotions,

    ROUND(SUM(
        cost * days_within_financial_year
        / NULLIF(total_promotion_days, 0)
    ), 2) AS allocated_promotion_cost

FROM promotion_allocation

GROUP BY financial_year
ORDER BY financial_year;

-- Notebook cell 120
-- PHASE 3 | 3.4.4 Trade Promotion Distribution
-- Allocate promotion costs by financial year,
-- channel and customer segment.

WITH financial_years AS (
    SELECT
        'FY2024' AS financial_year,
        DATE '2023-07-01' AS fy_start,
        DATE '2024-06-30' AS fy_end

    UNION ALL

    SELECT
        'FY2025',
        DATE '2024-07-01',
        DATE '2025-06-30'
),

promotion_allocation AS (
    SELECT
        f.financial_year,
        p.promo_id,
        p.customer_id,

        COALESCE(c.channel, 'Unmatched') AS channel,
        COALESCE(c.segment, 'Unmatched') AS segment,

        p.cost *
        (DATEDIFF(
            LEAST(p.end_date, f.fy_end),
            GREATEST(p.start_date, f.fy_start)
        ) + 1)
        / NULLIF(
            DATEDIFF(p.end_date, p.start_date) + 1, 0
        ) AS allocated_cost

    FROM sizwe_trade_promotions AS p

    INNER JOIN financial_years AS f
        ON p.start_date <= f.fy_end
        AND p.end_date >= f.fy_start

    LEFT JOIN sizwe_customers AS c
        ON p.customer_id = c.customer_id
),

promotion_summary AS (
    SELECT
        financial_year,
        channel,
        segment,

        COUNT(DISTINCT promo_id)
            AS active_promotions,

        COUNT(DISTINCT customer_id)
            AS customers_with_promotions,

        SUM(allocated_cost)
            AS total_promotion_cost

    FROM promotion_allocation

    GROUP BY 1, 2, 3
)

SELECT
    financial_year,
    channel,
    segment,
    active_promotions,
    customers_with_promotions,

    ROUND(total_promotion_cost, 2)
        AS total_promotion_cost,

    ROUND(
        100.0 * total_promotion_cost /
        NULLIF(SUM(total_promotion_cost) OVER (
            PARTITION BY financial_year
        ), 0), 2
    ) AS pct_of_annual_promotion_cost

FROM promotion_summary

ORDER BY financial_year, total_promotion_cost DESC;

-- Notebook cell 122
-- PHASE 3 | 3.4.5 Adjusted Commercial Contribution
-- Combine revenue, gross profit, listing fees
-- and allocated trade promotion costs.

WITH financial_years AS (
    SELECT
        'FY2024' AS financial_year,
        DATE '2023-07-01' AS fy_start,
        DATE '2024-06-30' AS fy_end

    UNION ALL

    SELECT
        'FY2025',
        DATE '2024-07-01',
        DATE '2025-06-30'
),

sales_summary AS (
    SELECT
        f.financial_year,
        c.channel,
        c.segment,

        SUM(l.line_revenue) AS revenue,
        SUM(l.cogs) AS cogs,

        SUM(l.line_revenue - l.cogs)
            AS gross_profit

    FROM sizwe_sales_lines AS l

    INNER JOIN sizwe_sales_orders AS o
        ON l.order_id = o.order_id

    INNER JOIN sizwe_customers AS c
        ON o.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON o.order_date BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2, 3
),

listing_fee_summary AS (
    SELECT
        f.financial_year,
        c.channel,
        c.segment,
        SUM(l.fee) AS listing_fees

    FROM sizwe_listing_fees AS l

    INNER JOIN sizwe_customers AS c
        ON l.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON l.period BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2, 3
),

promotion_summary AS (
    SELECT
        f.financial_year,
        c.channel,
        c.segment,

        SUM(
            p.cost *
            (DATEDIFF(
                LEAST(p.end_date, f.fy_end),
                GREATEST(p.start_date, f.fy_start)
            ) + 1)
            / NULLIF(
                DATEDIFF(p.end_date, p.start_date) + 1, 0
            )
        ) AS promotion_costs

    FROM sizwe_trade_promotions AS p

    INNER JOIN sizwe_customers AS c
        ON p.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON p.start_date <= f.fy_end
        AND p.end_date >= f.fy_start

    GROUP BY 1, 2, 3
),

combined_summary AS (
    SELECT
        s.financial_year,
        s.channel,
        s.segment,
        s.revenue,
        s.cogs,
        s.gross_profit,

        COALESCE(l.listing_fees, 0)
            AS listing_fees,

        COALESCE(p.promotion_costs, 0)
            AS promotion_costs

    FROM sales_summary AS s

    LEFT JOIN listing_fee_summary AS l
        ON s.financial_year = l.financial_year
        AND s.channel = l.channel
        AND s.segment = l.segment

    LEFT JOIN promotion_summary AS p
        ON s.financial_year = p.financial_year
        AND s.channel = p.channel
        AND s.segment = p.segment
)

SELECT
    financial_year,
    channel,
    segment,

    ROUND(revenue, 2) AS revenue,

    ROUND(gross_profit, 2) AS gross_profit,

    ROUND(
        100.0 * gross_profit / NULLIF(revenue, 0), 2
    ) AS gross_margin_pct,

    ROUND(listing_fees, 2) AS listing_fees,

    ROUND(promotion_costs, 2) AS promotion_costs,

    ROUND(listing_fees + promotion_costs, 2)
        AS total_commercial_costs,

    ROUND(
        gross_profit - listing_fees - promotion_costs, 2
    ) AS adjusted_commercial_contribution,

    ROUND(
        100.0 *
        (gross_profit - listing_fees - promotion_costs)
        / NULLIF(revenue, 0), 2
    ) AS adjusted_commercial_margin_pct,

    ROUND(
        100.0 * (listing_fees + promotion_costs)
        / NULLIF(revenue, 0), 2
    ) AS margin_reduction_pp

FROM combined_summary

ORDER BY financial_year, channel, revenue DESC;

-- Notebook cell 124
-- PHASE 3 | 3.4.6 Additional Commercial Costs
-- Identify operating and financing expense accounts.

SELECT
    account_code,
    account_name,
    account_type,
    reporting_line,
    is_active

FROM sizwe_chart_of_accounts

ORDER BY
    account_type,
    reporting_line,
    account_code;

-- Notebook cell 125
-- PHASE 3 | 3.4.6 Servicing and Financing Costs
-- Identify relevant expenditure by account and cost centre.

SELECT
    CASE
        WHEN g.transaction_date < DATE '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    g.account_code,
    a.account_name,
    a.reporting_line,
    g.cost_centre,

    COALESCE(c.description, 'Unmatched')
        AS cost_centre_description,

    COUNT(*) AS transaction_count,

    ROUND(SUM(g.debit), 2) AS total_debits,

    ROUND(SUM(g.credit), 2) AS total_credits,

    ROUND(
        SUM(COALESCE(g.debit, 0)
          - COALESCE(g.credit, 0)), 2
    ) AS net_expense

FROM sizwe_gl_transactions AS g

INNER JOIN sizwe_chart_of_accounts AS a
    ON g.account_code = a.account_code

LEFT JOIN sizwe_cost_centres AS c
    ON g.cost_centre = c.cost_centre

WHERE g.transaction_date BETWEEN DATE '2023-07-01'
                             AND DATE '2025-06-30'

AND g.account_code IN (
    '6000',
    '6200',
    '6210',
    '6220',
    '6300',
    '6310',
    '6520',
    '7000'
)

GROUP BY 1, 2, 3, 4, 5, 6

ORDER BY
    account_code,
    cost_centre,
    financial_year;

-- Notebook cell 126
-- PHASE 3 | 3.4.6 Commercial Cost Reconciliation
-- Investigate GL descriptions and source modules.

SELECT
    CASE
        WHEN transaction_date < DATE '2024-07-01'
            THEN 'FY2024'
        ELSE 'FY2025'
    END AS financial_year,

    account_code,
    source_module,
    description,

    COUNT(*) AS transaction_count,

    ROUND(
        SUM(COALESCE(debit, 0)
          - COALESCE(credit, 0)), 2
    ) AS net_expense

FROM sizwe_gl_transactions

WHERE account_code IN ('6300', '6310')

AND transaction_date BETWEEN DATE '2023-07-01'
                         AND DATE '2025-06-30'

GROUP BY 1, 2, 3, 4

ORDER BY
    account_code,
    financial_year,
    net_expense DESC;

-- Notebook cell 128
-- PHASE 3 | 3.4.7 Channel Contribution
-- Reproducible calculation from underlying source tables.

WITH financial_years AS (
    SELECT 'FY2024' AS financial_year,
           DATE '2023-07-01' AS fy_start,
           DATE '2024-06-30' AS fy_end

    UNION ALL

    SELECT 'FY2025',
           DATE '2024-07-01',
           DATE '2025-06-30'
),

sales_summary AS (
    SELECT
        f.financial_year,
        c.channel,
        SUM(l.line_revenue) AS revenue,
        SUM(l.line_revenue - l.cogs)
            AS gross_profit

    FROM sizwe_sales_lines AS l

    INNER JOIN sizwe_sales_orders AS o
        ON l.order_id = o.order_id

    INNER JOIN sizwe_customers AS c
        ON o.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON o.order_date BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2
),

listing_fees AS (
    SELECT
        f.financial_year,
        c.channel,
        SUM(l.fee) AS listing_fee_cost

    FROM sizwe_listing_fees AS l

    INNER JOIN sizwe_customers AS c
        ON l.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON l.period BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2
),

promotions AS (
    SELECT
        f.financial_year,
        c.channel,

        SUM(
            p.cost *
            (DATEDIFF(
                LEAST(p.end_date, f.fy_end),
                GREATEST(p.start_date, f.fy_start)
            ) + 1)
            / NULLIF(
                DATEDIFF(p.end_date, p.start_date) + 1, 0
            )
        ) AS promotion_cost

    FROM sizwe_trade_promotions AS p

    INNER JOIN sizwe_customers AS c
        ON p.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON p.start_date <= f.fy_end
        AND p.end_date >= f.fy_start

    GROUP BY 1, 2
),

sales_salaries AS (
    SELECT
        f.financial_year,

        CASE
            WHEN g.cost_centre = 'CC-400'
                THEN 'Wholesale'
            WHEN g.cost_centre = 'CC-410'
                THEN 'Subscription'
        END AS channel,

        SUM(
            COALESCE(g.debit, 0)
            - COALESCE(g.credit, 0)
        ) AS sales_salary_cost

    FROM sizwe_gl_transactions AS g

    INNER JOIN financial_years AS f
        ON g.transaction_date
            BETWEEN f.fy_start AND f.fy_end

    WHERE g.account_code = '6000'
    AND g.cost_centre IN ('CC-400', 'CC-410')

    GROUP BY 1, 2
),

combined AS (
    SELECT
        s.financial_year,
        s.channel,
        s.revenue,
        s.gross_profit,

        COALESCE(l.listing_fee_cost, 0)
        + COALESCE(p.promotion_cost, 0)
            AS commercial_costs,

        a.sales_salary_cost

    FROM sales_summary AS s

    LEFT JOIN listing_fees AS l
        ON s.financial_year = l.financial_year
        AND s.channel = l.channel

    LEFT JOIN promotions AS p
        ON s.financial_year = p.financial_year
        AND s.channel = p.channel

    LEFT JOIN sales_salaries AS a
        ON s.financial_year = a.financial_year
        AND s.channel = a.channel
)

SELECT
    financial_year,
    channel,

    ROUND(revenue, 2) AS revenue,

    ROUND(gross_profit, 2) AS gross_profit,

    ROUND(commercial_costs, 2) AS commercial_costs,

    ROUND(sales_salary_cost, 2)
        AS direct_sales_salaries,

    ROUND(
        100.0 * sales_salary_cost
        / NULLIF(revenue, 0), 2
    ) AS sales_salary_pct_revenue,

    ROUND(
        gross_profit
        - commercial_costs
        - sales_salary_cost, 2
    ) AS adjusted_channel_contribution,

    ROUND(
        100.0 *
        (gross_profit
        - commercial_costs
        - sales_salary_cost)
        / NULLIF(revenue, 0), 2
    ) AS adjusted_channel_margin_pct

FROM combined

ORDER BY financial_year, channel;

-- ========================================================================
-- PHASE 4
-- ========================================================================

-- Notebook cell 134
-- Phase 4.2.2: Customer Level Economics by Segment
-- Aggregate at customer level before calculating segment metrics

WITH customer_economics AS (

    SELECT
        CASE
            WHEN MONTH(o.order_date) >= 7
                THEN CONCAT('FY', YEAR(o.order_date) + 1)
            ELSE CONCAT('FY', YEAR(o.order_date))
        END AS financial_year,

        c.channel,
        c.segment,
        c.customer_id,

        COUNT(DISTINCT o.order_id) AS total_orders,

        SUM(l.line_revenue) AS customer_revenue,

        SUM(l.line_revenue - l.cogs) AS customer_gross_profit

    FROM sizwe_sales_orders AS o

    INNER JOIN sizwe_sales_lines AS l
        ON o.order_id = l.order_id

    INNER JOIN sizwe_customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_date >= '2023-07-01'
      AND o.order_date < '2025-07-01'

    GROUP BY 1, 2, 3, 4
)

SELECT
    financial_year,
    channel,
    segment,

    COUNT(*) AS active_customers,

    ROUND(SUM(customer_revenue), 2)
        AS total_revenue,

    ROUND(AVG(customer_revenue), 2)
        AS avg_revenue_per_customer,

    ROUND(PERCENTILE_APPROX(customer_revenue, 0.5), 2)
        AS median_revenue_per_customer,

    ROUND(AVG(customer_gross_profit), 2)
        AS avg_gross_profit_per_customer,

    ROUND(
        100.0 * SUM(customer_gross_profit)
        / NULLIF(SUM(customer_revenue), 0), 2
    ) AS gross_margin_pct,

    ROUND(AVG(total_orders), 2)
        AS avg_orders_per_customer

FROM customer_economics

GROUP BY
    financial_year,
    channel,
    segment

ORDER BY
    financial_year,
    channel,
    avg_revenue_per_customer DESC;

-- Notebook cell 137
-- Phase 4.2.3: Customer Level Adjusted Commercial Contribution

WITH financial_years AS (

    SELECT
        'FY2024' AS financial_year,
        DATE '2023-07-01' AS fy_start,
        DATE '2024-06-30' AS fy_end

    UNION ALL

    SELECT
        'FY2025',
        DATE '2024-07-01',
        DATE '2025-06-30'
),

customer_sales AS (

    SELECT
        f.financial_year,
        c.channel,
        c.segment,
        c.customer_id,

        SUM(l.line_revenue) AS revenue,

        SUM(l.line_revenue - l.cogs)
            AS gross_profit

    FROM sizwe_sales_orders AS o

    INNER JOIN sizwe_sales_lines AS l
        ON o.order_id = l.order_id

    INNER JOIN sizwe_customers AS c
        ON o.customer_id = c.customer_id

    INNER JOIN financial_years AS f
        ON o.order_date BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2, 3, 4
),

listing_costs AS (

    SELECT
        f.financial_year,
        l.customer_id,

        SUM(l.fee) AS listing_fees

    FROM sizwe_listing_fees AS l

    INNER JOIN financial_years AS f
        ON l.period BETWEEN f.fy_start AND f.fy_end

    GROUP BY 1, 2
),

promotion_costs AS (

    SELECT
        f.financial_year,
        p.customer_id,

        SUM(
            p.cost *
            (
                DATEDIFF(
                    LEAST(p.end_date, f.fy_end),
                    GREATEST(p.start_date, f.fy_start)
                ) + 1
            )
            / NULLIF(
                DATEDIFF(p.end_date, p.start_date) + 1,
                0
            )
        ) AS allocated_promotion_cost

    FROM sizwe_trade_promotions AS p

    INNER JOIN financial_years AS f
        ON p.start_date <= f.fy_end
       AND p.end_date >= f.fy_start

    WHERE p.end_date >= p.start_date

    GROUP BY 1, 2
),

customer_contribution AS (

    SELECT
        s.financial_year,
        s.channel,
        s.segment,
        s.customer_id,
        s.revenue,
        s.gross_profit,

        COALESCE(l.listing_fees, 0)
            AS listing_fees,

        COALESCE(p.allocated_promotion_cost, 0)
            AS promotion_costs,

        s.gross_profit
            - COALESCE(l.listing_fees, 0)
            - COALESCE(p.allocated_promotion_cost, 0)
            AS adjusted_contribution

    FROM customer_sales AS s

    LEFT JOIN listing_costs AS l
        ON s.customer_id = l.customer_id
       AND s.financial_year = l.financial_year

    LEFT JOIN promotion_costs AS p
        ON s.customer_id = p.customer_id
       AND s.financial_year = p.financial_year
)

SELECT
    financial_year,
    channel,
    segment,

    COUNT(*) AS active_customers,

    ROUND(SUM(gross_profit), 2)
        AS total_gross_profit,

    ROUND(SUM(listing_fees + promotion_costs), 2)
        AS total_commercial_costs,

    ROUND(AVG(listing_fees + promotion_costs), 2)
        AS avg_commercial_cost_per_customer,

    ROUND(SUM(adjusted_contribution), 2)
        AS total_adjusted_contribution,

    ROUND(AVG(adjusted_contribution), 2)
        AS avg_contribution_per_customer,

    ROUND(
        PERCENTILE_APPROX(adjusted_contribution, 0.5), 2
    ) AS median_contribution_per_customer,

    ROUND(
        100.0 * SUM(adjusted_contribution)
        / NULLIF(SUM(revenue), 0), 2
    ) AS adjusted_margin_pct,

    COUNT(
        CASE WHEN adjusted_contribution < 0 THEN 1 END
    ) AS negative_contribution_customers,

    ROUND(
        100.0 * COUNT(
            CASE WHEN adjusted_contribution < 0 THEN 1 END
        ) / COUNT(*), 2
    ) AS negative_contribution_customer_pct

FROM customer_contribution

GROUP BY
    financial_year,
    channel,
    segment

ORDER BY
    financial_year,
    channel,
    avg_contribution_per_customer DESC;

-- Notebook cell 140
-- Phase 4.3.1: Historical Customer Onboarding Profile

SELECT
    channel,
    segment,

    COUNT(DISTINCT customer_id)
        AS total_customers,

    MIN(onboarded_date)
        AS earliest_onboarding_date,

    MAX(onboarded_date)
        AS latest_onboarding_date,

    COUNT(
        CASE
            WHEN onboarded_date < '2023-07-01'
            THEN 1
        END
    ) AS customers_before_fy2024,

    COUNT(
        CASE
            WHEN onboarded_date >= '2023-07-01'
             AND onboarded_date < '2024-07-01'
            THEN 1
        END
    ) AS fy2024_new_customers,

    COUNT(
        CASE
            WHEN onboarded_date >= '2024-07-01'
             AND onboarded_date < '2025-07-01'
            THEN 1
        END
    ) AS fy2025_new_customers,

    COUNT(
        CASE
            WHEN onboarded_date >= '2025-07-01'
            THEN 1
        END
    ) AS customers_after_fy2025,

    COUNT(
        CASE
            WHEN onboarded_date IS NULL
            THEN 1
        END
    ) AS missing_onboarding_dates

FROM sizwe_customers

GROUP BY
    channel,
    segment

ORDER BY
    channel,
    segment;

-- Notebook cell 141
-- Phase 4.3.1: Customer Onboarding Chronology Validation
-- Identify sales activity preceding recorded onboarding dates

WITH customer_activity AS (

    SELECT
        c.customer_id,
        c.channel,
        c.segment,
        c.onboarded_date,

        MIN(o.order_date) AS first_recorded_order,

        COUNT(DISTINCT o.order_id) AS total_orders,

        COUNT(
            DISTINCT CASE
                WHEN o.order_date < c.onboarded_date
                THEN o.order_id
            END
        ) AS orders_before_onboarding

    FROM sizwe_customers AS c

    LEFT JOIN sizwe_sales_orders AS o
        ON c.customer_id = o.customer_id

    GROUP BY
        c.customer_id,
        c.channel,
        c.segment,
        c.onboarded_date
)

SELECT
    channel,
    segment,

    COUNT(*) AS total_customers,

    COUNT(
        CASE
            WHEN first_recorded_order < onboarded_date
            THEN 1
        END
    ) AS customers_with_pre_onboarding_sales,

    ROUND(
        100.0 * COUNT(
            CASE
                WHEN first_recorded_order < onboarded_date
                THEN 1
            END
        ) / COUNT(*), 2
    ) AS affected_customer_pct,

    SUM(total_orders) AS total_orders,

    SUM(orders_before_onboarding)
        AS total_orders_before_onboarding,

    MAX(
        CASE
            WHEN first_recorded_order < onboarded_date
            THEN DATEDIFF(
                onboarded_date,
                first_recorded_order
            )
        END
    ) AS max_days_before_onboarding

FROM customer_activity

GROUP BY
    channel,
    segment

ORDER BY
    channel,
    segment;

-- Notebook cell 144
-- Phase 4.3.1: Combined Sales Representative Workload
-- Validate shared representative portfolios across channels
-- Include representative names and territories for business interpretation

SELECT
    c.rep_id,
    r.rep_name,
    r.territory,

    COUNT(DISTINCT c.channel)
        AS channels_supported,

    COUNT(DISTINCT CASE
        WHEN c.channel = 'Wholesale'
        THEN c.customer_id
    END) AS wholesale_customers,

    COUNT(DISTINCT CASE
        WHEN c.channel = 'Subscription'
        THEN c.customer_id
    END) AS subscription_customers,

    COUNT(DISTINCT c.customer_id)
        AS total_customers,

    COUNT(DISTINCT CASE
        WHEN c.channel = 'Wholesale'
        THEN o.order_id
    END) AS wholesale_orders,

    COUNT(DISTINCT CASE
        WHEN c.channel = 'Subscription'
        THEN o.order_id
    END) AS subscription_orders,

    COUNT(DISTINCT o.order_id)
        AS total_annual_orders,

    ROUND(
        COUNT(DISTINCT o.order_id) / 12.0, 2
    ) AS avg_monthly_orders,

    ROUND(SUM(l.line_revenue), 2)
        AS total_revenue,

    ROUND(SUM(l.line_revenue - l.cogs), 2)
        AS total_gross_profit

FROM sizwe_customers AS c

LEFT JOIN sizwe_reps AS r
    ON c.rep_id = r.rep_id

INNER JOIN sizwe_sales_orders AS o
    ON c.customer_id = o.customer_id

INNER JOIN sizwe_sales_lines AS l
    ON o.order_id = l.order_id

WHERE o.order_date >= '2024-07-01'
  AND o.order_date < '2025-07-01'

GROUP BY
    c.rep_id,
    r.rep_name,
    r.territory

ORDER BY total_customers DESC;

-- Notebook cell 147
-- Phase 4.3.2: Customer Servicing Intensity
-- FY2025 representative visit coverage and frequency

WITH customer_visits AS (

    SELECT
        c.customer_id,
        c.channel,
        c.segment,

        COUNT(DISTINCT v.visit_id)
            AS annual_visits

    FROM sizwe_customers AS c

    LEFT JOIN sizwe_rep_visits AS v
        ON c.customer_id = v.customer_id
        AND v.visit_date >= '2024-07-01'
        AND v.visit_date < '2025-07-01'

    GROUP BY
        c.customer_id,
        c.channel,
        c.segment
)

SELECT
    channel,
    segment,

    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN annual_visits > 0 THEN 1
        ELSE 0
    END) AS customers_visited,

    SUM(CASE
        WHEN annual_visits = 0 THEN 1
        ELSE 0
    END) AS customers_not_visited,

    ROUND(
        100.0 * SUM(CASE
            WHEN annual_visits > 0 THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS visit_coverage_pct,

    SUM(annual_visits)
        AS total_annual_visits,

    ROUND(AVG(annual_visits), 2)
        AS avg_visits_per_customer,

    PERCENTILE_APPROX(annual_visits, 0.5)
        AS median_visits_per_customer,

    MIN(annual_visits)
        AS min_visits_per_customer,

    MAX(annual_visits)
        AS max_visits_per_customer

FROM customer_visits

GROUP BY
    channel,
    segment

ORDER BY
    channel,
    total_annual_visits DESC;

-- Notebook cell 150
-- Phase 4.3.2: Representative Level Servicing Workload
-- Combine customer portfolios, order volumes and visit activity
-- Aggregate activities separately to prevent duplication

WITH sales_workload AS (

    SELECT
        c.rep_id,

        COUNT(DISTINCT CASE
            WHEN c.channel = 'Wholesale'
            THEN c.customer_id
        END) AS wholesale_customers,

        COUNT(DISTINCT CASE
            WHEN c.channel = 'Subscription'
            THEN c.customer_id
        END) AS subscription_customers,

        COUNT(DISTINCT c.customer_id)
            AS total_customers,

        COUNT(DISTINCT o.order_id)
            AS annual_orders

    FROM sizwe_customers AS c

    INNER JOIN sizwe_sales_orders AS o
        ON c.customer_id = o.customer_id

    WHERE o.order_date >= '2024-07-01'
      AND o.order_date < '2025-07-01'

    GROUP BY c.rep_id
),

visit_workload AS (

    SELECT
        rep_id,

        COUNT(DISTINCT visit_id)
            AS annual_visits,

        COUNT(DISTINCT customer_id)
            AS distinct_customers_visited

    FROM sizwe_rep_visits

    WHERE visit_date >= '2024-07-01'
      AND visit_date < '2025-07-01'

    GROUP BY rep_id
)

SELECT
    r.rep_id,
    r.rep_name,
    r.territory,

    COALESCE(s.wholesale_customers, 0)
        AS wholesale_customers,

    COALESCE(s.subscription_customers, 0)
        AS subscription_customers,

    COALESCE(s.total_customers, 0)
        AS total_customers,

    COALESCE(s.annual_orders, 0)
        AS annual_orders,

    COALESCE(v.annual_visits, 0)
        AS annual_visits,

    COALESCE(v.distinct_customers_visited, 0)
        AS distinct_customers_visited,

    ROUND(
        COALESCE(s.annual_orders, 0) / 12.0, 2
    ) AS avg_monthly_orders,

    ROUND(
        COALESCE(v.annual_visits, 0) / 12.0, 2
    ) AS avg_monthly_visits,

    ROUND(
        COALESCE(v.annual_visits, 0) /
        NULLIF(v.distinct_customers_visited, 0), 2
    ) AS avg_visits_per_visited_customer

FROM sizwe_reps AS r

LEFT JOIN sales_workload AS s
    ON r.rep_id = s.rep_id

LEFT JOIN visit_workload AS v
    ON r.rep_id = v.rep_id

ORDER BY annual_visits DESC;

-- Notebook cell 153
-- Phase 4.3.2: Direct Commercial and Sales Cost Intensity
-- Reuse validated FY2025 results from Phases 3 and 4
-- Historical analytical benchmarks, not marginal costs

WITH channel_costs AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            600,
            14472,
            335426325.02,
            110761966.62,
            7207500.00,
            5978753.69,
            9171344.60
        ),

        (
            'Subscription',
            800,
            9600,
            144573698.33,
            47653800.57,
            0.00,
            0.00,
            3660594.22
        )

    AS t(
        channel,
        active_customers,
        annual_orders,
        revenue,
        gross_profit,
        listing_fees,
        trade_promotions,
        sales_salaries
    )
),

cost_summary AS (

    SELECT
        *,
        listing_fees + trade_promotions
            AS commercial_expenditure,

        listing_fees + trade_promotions + sales_salaries
            AS total_identified_expenditure

    FROM channel_costs
)

SELECT
    channel,
    active_customers,
    annual_orders,
    revenue,
    gross_profit,
    listing_fees,
    trade_promotions,
    sales_salaries,

    ROUND(commercial_expenditure, 2)
        AS commercial_expenditure,

    ROUND(total_identified_expenditure, 2)
        AS total_identified_expenditure,

    ROUND(
        sales_salaries / active_customers, 2
    ) AS sales_salary_per_customer,

    ROUND(
        total_identified_expenditure / active_customers, 2
    ) AS expenditure_per_customer,

    ROUND(
        total_identified_expenditure / annual_orders, 2
    ) AS expenditure_per_order,

    ROUND(
        100.0 * commercial_expenditure / revenue, 2
    ) AS commercial_expenditure_pct_revenue,

    ROUND(
        100.0 * sales_salaries / revenue, 2
    ) AS sales_salary_pct_revenue,

    ROUND(
        100.0 * total_identified_expenditure / revenue, 2
    ) AS total_expenditure_pct_revenue,

    ROUND(
        total_identified_expenditure / revenue, 4
    ) AS expenditure_per_rand_revenue,

    ROUND(
        gross_profit - total_identified_expenditure, 2
    ) AS adjusted_contribution,

    ROUND(
        100.0 *
        (gross_profit - total_identified_expenditure)
        / revenue, 2
    ) AS adjusted_contribution_margin_pct

FROM cost_summary

ORDER BY channel;

-- Notebook cell 156
-- Phase 4.3.2: Distribution Expenditure Classification
-- Establish accounting treatment before cost allocation

SELECT
    a.account_code,
    a.account_name,
    a.account_type,
    a.reporting_line,
    g.cost_centre,

    COUNT(*) AS transaction_count,

    ROUND(SUM(g.debit), 2)
        AS total_debits,

    ROUND(SUM(g.credit), 2)
        AS total_credits,

    ROUND(
        SUM(g.debit) - SUM(g.credit), 2
    ) AS net_expenditure

FROM sizwe_gl_transactions AS g

LEFT JOIN sizwe_chart_of_accounts AS a
    ON g.account_code = a.account_code

WHERE g.transaction_date >= '2024-07-01'
  AND g.transaction_date < '2025-07-01'

  AND g.account_code IN ('6200', '6210', '6220')

GROUP BY
    a.account_code,
    a.account_name,
    a.account_type,
    a.reporting_line,
    g.cost_centre

ORDER BY
    a.account_code,
    g.cost_centre;

-- Notebook cell 159
-- Phase 4.3.2: Activity Based Distribution Cost Allocation
-- Compare order, quantity and revenue based allocation drivers
-- FY2025 shared fuel and vehicle maintenance expenditure

WITH channel_activity AS (

    SELECT
        c.channel,

        COUNT(DISTINCT c.customer_id)
            AS active_customers,

        COUNT(DISTINCT o.order_id)
            AS annual_orders,

        SUM(l.units)
            AS total_units,

        SUM(l.line_revenue)
            AS revenue

    FROM sizwe_sales_orders AS o

    INNER JOIN sizwe_sales_lines AS l
        ON o.order_id = l.order_id

    INNER JOIN sizwe_customers AS c
        ON o.customer_id = c.customer_id

    WHERE o.order_date >= '2024-07-01'
      AND o.order_date < '2025-07-01'

    GROUP BY c.channel
),

allocation_drivers AS (

    SELECT
        *,

        annual_orders * 1.0 /
            SUM(annual_orders) OVER ()
            AS order_share,

        total_units * 1.0 /
            SUM(total_units) OVER ()
            AS quantity_share,

        revenue /
            SUM(revenue) OVER ()
            AS revenue_share

    FROM channel_activity
),

distribution_cost AS (

    SELECT
        SUM(debit) - SUM(credit)
            AS shared_distribution_opex

    FROM sizwe_gl_transactions

    WHERE transaction_date >= '2024-07-01'
      AND transaction_date < '2025-07-01'

      AND cost_centre = 'CC-320'
      AND account_code IN ('6200', '6210')
)

SELECT
    a.channel,
    a.active_customers,
    a.annual_orders,
    a.total_units,

    ROUND(a.revenue, 2)
        AS revenue,

    ROUND(
        a.total_units * 1.0 / a.annual_orders, 2
    ) AS avg_units_per_order,

    ROUND(a.order_share * 100, 2)
        AS order_share_pct,

    ROUND(a.quantity_share * 100, 2)
        AS quantity_share_pct,

    ROUND(a.revenue_share * 100, 2)
        AS revenue_share_pct,

    ROUND(d.shared_distribution_opex, 2)
        AS total_shared_distribution_opex,

    ROUND(
        d.shared_distribution_opex * a.order_share, 2
    ) AS order_based_allocation,

    ROUND(
        d.shared_distribution_opex * a.quantity_share, 2
    ) AS quantity_based_allocation,

    ROUND(
        d.shared_distribution_opex * a.revenue_share, 2
    ) AS revenue_based_allocation

FROM allocation_drivers AS a

CROSS JOIN distribution_cost AS d

ORDER BY a.channel;

-- Notebook cell 162
-- Phase 4.3.2: Distribution Adjusted Channel Contribution
-- Sensitivity analysis using validated FY2025 allocations

WITH channel_economics AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            335426325.02,
            88404368.33,
            4822481.34,
            5625829.30,
            5605444.56
        ),

        (
            'Subscription',
            144573698.33,
            43993206.35,
            3198992.59,
            2395644.63,
            2416029.37
        )

    AS t(
        channel,
        revenue,
        adjusted_contribution,
        order_based_allocation,
        quantity_based_allocation,
        revenue_based_allocation
    )
),

allocation_scenarios AS (

    SELECT
        channel,
        revenue,
        adjusted_contribution,
        'Base Case - Quantity' AS scenario,
        quantity_based_allocation AS distribution_cost

    FROM channel_economics

    UNION ALL

    SELECT
        channel,
        revenue,
        adjusted_contribution,
        'Alternative 1 - Orders' AS scenario,
        order_based_allocation AS distribution_cost

    FROM channel_economics

    UNION ALL

    SELECT
        channel,
        revenue,
        adjusted_contribution,
        'Alternative 2 - Revenue' AS scenario,
        revenue_based_allocation AS distribution_cost

    FROM channel_economics
),

contribution_analysis AS (

    SELECT
        *,

        adjusted_contribution - distribution_cost
            AS distribution_adjusted_contribution,

        100.0 *
        (adjusted_contribution - distribution_cost)
        / revenue
            AS distribution_adjusted_margin_pct

    FROM allocation_scenarios
)

SELECT
    scenario,
    channel,
    revenue,
    adjusted_contribution,

    ROUND(
        100.0 * adjusted_contribution / revenue, 2
    ) AS original_contribution_margin_pct,

    distribution_cost,

    ROUND(
        100.0 * distribution_cost / revenue, 2
    ) AS distribution_cost_pct_revenue,

    ROUND(
        distribution_adjusted_contribution, 2
    ) AS distribution_adjusted_contribution,

    ROUND(
        distribution_adjusted_margin_pct, 2
    ) AS distribution_adjusted_margin_pct,

    ROUND(

        MAX(
            CASE WHEN channel = 'Subscription'
            THEN distribution_adjusted_margin_pct END
        ) OVER (PARTITION BY scenario)

        -

        MAX(
            CASE WHEN channel = 'Wholesale'
            THEN distribution_adjusted_margin_pct END
        ) OVER (PARTITION BY scenario),

        4

    ) AS subscription_margin_advantage_pp

FROM contribution_analysis

ORDER BY
    CASE scenario
        WHEN 'Base Case - Quantity' THEN 1
        WHEN 'Alternative 1 - Orders' THEN 2
        WHEN 'Alternative 2 - Revenue' THEN 3
    END,
    channel;

-- Notebook cell 166
-- Phase 4.3.3: Receivables Funding Intensity
-- Historical FY2025 benchmarks from Phase 3
-- Estimate receivables funding per rand of annual revenue

WITH channel_receivables AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            335426325.02,
            87848227.20,
            25902697.80
        ),

        (
            'Subscription',
            144573698.33,
            751178.89,
            0.00
        )

    AS t(
        channel,
        annual_revenue,
        outstanding_receivables,
        overdue_receivables
    )
),

funding_intensity AS (

    SELECT
        *,

        outstanding_receivables / annual_revenue
            AS receivables_funding_ratio,

        overdue_receivables / annual_revenue
            AS overdue_funding_ratio

    FROM channel_receivables
)

SELECT
    channel,
    annual_revenue,
    outstanding_receivables,
    overdue_receivables,

    ROUND(
        receivables_funding_ratio * 100, 2
    ) AS receivables_pct_revenue,

    ROUND(
        overdue_funding_ratio * 100, 2
    ) AS overdue_pct_revenue,

    ROUND(
        receivables_funding_ratio, 4
    ) AS receivables_per_rand_revenue,

    ROUND(
        receivables_funding_ratio * 365, 2
    ) AS year_end_receivables_days_proxy,

    ROUND(
        receivables_funding_ratio * 1000000, 2
    ) AS funding_per_1m_additional_revenue,

    ROUND(
        receivables_funding_ratio * 5000000, 2
    ) AS funding_per_5m_additional_revenue

FROM funding_intensity

ORDER BY channel;

-- Notebook cell 169
-- Phase 4.3.3: Receivables Financing Cost Sensitivity
-- Illustrative annual financing rates: 8%, 12%, 16%
-- Historical FY2025 receivables funding benchmarks

WITH channel_receivables AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            335426325.02,
            87848227.20
        ),

        (
            'Subscription',
            144573698.33,
            751178.89
        )

    AS t(
        channel,
        annual_revenue,
        outstanding_receivables
    )
),

financing_scenarios AS (

    SELECT *
    FROM VALUES

        ('Low Financing Cost', 0.08),
        ('Base Case', 0.12),
        ('High Financing Cost', 0.16)

    AS t(
        scenario,
        annual_financing_rate
    )
),

financing_analysis AS (

    SELECT
        c.channel,
        c.annual_revenue,
        c.outstanding_receivables,

        c.outstanding_receivables / c.annual_revenue
            AS receivables_funding_ratio,

        s.scenario,
        s.annual_financing_rate,

        c.outstanding_receivables * s.annual_financing_rate
            AS estimated_annual_financing_cost

    FROM channel_receivables AS c

    CROSS JOIN financing_scenarios AS s
)

SELECT
    scenario,
    channel,
    annual_revenue,
    outstanding_receivables,

    ROUND(
        annual_financing_rate * 100, 2
    ) AS financing_rate_pct,

    ROUND(
        receivables_funding_ratio * 100, 2
    ) AS receivables_pct_revenue,

    ROUND(
        estimated_annual_financing_cost, 2
    ) AS estimated_annual_financing_cost,

    ROUND(
        100.0 * estimated_annual_financing_cost
        / annual_revenue, 4
    ) AS financing_cost_pct_revenue,

    ROUND(
        estimated_annual_financing_cost
        / annual_revenue, 6
    ) AS financing_cost_per_rand_revenue,

    ROUND(
        receivables_funding_ratio
        * 1000000
        * annual_financing_rate, 2
    ) AS financing_cost_per_1m_additional_revenue,

    ROUND(
        receivables_funding_ratio
        * 5000000
        * annual_financing_rate, 2
    ) AS financing_cost_per_5m_additional_revenue

FROM financing_analysis

ORDER BY
    annual_financing_rate,
    channel;

-- Notebook cell 172
-- Phase 4.3.3: Financing-Adjusted Channel Contribution
-- Integrate commercial, distribution and financing economics
-- Quantity-based distribution allocation
-- Financing sensitivity: 8%, 12%, 16%

WITH channel_economics AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            335426325.02,
            110761966.62,
            22357598.29,
            5625829.30,
            87848227.20
        ),

        (
            'Subscription',
            144573698.33,
            47653800.57,
            3660594.22,
            2395644.63,
            751178.89
        )

    AS t(
        channel,
        annual_revenue,
        gross_profit,
        commercial_sales_expenditure,
        allocated_distribution_cost,
        outstanding_receivables
    )
),

financing_scenarios AS (

    SELECT *
    FROM VALUES

        ('Low Financing Cost', 0.08),
        ('Base Case', 0.12),
        ('High Financing Cost', 0.16)

    AS t(
        scenario,
        annual_financing_rate
    )
),

contribution_analysis AS (

    SELECT
        c.*,
        s.scenario,
        s.annual_financing_rate,

        c.gross_profit
        - c.commercial_sales_expenditure
            AS adjusted_commercial_contribution,

        c.gross_profit
        - c.commercial_sales_expenditure
        - c.allocated_distribution_cost
            AS distribution_adjusted_contribution,

        c.outstanding_receivables
        * s.annual_financing_rate
            AS estimated_financing_cost

    FROM channel_economics AS c

    CROSS JOIN financing_scenarios AS s
),

economic_contribution AS (

    SELECT
        *,

        distribution_adjusted_contribution
        - estimated_financing_cost
            AS financing_adjusted_contribution,

        100.0 *
        (
            distribution_adjusted_contribution
            - estimated_financing_cost
        ) / annual_revenue
            AS financing_adjusted_margin_pct

    FROM contribution_analysis
)

SELECT
    scenario,
    channel,

    ROUND(
        annual_financing_rate * 100, 2
    ) AS financing_rate_pct,

    annual_revenue,
    gross_profit,

    ROUND(
        100.0 * gross_profit / annual_revenue, 2
    ) AS gross_margin_pct,

    commercial_sales_expenditure,
    adjusted_commercial_contribution,
    allocated_distribution_cost,
    distribution_adjusted_contribution,

    ROUND(
        100.0 * distribution_adjusted_contribution
        / annual_revenue, 2
    ) AS distribution_adjusted_margin_pct,

    ROUND(
        estimated_financing_cost, 2
    ) AS estimated_financing_cost,

    ROUND(
        commercial_sales_expenditure
        + allocated_distribution_cost
        + estimated_financing_cost, 2
    ) AS total_identified_economic_cost,

    ROUND(
        100.0 *
        (
            commercial_sales_expenditure
            + allocated_distribution_cost
            + estimated_financing_cost
        ) / annual_revenue, 4
    ) AS economic_cost_pct_revenue,

    ROUND(
        financing_adjusted_contribution, 2
    ) AS financing_adjusted_contribution,

    ROUND(
        financing_adjusted_margin_pct, 2
    ) AS financing_adjusted_margin_pct,

    ROUND(
        financing_adjusted_contribution
        / annual_revenue, 4
    ) AS economic_contribution_per_rand,

    ROUND(

        MAX(
            CASE WHEN channel = 'Subscription'
            THEN financing_adjusted_margin_pct END
        ) OVER (PARTITION BY scenario)

        -

        MAX(
            CASE WHEN channel = 'Wholesale'
            THEN financing_adjusted_margin_pct END
        ) OVER (PARTITION BY scenario),

        4

    ) AS subscription_margin_advantage_pp

FROM economic_contribution

ORDER BY
    annual_financing_rate,
    channel;

-- Notebook cell 175
-- Phase 4.3.3: Revenue Reallocation and Capital Release
-- Constant total company revenue
-- Revenue shifted from Wholesale to Subscription
-- Base-case annual financing rate: 12%

WITH channel_economics AS (

    SELECT *
    FROM VALUES

        (
            'Wholesale',
            335426325.02,
            82778539.03,
            87848227.20
        ),

        (
            'Subscription',
            144573698.33,
            41597561.72,
            751178.89
        )

    AS t(
        channel,
        annual_revenue,
        distribution_adjusted_contribution,
        outstanding_receivables
    )
),

channel_ratios AS (

    SELECT
        channel,
        annual_revenue,

        distribution_adjusted_contribution
        / annual_revenue
            AS contribution_margin,

        outstanding_receivables
        / annual_revenue
            AS receivables_funding_ratio

    FROM channel_economics
),

channel_comparison AS (

    SELECT

        w.annual_revenue AS wholesale_revenue,
        s.annual_revenue AS subscription_revenue,

        w.contribution_margin AS wholesale_margin,
        s.contribution_margin AS subscription_margin,

        w.receivables_funding_ratio
            AS wholesale_funding_ratio,

        s.receivables_funding_ratio
            AS subscription_funding_ratio,

        s.contribution_margin
        - w.contribution_margin
            AS contribution_margin_difference,

        w.receivables_funding_ratio
        - s.receivables_funding_ratio
            AS funding_ratio_difference

    FROM channel_ratios AS w

    CROSS JOIN channel_ratios AS s

    WHERE w.channel = 'Wholesale'
      AND s.channel = 'Subscription'
),

reallocation_scenarios AS (

    SELECT *
    FROM VALUES

        ('Conservative', 5000000),
        ('Moderate', 10000000),
        ('Expansion', 20000000)

    AS t(
        scenario,
        revenue_reallocated
    )
),

model_assumptions AS (

    SELECT 0.12 AS annual_financing_rate
),

scenario_analysis AS (

    SELECT
        r.scenario,
        r.revenue_reallocated,

        c.wholesale_revenue,
        c.subscription_revenue,

        c.wholesale_revenue
        - r.revenue_reallocated
            AS revised_wholesale_revenue,

        c.subscription_revenue
        + r.revenue_reallocated
            AS revised_subscription_revenue,

        r.revenue_reallocated
        * c.wholesale_margin
            AS wholesale_contribution_forgone,

        r.revenue_reallocated
        * c.subscription_margin
            AS subscription_contribution_generated,

        r.revenue_reallocated
        * c.contribution_margin_difference
            AS annual_contribution_improvement,

        r.revenue_reallocated
        * c.wholesale_funding_ratio
            AS wholesale_funding_released,

        r.revenue_reallocated
        * c.subscription_funding_ratio
            AS subscription_funding_required,

        r.revenue_reallocated
        * c.funding_ratio_difference
            AS net_receivables_capital_release,

        a.annual_financing_rate

    FROM reallocation_scenarios AS r

    CROSS JOIN channel_comparison AS c

    CROSS JOIN model_assumptions AS a
)

SELECT
    scenario,
    revenue_reallocated,

    ROUND(
        100.0 * revenue_reallocated
        / wholesale_revenue, 2
    ) AS wholesale_revenue_reduction_pct,

    ROUND(
        100.0 * revenue_reallocated
        / subscription_revenue, 2
    ) AS subscription_revenue_growth_pct,

    ROUND(
        revised_wholesale_revenue, 2
    ) AS revised_wholesale_revenue,

    ROUND(
        revised_subscription_revenue, 2
    ) AS revised_subscription_revenue,

    ROUND(
        revised_wholesale_revenue
        + revised_subscription_revenue, 2
    ) AS revised_total_company_revenue,

    ROUND(
        100.0 * revised_subscription_revenue
        / (
            revised_wholesale_revenue
            + revised_subscription_revenue
        ), 2
    ) AS revised_subscription_revenue_share_pct,

    ROUND(
        wholesale_contribution_forgone, 2
    ) AS wholesale_contribution_forgone,

    ROUND(
        subscription_contribution_generated, 2
    ) AS subscription_contribution_generated,

    ROUND(
        annual_contribution_improvement, 2
    ) AS annual_contribution_improvement,

    ROUND(
        wholesale_funding_released, 2
    ) AS wholesale_funding_released,

    ROUND(
        subscription_funding_required, 2
    ) AS subscription_funding_required,

    ROUND(
        net_receivables_capital_release, 2
    ) AS net_receivables_capital_release,

    ROUND(
        annual_financing_rate * 100, 2
    ) AS financing_rate_pct,

    ROUND(
        net_receivables_capital_release
        * annual_financing_rate, 2
    ) AS annual_economic_financing_cost_reduction,

    ROUND(
        annual_contribution_improvement
        + net_receivables_capital_release
        * annual_financing_rate, 2
    ) AS annual_economic_contribution_improvement

FROM scenario_analysis

ORDER BY revenue_reallocated;

-- Notebook cell 179
-- Phase 4.4.2: Customer Growth and Operational Requirements
-- FY2025 Subscription operating benchmarks

WITH historical_benchmarks AS (

    SELECT
        144573698.33 AS annual_revenue,
        800 AS active_customers,
        9600 AS annual_orders,
        767069 AS annual_units,
        18 AS sales_representatives
),

operating_ratios AS (

    SELECT
        *,

        annual_revenue / active_customers
            AS revenue_per_customer,

        annual_orders / active_customers
            AS orders_per_customer,

        annual_units / active_customers
            AS units_per_customer

    FROM historical_benchmarks
),

growth_scenarios AS (

    SELECT *
    FROM VALUES

        ('Conservative', 5000000),
        ('Moderate', 10000000),
        ('Expansion', 20000000)

    AS t(
        scenario,
        additional_revenue
    )
),

growth_requirements AS (

    SELECT
        s.*,
        b.*,

        s.additional_revenue / b.revenue_per_customer
            AS additional_customer_equivalents

    FROM growth_scenarios AS s

    CROSS JOIN operating_ratios AS b
)

SELECT
    scenario,
    additional_revenue,

    ROUND(
        100.0 * additional_revenue / annual_revenue, 2
    ) AS revenue_growth_pct,

    ROUND(
        revenue_per_customer, 2
    ) AS historical_revenue_per_customer,

    ROUND(
        additional_customer_equivalents, 2
    ) AS additional_customer_equivalents,

    CEIL(
        additional_customer_equivalents
    ) AS additional_customers_required,

    active_customers
    + CEIL(additional_customer_equivalents)
        AS projected_customer_base,

    CEIL(additional_customer_equivalents)
    * orders_per_customer
        AS additional_annual_orders,

    CEIL(
        CEIL(additional_customer_equivalents)
        * units_per_customer
    ) AS additional_annual_units,

    ROUND(
        CEIL(additional_customer_equivalents)
        / sales_representatives, 2
    ) AS additional_customers_per_rep,

    ROUND(
        CEIL(additional_customer_equivalents)
        * orders_per_customer
        / sales_representatives / 12, 2
    ) AS additional_monthly_orders_per_rep,

    ROUND(
        (
            active_customers
            + CEIL(additional_customer_equivalents)
        ) / sales_representatives, 2
    ) AS projected_subscription_customers_per_rep

FROM growth_requirements

ORDER BY additional_revenue;

-- Notebook cell 182
-- Phase 4.4.3: Conditional Growth Ceiling
-- Customer acquisition timing and operational requirements

WITH historical_benchmarks AS (

    SELECT
        144573698.33 AS subscription_revenue,
        800 AS subscription_customers,
        9600 AS subscription_orders,
        767069 AS subscription_units,

        335426325.02 AS wholesale_revenue,
        14472 AS wholesale_orders,
        1801352 AS wholesale_units,

        18 AS sales_representatives
),

model_assumptions AS (

    SELECT
        5 AS new_customers_per_rep,
        0.50 AS first_year_revenue_factor
),

growth_scenarios AS (

    SELECT *
    FROM VALUES

        ('Conservative', 5000000),
        ('Moderate', 10000000),
        ('Expansion', 20000000)

    AS t(
        scenario,
        revenue_reallocated
    )
),

capacity_analysis AS (

    SELECT
        s.*,
        b.*,
        a.*,

        b.subscription_revenue
        / b.subscription_customers
            AS annual_revenue_per_customer,

        b.sales_representatives
        * a.new_customers_per_rep
            AS annual_acquisition_capacity,

        CAST(s.revenue_reallocated AS DOUBLE)
        * b.subscription_orders
        / b.subscription_revenue
            AS additional_subscription_orders,

        CAST(s.revenue_reallocated AS DOUBLE)
        * b.wholesale_orders
        / b.wholesale_revenue
            AS wholesale_orders_released,

        CAST(s.revenue_reallocated AS DOUBLE)
        * b.subscription_units
        / b.subscription_revenue
            AS additional_subscription_units,

        CAST(s.revenue_reallocated AS DOUBLE)
        * b.wholesale_units
        / b.wholesale_revenue
            AS wholesale_units_released

    FROM growth_scenarios AS s

    CROSS JOIN historical_benchmarks AS b

    CROSS JOIN model_assumptions AS a
)

SELECT
    scenario,
    revenue_reallocated,

    CEIL(
        revenue_reallocated
        / annual_revenue_per_customer
    ) AS full_year_customers_required,

    CEIL(
        revenue_reallocated
        / (
            annual_revenue_per_customer
            * first_year_revenue_factor
        )
    ) AS gradual_acquisition_customers_required,

    annual_acquisition_capacity,

    ROUND(
        annual_acquisition_capacity
        * annual_revenue_per_customer, 2
    ) AS annualised_revenue_ceiling,

    ROUND(
        annual_acquisition_capacity
        * annual_revenue_per_customer
        * first_year_revenue_factor, 2
    ) AS first_year_revenue_ceiling,

    CASE

        WHEN CEIL(
            revenue_reallocated
            / annual_revenue_per_customer
        ) <= annual_acquisition_capacity

        THEN 'Within Assumed Capacity'

        ELSE 'Exceeds Assumed Capacity'

    END AS full_year_feasibility,

    CASE

        WHEN CEIL(
            revenue_reallocated
            / (
                annual_revenue_per_customer
                * first_year_revenue_factor
            )
        ) <= annual_acquisition_capacity

        THEN 'Within Assumed Capacity'

        ELSE 'Exceeds Assumed Capacity'

    END AS first_year_feasibility,

    ROUND(
        additional_subscription_orders, 2
    ) AS additional_subscription_orders,

    ROUND(
        wholesale_orders_released, 2
    ) AS wholesale_orders_released,

    ROUND(
        additional_subscription_orders
        - wholesale_orders_released, 2
    ) AS net_change_in_company_orders,

    ROUND(
        additional_subscription_units, 2
    ) AS additional_subscription_units,

    ROUND(
        wholesale_units_released, 2
    ) AS wholesale_units_released,

    ROUND(
        additional_subscription_units
        - wholesale_units_released, 2
    ) AS net_change_in_company_units

FROM capacity_analysis

ORDER BY revenue_reallocated;

-- Notebook cell 185
-- Phase 4.4.5: Incremental Growth versus Revenue Reallocation
-- Compare alternative strategies at R10 million annualised revenue

WITH assumptions AS (

    SELECT
        10000000.00 AS target_revenue,

        335426325.02 AS wholesale_revenue,
        144573698.33 AS subscription_revenue,

        82778539.03 AS wholesale_contribution,
        41597561.72 AS subscription_contribution,

        87848227.20 AS wholesale_receivables,
        751178.89 AS subscription_receivables,

        14472 AS wholesale_orders,
        9600 AS subscription_orders,

        1801352 AS wholesale_units,
        767069 AS subscription_units,

        800 AS subscription_customers

),

benchmarks AS (

    SELECT
        *,

        wholesale_contribution / wholesale_revenue
            AS wholesale_margin,

        subscription_contribution / subscription_revenue
            AS subscription_margin,

        wholesale_receivables / wholesale_revenue
            AS wholesale_funding_ratio,

        subscription_receivables / subscription_revenue
            AS subscription_funding_ratio

    FROM assumptions

),

strategies AS (

    SELECT
        1 AS strategy_order,
        'Revenue Reallocation' AS strategy,
        target_revenue AS subscription_revenue_change,
        -target_revenue AS wholesale_revenue_change,
        *

    FROM benchmarks

    UNION ALL

    SELECT
        2 AS strategy_order,
        'Incremental Growth' AS strategy,
        target_revenue AS subscription_revenue_change,
        0.00 AS wholesale_revenue_change,
        *

    FROM benchmarks

)

SELECT

    strategy,

    ROUND(
        subscription_revenue_change, 2
    ) AS subscription_revenue_change,

    ROUND(
        wholesale_revenue_change, 2
    ) AS wholesale_revenue_change,

    ROUND(
        subscription_revenue_change
        + wholesale_revenue_change, 2
    ) AS net_company_revenue_change,

    ROUND(
        wholesale_revenue + subscription_revenue
        + subscription_revenue_change
        + wholesale_revenue_change, 2
    ) AS projected_company_revenue,

    CEIL(
        subscription_revenue_change /
        (subscription_revenue / subscription_customers)
    ) AS additional_customers_required,

    ROUND(
        subscription_revenue_change * subscription_margin
        + wholesale_revenue_change * wholesale_margin, 2
    ) AS indicative_annual_operating_benefit,

    ROUND(
        subscription_revenue_change * subscription_funding_ratio
        + wholesale_revenue_change * wholesale_funding_ratio, 2
    ) AS net_receivables_funding_change,

    ROUND(
        subscription_revenue_change *
        (subscription_orders / subscription_revenue)
        + wholesale_revenue_change *
        (wholesale_orders / wholesale_revenue), 2
    ) AS estimated_net_additional_orders,

    ROUND(
        subscription_revenue_change *
        (subscription_units / subscription_revenue)
        + wholesale_revenue_change *
        (wholesale_units / wholesale_revenue), 2
    ) AS estimated_net_additional_units

FROM strategies

ORDER BY strategy_order;

-- Notebook cell 189
-- Phase 4.5.2: Preliminary Investment Returns
-- Revenue reallocation and investment justification

WITH model_inputs AS (

    SELECT
        5000000.00 AS investment_budget,

        41597561.72 / 144573698.33
            AS subscription_contribution_margin,

        82778539.03 / 335426325.02
            AS wholesale_contribution_margin,

        751178.89 / 144573698.33
            AS subscription_funding_ratio,

        87848227.20 / 335426325.02
            AS wholesale_funding_ratio,

        0.12 AS financing_rate,
        0.50 AS first_year_revenue_factor,

        90 * (144573698.33 / 800)
            AS annualised_revenue_ceiling
),

scenarios AS (

    SELECT *
    FROM VALUES
        ('Conservative', 5000000),
        ('Moderate', 10000000),
        ('Expansion', 20000000)

    AS t(scenario, annualised_revenue_target)
),

financial_returns AS (

    SELECT
        s.*,
        m.*,

        annualised_revenue_target
        * first_year_revenue_factor
            AS first_year_revenue,

        annualised_revenue_target
        * (
            subscription_contribution_margin
            - wholesale_contribution_margin
        ) AS annual_operating_benefit,

        annualised_revenue_target
        * (
            wholesale_funding_ratio
            - subscription_funding_ratio
        ) AS potential_capital_release

    FROM scenarios AS s
    CROSS JOIN model_inputs AS m
),

economic_returns AS (

    SELECT
        *,

        potential_capital_release
        * financing_rate
            AS annual_economic_financing_benefit,

        annual_operating_benefit
        + potential_capital_release * financing_rate
            AS annual_economic_benefit

    FROM financial_returns
)

SELECT
    scenario,
    investment_budget,
    annualised_revenue_target,
    first_year_revenue,

    ROUND(
        annual_operating_benefit
        * first_year_revenue_factor, 2
    ) AS first_year_operating_benefit,

    ROUND(
        annual_operating_benefit, 2
    ) AS annual_operating_benefit,

    ROUND(
        potential_capital_release, 2
    ) AS potential_capital_release,

    ROUND(
        annual_economic_financing_benefit, 2
    ) AS annual_economic_financing_benefit,

    ROUND(
        annual_economic_benefit, 2
    ) AS annual_economic_benefit,

    ROUND(
        annual_operating_benefit
        / investment_budget * 100, 2
    ) AS annual_operating_return_pct,

    ROUND(
        annual_economic_benefit
        / investment_budget * 100, 2
    ) AS annual_economic_return_pct,

    ROUND(
        investment_budget
        / NULLIF(annual_operating_benefit, 0), 2
    ) AS simple_operating_payback_years,

    ROUND(
        investment_budget
        / NULLIF(annual_economic_benefit, 0), 2
    ) AS simple_economic_payback_years,

    CASE
        WHEN annualised_revenue_target
            <= annualised_revenue_ceiling
        THEN 'Within Assumed Acquisition Capacity'
        ELSE 'Exceeds Assumed Acquisition Capacity'
    END AS acquisition_feasibility

FROM economic_returns

ORDER BY annualised_revenue_target;

-- Notebook cell 192
-- Phase 4.5.3: Maximum Justifiable Investment
-- Acquisition economics and payback thresholds

WITH model_inputs AS (

    SELECT
        41597561.72 / 144573698.33
            AS subscription_margin,

        82778539.03 / 335426325.02
            AS wholesale_margin,

        751178.89 / 144573698.33
            AS subscription_funding_ratio,

        87848227.20 / 335426325.02
            AS wholesale_funding_ratio,

        144573698.33 / 800
            AS annual_revenue_per_customer,

        0.50 AS first_year_factor,
        90 AS annual_acquisition_capacity,
        5000000 AS available_budget
),

scenarios AS (

    SELECT *
    FROM VALUES
        ('Conservative', 5000000),
        ('Moderate', 10000000),
        ('Expansion', 20000000)
    AS t(scenario, annualised_revenue_target)
),

payback_targets AS (

    SELECT *
    FROM VALUES
        (2),
        (3),
        (5)
    AS t(target_payback_years)
),

financial_benefits AS (

    SELECT
        s.scenario,
        s.annualised_revenue_target,
        p.target_payback_years,
        m.available_budget,
        m.annual_acquisition_capacity,

        CEIL(
            s.annualised_revenue_target
            / m.annual_revenue_per_customer
        ) AS customers_required,

        s.annualised_revenue_target
        * (m.subscription_margin - m.wholesale_margin)
            AS annual_operating_benefit,

        s.annualised_revenue_target
        * (
            m.wholesale_funding_ratio
            - m.subscription_funding_ratio
        ) AS potential_capital_release,

        p.target_payback_years - 1
        + m.first_year_factor
            AS cumulative_revenue_factor

    FROM scenarios AS s
    CROSS JOIN payback_targets AS p
    CROSS JOIN model_inputs AS m
),

investment_thresholds AS (

    SELECT
        *,

        annual_operating_benefit
        * cumulative_revenue_factor
            AS operating_investment_threshold,

        annual_operating_benefit
        * cumulative_revenue_factor
        + potential_capital_release
            AS conditional_cash_threshold

    FROM financial_benefits
)

SELECT
    scenario,
    annualised_revenue_target,
    target_payback_years,
    customers_required,

    ROUND(
        operating_investment_threshold, 2
    ) AS maximum_operating_supported_investment,

    ROUND(
        potential_capital_release, 2
    ) AS potential_capital_release,

    ROUND(
        conditional_cash_threshold, 2
    ) AS maximum_conditional_cash_investment,

    ROUND(
        operating_investment_threshold
        / customers_required, 2
    ) AS operating_budget_per_new_customer,

    ROUND(
        conditional_cash_threshold
        / customers_required, 2
    ) AS conditional_budget_per_new_customer,

    ROUND(
        LEAST(
            available_budget,
            conditional_cash_threshold
        ), 2
    ) AS budget_constrained_investment,

    CASE
        WHEN customers_required
            <= annual_acquisition_capacity
        THEN 'Within Assumed Capacity'
        ELSE 'Exceeds Assumed Capacity'
    END AS acquisition_feasibility

FROM investment_thresholds

ORDER BY
    annualised_revenue_target,
    target_payback_years;

-- Notebook cell 195
-- Phase 4.5.4: Revised Investment Cash Flow Model
-- Five year cash flow and capital release sensitivity

WITH model_inputs AS (

    SELECT
        1000000.00 AS initial_investment,
        10000000.00 AS annualised_revenue_target,
        100000.00 AS annual_recurring_cost,
        0.50 AS first_year_revenue_factor,
        0.12 AS discount_rate,

        41597561.72 / 144573698.33
        - 82778539.03 / 335426325.02
            AS operating_margin_advantage,

        87848227.20 / 335426325.02
        - 751178.89 / 144573698.33
            AS funding_ratio_advantage
),

release_scenarios AS (

    SELECT *
    FROM VALUES
        ('No Capital Release', 0.00),
        ('Partial Capital Release', 0.50),
        ('Full Capital Release', 1.00)

    AS t(scenario, capital_release_factor)
),

model_years AS (

    SELECT EXPLODE(SEQUENCE(0, 5)) AS model_year
),

annual_benefits AS (

    SELECT
        s.scenario,
        s.capital_release_factor,
        y.model_year,
        m.discount_rate,

        CASE
            WHEN y.model_year = 0 THEN 0
            WHEN y.model_year = 1
                THEN m.annualised_revenue_target
                     * m.first_year_revenue_factor
            ELSE m.annualised_revenue_target
        END AS revenue_reallocated,

        CASE
            WHEN y.model_year = 0
                THEN m.initial_investment
            ELSE 0
        END AS investment_expenditure,

        CASE
            WHEN y.model_year = 0 THEN 0
            ELSE m.annual_recurring_cost
        END AS recurring_operating_cost,

        CASE
            WHEN y.model_year IN (1, 2)
                THEN m.annualised_revenue_target
                     * m.funding_ratio_advantage
                     * s.capital_release_factor / 2
            ELSE 0
        END AS realised_capital_release,

        m.operating_margin_advantage

    FROM release_scenarios AS s
    CROSS JOIN model_years AS y
    CROSS JOIN model_inputs AS m
),

cash_flows AS (

    SELECT
        *,

        revenue_reallocated
        * operating_margin_advantage
            AS gross_operating_benefit,

        revenue_reallocated
        * operating_margin_advantage
        - recurring_operating_cost
        - investment_expenditure
        + realised_capital_release
            AS net_cash_flow

    FROM annual_benefits
),

cumulative_returns AS (

    SELECT
        *,

        SUM(net_cash_flow) OVER (
            PARTITION BY scenario
            ORDER BY model_year
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_cash_flow,

        net_cash_flow
        / POWER(1 + discount_rate, model_year)
            AS discounted_cash_flow

    FROM cash_flows
)

SELECT
    scenario,
    model_year,

    ROUND(revenue_reallocated, 2)
        AS revenue_reallocated,

    ROUND(investment_expenditure, 2)
        AS investment_expenditure,

    ROUND(gross_operating_benefit, 2)
        AS gross_operating_benefit,

    ROUND(recurring_operating_cost, 2)
        AS recurring_operating_cost,

    ROUND(realised_capital_release, 2)
        AS realised_capital_release,

    ROUND(net_cash_flow, 2)
        AS net_cash_flow,

    ROUND(cumulative_cash_flow, 2)
        AS cumulative_cash_flow,

    ROUND(discounted_cash_flow, 2)
        AS discounted_cash_flow

FROM cumulative_returns

ORDER BY capital_release_factor, model_year;

-- Notebook cell 199
-- Phase 4.6: Investment Sensitivity Analysis
-- Combined downside, base case and upside scenarios

WITH historical_inputs AS (

    SELECT
        1000000.00 AS initial_investment,
        0.12 AS discount_rate,
        0.50 AS first_year_factor,

        41597561.72 / 144573698.33
        - 82778539.03 / 335426325.02
            AS historical_margin_advantage,

        87848227.20 / 335426325.02
        - 751178.89 / 144573698.33
            AS funding_ratio_advantage,

        144573698.33 / 800
            AS annual_revenue_per_customer
),

scenarios AS (

    SELECT *
    FROM VALUES

        ('Downside', 5000000, 0.75, 150000, 0.00),
        ('Base Case', 10000000, 1.00, 100000, 0.50),
        ('Upside', 15000000, 1.00, 75000, 1.00)

    AS t(
        scenario,
        annualised_revenue,
        margin_retention_factor,
        annual_recurring_cost,
        capital_release_factor
    )
),

model_years AS (

    SELECT EXPLODE(SEQUENCE(0, 5)) AS model_year
),

annual_cash_flows AS (

    SELECT
        s.scenario,
        s.annualised_revenue,
        s.margin_retention_factor,
        s.annual_recurring_cost,
        s.capital_release_factor,
        y.model_year,
        h.initial_investment,
        h.discount_rate,

        CEIL(
            s.annualised_revenue
            / h.annual_revenue_per_customer
        ) AS customers_required,

        CASE
            WHEN y.model_year = 0 THEN 0
            WHEN y.model_year = 1
                THEN s.annualised_revenue
                     * h.first_year_factor
            ELSE s.annualised_revenue
        END AS revenue_reallocated,

        h.historical_margin_advantage
        * s.margin_retention_factor
            AS adjusted_margin_advantage,

        CASE
            WHEN y.model_year IN (1, 2)
                THEN s.annualised_revenue
                     * h.funding_ratio_advantage
                     * s.capital_release_factor / 2
            ELSE 0
        END AS capital_released

    FROM scenarios AS s
    CROSS JOIN model_years AS y
    CROSS JOIN historical_inputs AS h
),

net_returns AS (

    SELECT
        *,

        CASE
            WHEN model_year = 0
                THEN -initial_investment
            ELSE revenue_reallocated
                 * adjusted_margin_advantage
                 - annual_recurring_cost
                 + capital_released
        END AS net_cash_flow

    FROM annual_cash_flows
),

cumulative_returns AS (

    SELECT
        *,

        SUM(net_cash_flow) OVER (
            PARTITION BY scenario
            ORDER BY model_year
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_cash_flow,

        net_cash_flow
        / POWER(1 + discount_rate, model_year)
            AS discounted_cash_flow

    FROM net_returns
)

SELECT
    scenario,
    annualised_revenue,
    customers_required,

    ROUND(
        adjusted_margin_advantage * 100, 4
    ) AS operating_margin_advantage_pct,

    annual_recurring_cost,

    ROUND(
        capital_release_factor * 100, 2
    ) AS capital_release_realisation_pct,

    ROUND(
        SUM(capital_released), 2
    ) AS total_capital_released,

    ROUND(
        SUM(net_cash_flow), 2
    ) AS five_year_cumulative_cash_flow,

    ROUND(
        SUM(discounted_cash_flow), 2
    ) AS five_year_npv,

    ROUND(
        SUM(net_cash_flow)
        / MAX(initial_investment) * 100, 2
    ) AS five_year_net_return_pct,

    COALESCE(
        CAST(
            MIN(
                CASE
                    WHEN cumulative_cash_flow >= 0
                    THEN model_year
                END
            ) AS STRING
        ),
        'Not Achieved'
    ) AS payback_year

FROM cumulative_returns

GROUP BY
    scenario,
    annualised_revenue,
    customers_required,
    adjusted_margin_advantage,
    annual_recurring_cost,
    capital_release_factor

ORDER BY annualised_revenue;
