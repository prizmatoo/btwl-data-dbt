with source as (

    select * from {{ source('btwl_inventory_service', 'warehouses') }}

),

renamed as (

    select
        warehouse_id,
        warehouse_code,
        warehouse_name,
        upper(country_code) as country_code,
        pricing_zone,
        is_active,
        _loaded_at as loaded_at

    from source

)

select * from renamed
