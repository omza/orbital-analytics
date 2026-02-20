with launches as (
    select * from {{ ref('stg_launches') }}
),
payloads as (
    select * from {{ ref('stg_payloads') }}
),
rockets as (
    select * from {{ ref('stg_rockets') }}
),
launchpads as (
    select * from {{ ref('stg_launchpads') }}
)

select
    l.launch_id,
    l.launch_name,
    l.launch_date,
    l.launch_success,
    r.rocket_name,
    r.rocket_type,
    lp.launchpad_name,
    lp.locality,
    lp.region,
    lp.latitude,
    lp.longitude,
    p.payload_name,
    p.payload_type,
    p.mass_kg,
    p.mass_lbs,
    p.orbit,
    l.upcoming,
    l.flight_number
from launches l
left join rockets r on l.rocket_id = r.rocket_id
left join launchpads lp on l.launchpad_id = lp.launchpad_id
left join payloads p on l.launch_id = p.launch_id