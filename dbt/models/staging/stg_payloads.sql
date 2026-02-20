with payloads as (
    select
        id,
        name,
        type,
        reused,
        launch,
        mass_kg,
        mass_lbs,
        orbit,
        reference_system,
        regime,
        periapsis_km,
        apoapsis_km,
        inclination_deg,
        semi_major_axis_km,
        eccentricity,
        period_min,
        epoch,
        mean_motion,
        raan,
        arg_of_pericenter,
        mean_anomaly
    from {{ source('spacex', 'payloads') }}
)

select
    id as payload_id,
    name as payload_name,
    type as payload_type,
    reused,
    launch as launch_id,
    mass_kg,
    mass_lbs,
    orbit,
    reference_system,
    regime,
    periapsis_km,
    apoapsis_km,
    inclination_deg,
    semi_major_axis_km,
    eccentricity,
    period_min
from payloads
