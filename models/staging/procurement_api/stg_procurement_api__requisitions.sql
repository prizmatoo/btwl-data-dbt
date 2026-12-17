with source as (

    select * from {{ source('btwl_procurement_api', 'requisitions') }}

),

renamed as (

    select
        requisition_id,
        cost_centre_code,
        supplier_id,
        upper(currency) as currency,
        {{ minor_to_major('amount_minor') }} as requested_amount,
        approval_workflow,
        lower(status) as requisition_status,
        cast(submitted_at as timestamp_ntz) as submitted_at,
        cast(decided_at as timestamp_ntz) as decided_at,
        _loaded_at as loaded_at
        -- requested_by_user_id identifies an employee and stays in RAW.

    from source

)

select * from renamed
