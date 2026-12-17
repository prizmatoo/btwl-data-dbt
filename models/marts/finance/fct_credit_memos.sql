{#
    Approved credit memos, one row per memo, converted at the approval day's rate: a credit is
    booked against revenue on the day it is approved, not on the invoice's day.
#}
with credit_memos as (

    select * from {{ ref('stg_billing_service__credit_memos') }}
    where credit_memo_status = 'approved'

),

fx as (

    select * from {{ ref('int_fx_rates__daily') }}

)

select
    credit_memos.credit_memo_id,
    credit_memos.invoice_id,
    credit_memos.currency,
    credit_memos.reason_code,
    credit_memos.approval_request_id,
    credit_memos.created_at,
    credit_memos.approved_at,
    cast(credit_memos.approved_at as date) as approved_date,
    credit_memos.credit_net_amount,
    credit_memos.credit_tax_amount,
    credit_memos.credit_gross_amount,
    fx.rate_to_reporting,
    {{ to_reporting_currency('credit_memos.credit_net_amount') }} as credit_net_amount_reporting,
    {{ to_reporting_currency('credit_memos.credit_gross_amount') }} as credit_gross_amount_reporting

from credit_memos
left join fx
    on
        credit_memos.currency = fx.currency
        and cast(credit_memos.approved_at as date) = fx.rate_date
