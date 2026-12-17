with source as (

    select * from {{ source('ravenpost', 'pricing_zones') }}

),

renamed as (

    select
        zone_code,
        zone_name,
        upper(country_code) as country_code,
        _loaded_at as loaded_at

    from source

)

select * from renamed
