{#
    Stock health per warehouse, SKU and day. Incremental: each run merges the last three days of
    snapshots again, so a snapshot that lands late or is corrected is picked up.
#}
{{
    config(
        materialized='incremental',
        unique_key='stock_position_id',
        incremental_strategy='merge',
        on_schema_change='append_new_columns',
        cluster_by=['snapshot_date'],
        meta={'owner_team': 'Warehouse Systems', 'owner': 'sathwik-prizmato'}
    )
}}

select
    stock_position_id,
    warehouse_id,
    sku_id,
    snapshot_date,
    on_hand_qty,
    reserved_qty,
    available_qty,
    reorder_point,
    is_stock_out,
    is_below_reorder_point

from {{ ref('int_stock_levels__daily') }}

{% if is_incremental() %}
    where snapshot_date >= (select dateadd(day, -3, max(snapshot_date)) from {{ this }})
{% endif %}
