{#
    Issued invoices (drafts left out) with their approved credit memos and the day's rate to the
    reporting currency. One row per invoice.
#}
with invoices as (

    select * from {{ ref('stg_billing_service__invoices') }}
    where invoice_status != 'draft'

),

approved_credits as (

    select
        invoice_id,
        count(*) as credit_memo_count,
        sum(credit_net_amount) as credited_net_amount,
        sum(credit_gross_amount) as credited_gross_amount
    from {{ ref('stg_billing_service__credit_memos') }}
    where credit_memo_status = 'approved'
    group by invoice_id

),

fx as (

    select * from {{ ref('int_fx_rates__daily') }}

)

select
    invoices.invoice_id,
    invoices.invoice_number,
    invoices.order_id,
    invoices.customer_id,
    invoices.currency,
    invoices.invoice_status,
    invoices.invoice_status = 'void' as is_void,
    invoices.issued_at,
    cast(invoices.issued_at as date) as issued_date,
    invoices.due_date,
    invoices.paid_at,
    invoices.net_amount,
    invoices.tax_amount,
    invoices.gross_amount,
    coalesce(approved_credits.credit_memo_count, 0) as credit_memo_count,
    coalesce(approved_credits.credited_net_amount, 0) as credited_net_amount,
    coalesce(approved_credits.credited_gross_amount, 0) as credited_gross_amount,
    fx.rate_to_reporting,
    {{ to_reporting_currency('invoices.net_amount') }} as net_amount_reporting,
    {{ to_reporting_currency('invoices.tax_amount') }} as tax_amount_reporting,
    {{ to_reporting_currency('invoices.gross_amount') }} as gross_amount_reporting,
    {{ to_reporting_currency('coalesce(approved_credits.credited_gross_amount, 0)') }}
        as credited_gross_amount_reporting

from invoices
left join approved_credits
    on invoices.invoice_id = approved_credits.invoice_id
left join fx
    on
        invoices.currency = fx.currency
        and cast(invoices.issued_at as date) = fx.rate_date
