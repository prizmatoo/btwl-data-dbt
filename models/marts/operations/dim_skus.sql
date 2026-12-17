select
    sku_id,
    sku_code,
    sku_description,
    unit_of_measure,
    reorder_point,
    is_active,
    created_at

from {{ ref('stg_inventory_service__skus') }}
