{#
    Issued invoices, one row per invoice, with amounts in the invoice currency and the reporting
    currency. Revenue is the amount before tax of invoices that are not void.
#}
select
    invoice_id,
    invoice_number,
    order_id,
    customer_id,
    currency,
    invoice_status,
    is_void,
    issued_at,
    issued_date,
    due_date,
    paid_at,
    cast(paid_at as date) as paid_date,
    net_amount,
    tax_amount,
    gross_amount,
    credit_memo_count,
    credited_net_amount,
    credited_gross_amount,
    rate_to_reporting,
    net_amount_reporting,
    tax_amount_reporting,
    gross_amount_reporting,
    case when is_void then 0 else net_amount_reporting end as revenue_amount_reporting

from {{ ref('int_invoices__credited') }}
