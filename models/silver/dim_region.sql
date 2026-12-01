with distinct_region as (
    select distinct code_region, region_name
    from {{ ref('stg_file_zone_geographique') }}
),
deduplicated_region as (
    select code_region, region_name,
        row_number() over (partition by code_region order by region_name) as rn
    from distinct_region
)
select
    row_number() over (order by code_region) as id_dim_region,
    code_region as cd_region,
    region_name as lb_region
from deduplicated_region
where rn = 1