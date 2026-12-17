with source as (

    select * from {{ source('btwl_billing_service', 'invoices') }}

),

renamed as (

    select
        invoice_id,
        invoice_number,
        order_id,
        customer_id,
        upper(currency) as currency,
        {{ minor_to_major('net_amount_minor') }} as net_amount,
        {{ minor_to_major('tax_amount_minor') }} as tax_amount,
        {{ minor_to_major('gross_amount_minor') }} as gross_amount,
        lower(status) as invoice_status,
        cast(issued_at as timestamp_ntz) as issued_at,
        cast(due_date as date) as due_date,
        cast(paid_at as timestamp_ntz) as paid_at,
        tollgate_transaction_ref,
        _loaded_at as loaded_at
        -- billing_contact_email is contact data and stays in RAW.

    from source

)

select * from renamed
