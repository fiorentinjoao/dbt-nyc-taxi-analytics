-- Test: fare_amount must always be positive in the fct_trips table
select
    trip_id,
    fare_amount
from {{ ref('fct_trips') }}
where fare_amount <= 0
