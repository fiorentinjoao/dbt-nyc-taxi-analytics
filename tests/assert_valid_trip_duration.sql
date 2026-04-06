-- Test: trip duration must be between 1 and 180 minutes
select
    trip_id,
    trip_duration_minutes
from {{ ref('fct_trips') }}
where trip_duration_minutes < 1
   or trip_duration_minutes > 180
