select
    cast(product_id as string) as product_id,
    cast(product_category_name as string) as category_name,
    cast(product_name_lenght as int64) as product_name_length,
    cast(product_description_lenght as int64) as product_description_length,
    cast(product_photos_qty as int64) as product_photos_qty,
    cast(product_weight_g as numeric) as weight_g,
    cast(product_length_cm as numeric) as length_cm,
    cast(product_height_cm as numeric) as height_cm,
    cast(product_width_cm as numeric) as width_cm
from {{ source('bronze_sources', 'raw_products') }}