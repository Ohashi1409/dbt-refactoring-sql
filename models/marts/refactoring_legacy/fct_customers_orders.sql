with 

paid_orders as (
    select * from {{ ref('int_orders') }}
),

-- final cte
final as (

    select

        order_id,
        customer_id,
        order_placed_at,
        order_status,
        total_amount_paid,
        customer_full_name
        customer_first_name,
        customer_last_name,
        customer_lifetime_value
        transaction_seq,
        customer_sales_seq,
        fdos,
        nvsr,
        payment_finalized_date,

    from paid_orders
    
)

-- simple select statement
select * from final
order by order_id