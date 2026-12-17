with source as (

    select * from {{ source('btwl_order_service', 'quotes') }}

),

renamed as (

    select
        quote_id,
        customer_id,
        rate_card_id,
        origin_zone,
        destination_zone,
        chargeable_weight_kg,
        upper(currency) as currency,
        {{ minor_to_major('quoted_amount_minor') }} as quoted_amount,
        lower(status) as quote_status,
        cast(created_at as timestamp_ntz) as created_at,
        cast(expires_at as timestamp_ntz) as expires_at,
        _loaded_at as loaded_at

    from source

)

select * from renamed
