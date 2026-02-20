with launches as (
    select
        id,
        name,
        date_utc,
        success,
        details,
        rocket,
        launchpad,
        flight_number,
        date_precision,
        upcoming,
        static_fire_date_utc,
        net,
        "window",
        tbd
    from {{ source('spacex', 'launches') }}
)

select
    id as launch_id,
    name as launch_name,
    date_utc as launch_date,
    success as launch_success,
    rocket as rocket_id,
    launchpad as launchpad_id,
    flight_number,
    upcoming,
    tbd,
    "window",
    net,
    date_precision,
    details,
    static_fire_date_utc
from launches
