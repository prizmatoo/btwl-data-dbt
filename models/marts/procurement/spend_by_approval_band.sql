{#
    Procurement spend per month, approval band and cost centre, in the reporting currency.
    Requested is what was asked for, approved what was approved, ordered what went out on purchase
    orders.
#}
select
    date_trunc(month, submitted_date) as spend_month,
    approval_band,
    cost_centre_code,
    cost_centre_name,
    department,
    '{{ var("reporting_currency") }}' as reporting_currency,
    count(*) as requisition_count,
    count_if(is_approved) as approved_requisition_count,
    sum(requested_amount_reporting) as requested_amount,
    sum(case when is_approved then requested_amount_reporting else 0 end) as approved_amount,
    sum(ordered_amount_reporting) as ordered_amount

from {{ ref('fct_requisitions') }}
group by spend_month, approval_band, cost_centre_code, cost_centre_name, department
