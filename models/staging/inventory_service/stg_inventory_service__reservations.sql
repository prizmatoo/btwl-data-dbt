with source as (

    select * from {{ source('btwl_inventory_service', 'reservations') }}

),

renamed as (

    select
        reservation_id,
        order_id,
        order_line_id,
        warehouse_id,
        sku_id,
        quantity,
        lower(status) as reservation_status,
        cast(reserved_at as timestamp_ntz) as reserved_at,
        cast(committed_at as timestamp_ntz) as committed_at,
        cast(released_at as timestamp_ntz) as released_at,
        _loaded_at as loaded_at

    from source

)

select * from renamed
