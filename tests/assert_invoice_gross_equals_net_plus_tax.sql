-- Every invoice's gross amount is its net amount plus TollGate tax, to the cent.
-- Returns the invoices where it is not.
{{ config(tags=['finance']) }}

select
    invoice_id,
    net_amount,
    tax_amount,
    gross_amount
from {{ ref('stg_billing_service__invoices') }}
where abs(gross_amount - (net_amount + tax_amount)) >= 0.01
