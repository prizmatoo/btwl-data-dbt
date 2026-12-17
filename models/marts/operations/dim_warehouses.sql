select
    inventory_warehouses.warehouse_id,
    inventory_warehouses.warehouse_code,
    inventory_warehouses.warehouse_name,
    inventory_warehouses.country_code,
    inventory_warehouses.pricing_zone,
    pricing_zones.zone_name as pricing_zone_name,
    inventory_warehouses.is_active

from {{ ref('stg_inventory_service__warehouses') }} as inventory_warehouses
left join {{ ref('stg_ravenpost__pricing_zones') }} as pricing_zones
    on inventory_warehouses.pricing_zone = pricing_zones.zone_code
