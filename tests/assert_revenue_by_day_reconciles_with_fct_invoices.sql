-- revenue_by_day's invoiced revenue adds up to the revenue in fct_invoices, to the cent.
-- Returns one row with both totals when they differ.
{{ config(tags=['finance']) }}

with by_day as (

    select coalesce(sum(invoiced_revenue), 0) as total
    from {{ ref('revenue_by_day') }}

),

by_invoice as (

    select coalesce(sum(revenue_amount_reporting), 0) as total
    from {{ ref('fct_invoices') }}

)

select
    by_day.total as revenue_by_day_total,
    by_invoice.total as fct_invoices_total
from by_day
cross join by_invoice
where abs(by_day.total - by_invoice.total) >= 0.01
