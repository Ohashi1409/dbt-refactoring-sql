with orders as (
    select * from {{ ref('stg_jaffle_shop__orders') }}
),

customers as (
    select * from {{ ref('stg_jaffle_shop__customers') }}
),

completed_payments as (
    select * from {{ ref('int_payments') }}
),

transformed as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date as order_placed_at,
        orders.order_status,
        completed_payments.orders_count,
        completed_payments.total_amount_paid,
        completed_payments.payment_finalized_date,
        customers.full_name as customer_full_name,
        customers.first_name as customer_first_name,
        customers.last_name as customer_last_name,

        -- global transaction sequencing
        row_number() over (
            order by orders.order_id
        ) as transaction_seq,

        -- customer specific order sequencing
        row_number() over (
            partition by orders.customer_id 
            order by orders.order_id
        ) as customer_sales_seq,

        -- window function replacing customer_orders cte for first order date
        first_value(order_placed_at) over (
            partition by orders.customer_id
            order by order_placed_at
        ) as fdos,

        -- case statement evaluating new vs return orders via window logic
        case 
            when (
                first_value(order_placed_at) over (
                    partition by orders.customer_id
                    order by order_placed_at
                ) = order_placed_at
            )
            then 'new'
            else 'return' 
        end as nvsr,

        -- window function replacing self-join subquery for cumulative clv
        sum(coalesce(total_amount_paid, 0)) over (
            partition by orders.customer_id 
            order by orders.order_id
        ) as customer_lifetime_value

    from orders
    left join completed_payments on orders.order_id = completed_payments.order_id
    left join customers on orders.customer_id = customers.customer_id
)

select * from transformed