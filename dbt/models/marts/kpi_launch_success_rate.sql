with launches as (
    select * from {{ ref('stg_launches') }}
),
rockets as (
    select * from {{ ref('stg_rockets') }}
),
launch_details as (
    select
        l.launch_id,
        l.launch_date,
        l.launch_success,
        l.upcoming,
        r.rocket_name
    from launches l
    left join rockets r on l.rocket_id = r.rocket_id
    where l.upcoming = false
)

select
    date_trunc('month', launch_date) as month,
    rocket_name,
    count(*) as total_launches,
    sum(case when launch_success = true then 1 else 0 end) as successful_launches,
    sum(case when launch_success = false then 1 else 0 end) as failed_launches,
    round(
        (sum(case when launch_success = true then 1 else 0 end)::decimal / 
         nullif(count(*), 0)) * 100, 
        2
    ) as launch_success_rate_pct,
    round(
        (sum(case when launch_success = true then 1 else 0 end)::decimal / 
         nullif(count(*), 0)) * 100, 
        0
    ) as launch_success_rate_rounded
from launch_details
group by 1, 2
order by 1 desc, 2