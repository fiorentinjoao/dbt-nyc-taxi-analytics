{{
    config(materialized='table')
}}

with trips as (
    select * from {{ ref('fct_trips') }}
),

daily as (
    select
        trip_date,
        taxi_type,
        pickup_borough,
        count(trip_id)                      as total_trips,
        sum(total_amount)                   as total_revenue,
        avg(total_amount)                   as avg_revenue_per_trip,
        avg(trip_distance_miles)            as avg_distance_miles,
        avg(trip_duration_minutes)          as avg_duration_minutes,
        sum(tip_amount)                     as total_tips,
        avg(tip_percentage)                 as avg_tip_percentage,
        count(case when is_weekend then 1 end) as weekend_trips,
        count(case when not is_weekend then 1 end) as weekday_trips
    from trips
    where trip_date is not null
    group by 1, 2, 3
)

select
    *,
    round(total_tips / nullif(total_revenue, 0) * 100, 2) as tip_share_pct
from daily
order by trip_date desc, total_revenue desc
