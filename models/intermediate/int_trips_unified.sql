with yellow as (
    select * from {{ ref('stg_yellow_taxi') }}
),

green as (
    select * from {{ ref('stg_green_taxi') }}
),

unified as (
    select * from yellow
    union all
    select * from green
),

with_duration as (
    select
        *,
        datediff('minute', pickup_datetime, dropoff_datetime) as trip_duration_minutes,
        case
            when trip_distance_miles > 0 and datediff('minute', pickup_datetime, dropoff_datetime) > 0
            then round(trip_distance_miles / (datediff('minute', pickup_datetime, dropoff_datetime) / 60.0), 2)
            else null
        end as avg_speed_mph,
        extract(hour from pickup_datetime)  as pickup_hour,
        extract(dow from pickup_datetime)   as pickup_day_of_week,
        case
            when extract(dow from pickup_datetime) in (0, 6) then true
            else false
        end as is_weekend,
        case
            when tip_amount > 0 then round(tip_amount / fare_amount * 100, 2)
            else 0
        end as tip_percentage
    from unified
    where
        datediff('minute', pickup_datetime, dropoff_datetime) between 1 and 180
        and trip_distance_miles < 200
)

select * from with_duration
