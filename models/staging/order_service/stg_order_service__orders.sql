with source as (

    select * from {{ source('btwl_order_service', 'orders') }}

),

renamed as (

    select
        order_id,
        customer_id,
        quote_id,
        lower(status) as order_status,
        upper(currency) as currency,
        {{ minor_to_major('order_total_minor') }} as order_total,
        origin_warehouse_id,
        destination_zone,
        cast(promised_ship_date as date) as promised_ship_date,
        cast(created_at as timestamp_ntz) as created_at,
        cast(confirmed_at as timestamp_ntz) as confirmed_at,
        cast(shipped_at as timestamp_ntz) as shipped_at,
        cast(cancelled_at as timestamp_ntz) as cancelled_at,
        _loaded_at as loaded_at
        -- ship_to_contact_email is contact data and stays in RAW.

    from source

)

select * from renamed
