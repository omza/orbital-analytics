from dagster import schedule, DailyPartitionsDefinition
from .jobs import spacex_pipeline_job

daily_partition = DailyPartitionsDefinition(start_date="2024-01-01")

@schedule(
    cron_schedule="0 6 * * *",
    job=spacex_pipeline_job,
    execution_timezone="UTC"
)
def daily_spacex_schedule(context):
    """Schedule daily SpaceX data pipeline runs at 6 AM UTC"""
    return {
        "ops": {
            "extract_spacex_data": {
                "config": {}
            }
        }
    }