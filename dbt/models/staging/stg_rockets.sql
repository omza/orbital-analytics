with rockets as (
    select
        id,
        name,
        type,
        active,
        stages,
        boosters,
        cost_per_launch,
        success_rate_pct,
        first_flight,
        country,
        company,
        height__meters,
        height__feet,
        diameter__meters,
        diameter__feet,
        mass__kg,
        mass__lb,
        wikipedia,
        description
    from {{ source('spacex', 'rockets') }}
)

select
    id as rocket_id,
    name as rocket_name,
    type as rocket_type,
    active,
    stages,
    boosters,
    cost_per_launch,
    success_rate_pct,
    first_flight,
    country,
    company,
    height__meters,
    height__feet,
    diameter__meters,
    diameter__feet,
    mass__kg,
    mass__lb,
    wikipedia,
    description
from rockets
