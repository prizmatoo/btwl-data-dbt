with source as (

    select * from {{ source('btwl_inventory_service', 'stock_levels') }}

),

renamed as (

    select
        stock_level_id,
        warehouse_id,
        sku_id,
        on_hand_qty,
        reserved_qty,
        on_hand_qty - reserved_qty as available_qty,
        cast(snapshot_at as timestamp_ntz) as snapshot_at,
        cast(snapshot_at as date) as snapshot_date,
        _loaded_at as loaded_at

    from source

)

select * from renamed
