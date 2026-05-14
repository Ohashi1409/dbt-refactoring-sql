with staging as (
    select * from {{ ref('stg_stripe__payments') }}
),

transformed as (
    select
        order_id,
        count(order_id) as orders_count, 
        sum(payment_amount) / 100.0 as total_amount_paid,
        max(created) as payment_finalized_date
    from staging
    where payment_status <> 'fail'
    group by 1
)

select * from transformed