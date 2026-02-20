from dagster import repository
from .jobs import spacex_pipeline_job, dbt_run_job, dbt_test_job
from .schedules import daily_spacex_schedule


@repository
def orbital_analytics_repository():
    return [spacex_pipeline_job, dbt_run_job, dbt_test_job, daily_spacex_schedule]
