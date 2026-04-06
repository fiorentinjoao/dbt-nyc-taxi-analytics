{{
    config(materialized='table')
}}

with zones as (
    select * from {{ ref('taxi_zones') }}
)

select
    location_id,
    borough,
    zone,
    service_zone
from zones
where location_id is not null
