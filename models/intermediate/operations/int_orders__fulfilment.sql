{#
    Confirmed orders (drafts left out) with their lines, reservations and shipment timing. An
    order ships on time when it leaves on or before the promised ship date plus the grace days
    (var on_time_grace_days). One row per order.
#}
with orders as (

    select * from {{ ref('stg_order_service__orders') }}
    where order_status != 'draft'

),

lines as (

    select
        order_id,
        count(*) as line_count,
        sum(quantity) as units_ordered
    from {{ ref('stg_order_service__order_lines') }}
    group by order_id

),

reservations as (

    select
        order_id,
        count_if(reservation_status = 'committed') as committed_reservation_count,
        count_if(reservation_status = 'released') as released_reservation_count
    from {{ ref('stg_inventory_service__reservations') }}
    group by order_id

)

select
    orders.order_id,
    orders.customer_id,
    orders.quote_id,
    orders.origin_warehouse_id,
    orders.destination_zone,
    orders.order_status,
    orders.currency,
    orders.order_total,
    cast(orders.created_at as date) as order_date,
    orders.confirmed_at,
    orders.shipped_at,
    cast(orders.shipped_at as date) as shipped_date,
    orders.promised_ship_date,
    orders.cancelled_at,
    coalesce(lines.line_count, 0) as line_count,
    coalesce(lines.units_ordered, 0) as units_ordered,
    coalesce(reservations.committed_reservation_count, 0) as committed_reservation_count,
    coalesce(reservations.released_reservation_count, 0) as released_reservation_count,
    orders.shipped_at is not null as is_shipped,
    case
        when orders.shipped_at is null then null
        when
            cast(orders.shipped_at as date)
            <= dateadd(day, {{ var('on_time_grace_days') }}, orders.promised_ship_date)
            then true
        else false
    end as is_on_time,
    datediff(day, orders.promised_ship_date, cast(orders.shipped_at as date)) as ship_delay_days,
    datediff(hour, orders.confirmed_at, orders.shipped_at) as confirm_to_ship_hours

from orders
left join lines
    on orders.order_id = lines.order_id
left join reservations
    on orders.order_id = reservations.order_id
