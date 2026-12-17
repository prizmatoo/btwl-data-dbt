{#
    Revenue per day in the reporting currency: invoices count on the day they were issued, credit
    memos on the day they were approved. Days without invoices or credits are left out.
#}
with invoiced as (

    select
        issued_date as revenue_date,
        count_if(not is_void) as invoice_count,
        sum(revenue_amount_reporting) as invoiced_revenue,
        sum(case when is_void then 0 else tax_amount_reporting end) as invoiced_tax
    from {{ ref('fct_invoices') }}
    group by issued_date

),

credited as (

    select
        approved_date as revenue_date,
        count(*) as credit_memo_count,
        sum(credit_net_amount_reporting) as credited_revenue
    from {{ ref('fct_credit_memos') }}
    group by approved_date

)

select
    coalesce(invoiced.revenue_date, credited.revenue_date) as revenue_date,
    '{{ var("reporting_currency") }}' as reporting_currency,
    coalesce(invoiced.invoice_count, 0) as invoice_count,
    coalesce(credited.credit_memo_count, 0) as credit_memo_count,
    coalesce(invoiced.invoiced_revenue, 0) as invoiced_revenue,
    coalesce(credited.credited_revenue, 0) as credited_revenue,
    coalesce(invoiced.invoiced_revenue, 0) - coalesce(credited.credited_revenue, 0) as net_revenue,
    coalesce(invoiced.invoiced_tax, 0) as invoiced_tax

from invoiced
full outer join credited
    on invoiced.revenue_date = credited.revenue_date
