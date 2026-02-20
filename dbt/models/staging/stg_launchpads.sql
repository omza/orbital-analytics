with launchpads as (
    select
        id,
        name,
        full_name,
        status,
        locality,
        region,
        timezone,
        latitude,
        longitude,
        launch_attempts,
        launch_successes,
        details
    from {{ source('spacex', 'launchpads') }}
)

select
    id as launchpad_id,
    name as launchpad_name,
    full_name as launchpad_full_name,
    status,
    locality,
    region,
    timezone,
    latitude,
    longitude,
    launch_attempts,
    launch_successes
from launchpads
