{#
    Order fulfilment: one row per confirmed order with its shipment timing and on-time flag, for
    the on-time shipment rate and the btwl-console order dashboard.
#}
select
    order_id,
    customer_id,
    origin_warehouse_id,
    destination_zone,
    order_status,
    order_date,
    confirmed_at,
    shipped_at,
    shipped_date,
    promised_ship_date,
    cancelled_at,
    line_count,
    units_ordered,
    is_shipped,
    is_on_time,
    ship_delay_days,
    confirm_to_ship_hours,
    order_status = 'cancelled' as is_cancelled

from {{ ref('int_orders__fulfilment') }}
