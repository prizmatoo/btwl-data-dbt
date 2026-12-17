{#
    Open receivables by age, as of the day the model is built: one row per issued invoice that is
    neither paid nor void, with what is still owed after approved credits and its ageing bucket
    (var invoice_ageing_buckets, days past due).
#}
with open_invoices as (

    select * from {{ ref('fct_invoices') }}
    where invoice_status = 'issued'

),

aged as (

    select
        invoice_id,
        invoice_number,
        order_id,
        customer_id,
        currency,
        issued_date,
        due_date,
        current_date as as_of_date,
        greatest(datediff(day, due_date, current_date), 0) as days_past_due,
        gross_amount - credited_gross_amount as outstanding_amount,
        cast(
            (gross_amount - credited_gross_amount) * rate_to_reporting as number(18, 2)
        ) as outstanding_amount_reporting
    from open_invoices

)

select
    *,
    {{ ageing_bucket('days_past_due') }} as ageing_bucket

from aged
where outstanding_amount > 0
