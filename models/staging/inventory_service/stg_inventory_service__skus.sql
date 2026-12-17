with source as (

    select * from {{ source('btwl_inventory_service', 'skus') }}

),

renamed as (

    select
        sku_id,
        sku_code,
        sku_description,
        lower(unit_of_measure) as unit_of_measure,
        reorder_point,
        is_active,
        cast(created_at as timestamp_ntz) as created_at,
        _loaded_at as loaded_at

    from source

)

select * from renamed
