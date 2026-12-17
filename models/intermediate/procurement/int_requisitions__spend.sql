{#
    Submitted requisitions (drafts left out) with the purchase orders raised from them, amounts in
    the reporting currency at the submission day's rate, and the approval band of the requested
    amount. One row per requisition.
#}
with requisitions as (

    select * from {{ ref('stg_procurement_api__requisitions') }}
    where requisition_status != 'draft'

),

purchase_orders as (

    select
        requisition_id,
        count(*) as purchase_order_count,
        sum(ordered_amount) as ordered_amount,
        min(ordered_at) as first_ordered_at
    from {{ ref('stg_procurement_api__purchase_orders') }}
    group by requisition_id

),

fx as (

    select * from {{ ref('int_fx_rates__daily') }}

),

converted as (

    select
        requisitions.requisition_id,
        requisitions.cost_centre_code,
        requisitions.supplier_id,
        requisitions.currency,
        requisitions.approval_workflow,
        requisitions.requisition_status,
        requisitions.submitted_at,
        cast(requisitions.submitted_at as date) as submitted_date,
        requisitions.decided_at,
        requisitions.requested_amount,
        coalesce(purchase_orders.purchase_order_count, 0) as purchase_order_count,
        coalesce(purchase_orders.ordered_amount, 0) as ordered_amount,
        purchase_orders.first_ordered_at,
        {{ to_reporting_currency('requisitions.requested_amount') }} as requested_amount_reporting,
        {{ to_reporting_currency('coalesce(purchase_orders.ordered_amount, 0)') }}
            as ordered_amount_reporting
    from requisitions
    left join purchase_orders
        on requisitions.requisition_id = purchase_orders.requisition_id
    left join fx
        on
            requisitions.currency = fx.currency
            and cast(requisitions.submitted_at as date) = fx.rate_date

)

select
    *,
    {{ approval_band('requested_amount_reporting') }} as approval_band
from converted
