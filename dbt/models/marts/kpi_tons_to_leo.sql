with launch_details as (
    select * from {{ ref('int_launch_details') }}
),
leo_payloads as (
    select
        launch_id,
        launch_date,
        launch_name,
        rocket_name,
        payload_name,
        mass_kg,
        mass_lbs,
        orbit
    from launch_details
    where orbit in ('LEO', 'VLEO', 'ISS', 'PO', 'SO')
)

select
    date_trunc('month', launch_date) as month,
    rocket_name,
    count(distinct launch_id) as total_launches,
    sum(mass_kg) as total_mass_kg,
    sum(mass_lbs) as total_mass_lbs,
    sum(mass_kg) / 1000.0 as total_tons_to_leo,
    avg(mass_kg) as avg_payload_mass_kg,
    count(distinct payload_name) as total_payloads
from leo_payloads
where mass_kg is not null
group by 1, 2
order by 1 desc, 2