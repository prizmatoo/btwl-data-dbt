with source as (

    select * from {{ source('ravenpost', 'rate_cards') }}

),

renamed as (

    select
        rate_card_id,
        origin_zone,
        destination_zone,
        upper(currency) as currency,
        {{ minor_to_major('base_rate_minor') }} as base_rate,
        {{ minor_to_major('per_kg_rate_minor') }} as per_kg_rate,
        cast(valid_from as date) as valid_from,
        cast(valid_to as date) as valid_to,
        valid_to is null as is_current,
        _loaded_at as loaded_at

    from source

)

select * from renamed
