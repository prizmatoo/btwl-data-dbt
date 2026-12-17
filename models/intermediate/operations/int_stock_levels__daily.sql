{#
    Daily stock per warehouse and SKU with the SKU's reorder point. A position is out of stock when
    nothing is available (on hand minus reserved is zero or less), and below its reorder point
    when the available quantity is at or under the SKU's reorder point. One row per warehouse, SKU
    and day.
#}
with stock_levels as (

    select * from {{ ref('stg_inventory_service__stock_levels') }}

),

skus as (

    select * from {{ ref('stg_inventory_service__skus') }}

)

select
    md5(
        stock_levels.warehouse_id || '|' || stock_levels.sku_id || '|' || stock_levels.snapshot_date
    ) as stock_position_id,
    stock_levels.warehouse_id,
    stock_levels.sku_id,
    stock_levels.snapshot_date,
    stock_levels.on_hand_qty,
    stock_levels.reserved_qty,
    stock_levels.available_qty,
    skus.reorder_point,
    stock_levels.available_qty <= 0 as is_stock_out,
    stock_levels.available_qty <= skus.reorder_point as is_below_reorder_point,
    stock_levels.loaded_at

from stock_levels
inner join skus
    on stock_levels.sku_id = skus.sku_id
