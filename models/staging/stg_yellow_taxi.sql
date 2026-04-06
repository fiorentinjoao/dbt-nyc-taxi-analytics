with source as (
    select * from {{ source('raw', 'yellow_tripdata') }}
),

cleaned as (
    select
        {{ dbt_utils.generate_surrogate_key(['VendorID', 'tpep_pickup_datetime', 'PULocationID']) }} as trip_id,
        'yellow'                            as taxi_type,
        cast(VendorID as integer)           as vendor_id,
        tpep_pickup_datetime                as pickup_datetime,
        tpep_dropoff_datetime               as dropoff_datetime,
        cast(passenger_count as integer)    as passenger_count,
        cast(trip_distance as double)       as trip_distance_miles,
        cast(PULocationID as integer)       as pickup_location_id,
        cast(DOLocationID as integer)       as dropoff_location_id,
        cast(RatecodeID as integer)         as rate_code_id,
        payment_type,
        cast(fare_amount as double)         as fare_amount,
        cast(extra as double)               as extra,
        cast(mta_tax as double)             as mta_tax,
        cast(tip_amount as double)          as tip_amount,
        cast(tolls_amount as double)        as tolls_amount,
        cast(improvement_surcharge as double) as improvement_surcharge,
        cast(total_amount as double)        as total_amount,
        date_trunc('day', tpep_pickup_datetime) as trip_date
    from source
    where
        tpep_pickup_datetime is not null
        and tpep_dropoff_datetime is not null
        and tpep_dropoff_datetime > tpep_pickup_datetime
        and trip_distance > 0
        and fare_amount > 0
        and total_amount > 0
        and PULocationID between 1 and 265
        and DOLocationID between 1 and 265
)

select * from cleaned
