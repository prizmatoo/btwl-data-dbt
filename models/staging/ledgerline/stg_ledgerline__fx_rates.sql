with source as (

    select * from {{ source('ledgerline', 'fx_rates') }}

),

renamed as (

    select
        cast(rate_date as date) as rate_date,
        upper(from_currency) as from_currency,
        upper(to_currency) as to_currency,
        cast(rate as number(18, 8)) as rate,
        _loaded_at as loaded_at

    from source

)

select * from renamed
