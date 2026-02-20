with launches as (
    select * from {{ ref('stg_launches') }}
),
launchpads as (
    select * from {{ ref('stg_launchpads') }}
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
        lp.launchpad_name,
        lp.locality,
        lp.region,
        lp.latitude,
        lp.longitude,
        lp.status as launchpad_status,
        lp.launch_attempts,
        lp.launch_successes,
        r.rocket_name
    from launches l
    left join launchpads lp on l.launchpad_id = lp.launchpad_id
    left join rockets r on l.rocket_id = r.rocket_id
    where l.upcoming = false
)

select
    date_trunc('month', launch_date) as month,
    region,
    locality,
    launchpad_name,
    latitude,
    longitude,
    launchpad_status,
    rocket_name,
    launch_attempts as total_launch_attempts_at_pad,
    launch_successes as total_launch_successes_at_pad,
    count(*) as total_launches,
    sum(case when launch_success = true then 1 else 0 end) as successful_launches,
    sum(case when launch_success = false then 1 else 0 end) as failed_launches,
    round(
        (sum(case when launch_success = true then 1 else 0 end)::decimal / 
         nullif(count(*), 0)) * 100, 
        2
    ) as success_rate_pct
from launch_details
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
order by 1 desc, 2, 3
