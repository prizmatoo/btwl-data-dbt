with source as (

    select * from {{ source('btwl_billing_service', 'credit_memos') }}

),

renamed as (

    select
        credit_memo_id,
        invoice_id,
        upper(currency) as currency,
        {{ minor_to_major('amount_minor') }} as credit_net_amount,
        {{ minor_to_major('tax_amount_minor') }} as credit_tax_amount,
        {{ minor_to_major('amount_minor + tax_amount_minor') }} as credit_gross_amount,
        lower(reason_code) as reason_code,
        lower(status) as credit_memo_status,
        approval_request_id,
        cast(created_at as timestamp_ntz) as created_at,
        cast(approved_at as timestamp_ntz) as approved_at,
        _loaded_at as loaded_at

    from source

)

select * from renamed
