-- Approved credit memos never credit more than the invoice's amount before tax.
-- Returns the invoices credited beyond their value.
{{ config(tags=['finance']) }}

select
    invoice_id,
    net_amount,
    credited_net_amount
from {{ ref('fct_invoices') }}
where credited_net_amount > net_amount
