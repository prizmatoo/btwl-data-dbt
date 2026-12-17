{#
    Submitted requisitions, one row per requisition, with spend in the reporting currency, the
    approval band and the cost centre.
#}
with requisitions as (

    select * from {{ ref('int_requisitions__spend') }}

),

cost_centres as (

    select * from {{ ref('stg_ledgerline__cost_centres') }}

)

select
    requisitions.requisition_id,
    requisitions.cost_centre_code,
    cost_centres.cost_centre_name,
    cost_centres.department,
    requisitions.supplier_id,
    requisitions.currency,
    requisitions.approval_workflow,
    requisitions.approval_band,
    requisitions.requisition_status,
    requisitions.requisition_status in ('approved', 'ordered') as is_approved,
    requisitions.submitted_at,
    requisitions.submitted_date,
    requisitions.decided_at,
    datediff(hour, requisitions.submitted_at, requisitions.decided_at) as hours_to_decision,
    requisitions.requested_amount,
    requisitions.requested_amount_reporting,
    requisitions.purchase_order_count,
    requisitions.ordered_amount,
    requisitions.ordered_amount_reporting

from requisitions
left join cost_centres
    on requisitions.cost_centre_code = cost_centres.cost_centre_code
