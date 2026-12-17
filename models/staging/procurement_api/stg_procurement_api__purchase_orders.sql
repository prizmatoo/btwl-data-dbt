with source as (

    select * from {{ source('btwl_procurement_api', 'purchase_orders') }}

),

renamed as (

    select
        purchase_order_id,
        requisition_id,
        supplier_id,
        upper(currency) as currency,
        {{ minor_to_major('amount_minor') }} as ordered_amount,
        cast(ordered_at as timestamp_ntz) as ordered_at,
        cast(exported_at as timestamp_ntz) as exported_at,
        _loaded_at as loaded_at

    from source

)

select * from renamed
