with source as (

    select * from {{ source('ledgerline', 'cost_centres') }}

),

renamed as (

    select
        cost_centre_code,
        cost_centre_name,
        department,
        is_active,
        _loaded_at as loaded_at

    from source

)

select * from renamed
