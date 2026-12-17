with source as (

    select * from {{ source('btwl_order_service', 'order_lines') }}

),

renamed as (

    select
        order_line_id,
        order_id,
        line_number,
        sku_id,
        quantity,
        upper(currency) as currency,
        {{ minor_to_major('unit_price_minor') }} as unit_price,
        {{ minor_to_major('line_total_minor') }} as line_total,
        _loaded_at as loaded_at

    from source

)

select * from renamed
