with raw as (
    select * from {{ source('stripe', 'payment') }}
),

transformed as (

    select 

        id as payment_id,
        orderid as order_id,
        amount as payment_amount,
        paymentmethod as payment_method,
        status as payment_status,
        created,
        _batched_at

    from raw

)

select * from transformed