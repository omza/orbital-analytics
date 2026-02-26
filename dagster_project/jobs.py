from dagster import (
    job,
    op,
    Out,
    In,
    Nothing,
    RetryPolicy,
    OpExecutionContext,
    Config,
    Backoff,
)
import subprocess
import sys
import os
from typing import Optional
from pydantic import Field


class ExtractionConfig(Config):
    pipeline_name: str = Field(
        default="spacex_pipeline", description="Name of the dlt pipeline"
    )
    timeout_seconds: int = Field(
        default=300, description="Timeout for extraction in seconds"
    )


class DbtConfig(Config):
    full_refresh: bool = Field(default=False, description="Run dbt with full refresh")
    threads: int = Field(default=4, description="Number of dbt threads")
    select: Optional[str] = Field(default=None, description="Specific models to run")


DEFAULT_RETRY_POLICY = RetryPolicy(max_retries=3, delay=10, backoff=Backoff.EXPONENTIAL)


DBT_RETRY_POLICY = RetryPolicy(max_retries=2, delay=30, backoff=Backoff.LINEAR)


@op(out={"done": Out(Nothing)})
def start_op(context: OpExecutionContext) -> None:
    """Starting point for pipelines"""
    context.log.info("Starting pipeline...")


@op(out={"done": Out(Nothing)}, retry_policy=DEFAULT_RETRY_POLICY)
def extract_spacex_data(context: OpExecutionContext, config: ExtractionConfig) -> None:
    context.log.info("Starting SpaceX data extraction...")
    context.log.info(
        f"Pipeline: {config.pipeline_name}, Timeout: {config.timeout_seconds}s"
    )

    sys.path.insert(0, "/opt/dlt")
    os.chdir("/opt/dlt")

    from pipelines.spacex.main import load_spacex_data  # type: ignore

    result = load_spacex_data()

    context.log.info("Data extraction completed successfully")
    context.log.info(
        f"Records loaded - Launches: {result.get('launches', 0)}, "
        f"Rockets: {result.get('rockets', 0)}, "
        f"Payloads: {result.get('payloads', 0)}"
    )


@op(
    ins={"start": In(Nothing)},
    out={"done": Out(Nothing)},
    retry_policy=DBT_RETRY_POLICY,
)
def run_dbt_transformations(context: OpExecutionContext, config: DbtConfig) -> None:
    context.log.info("Starting dbt transformations...")

    os.chdir("/opt/dbt")

    cmd = ["dbt", "run", "--profiles-dir", "/opt/dbt"]

    if config.full_refresh:
        cmd.append("--full-refresh")

    if config.threads:
        cmd.extend(["--threads", str(config.threads)])

    if config.select:
        cmd.extend(["--select", config.select])

    context.log.info(f"Running command: {' '.join(cmd)}")

    try:
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            check=True,
            timeout=600,
            env={**os.environ, "DBT_PROFILES_DIR": "/opt/dbt"},
        )

        context.log.info(f"dbt run output:\n{result.stdout}")
        context.log.info("dbt transformations completed successfully")

        lines = result.stdout.split("\n")
        models_run = [
            line for line in lines if "completed successfully" in line.lower()
        ]
        context.log.info(f"Models processed: {len(models_run)}")

    except subprocess.TimeoutExpired:
        context.log.error("dbt run timed out after 600 seconds")
        raise
    except subprocess.CalledProcessError as e:
        context.log.error(f"dbt run failed:\n{e.stderr}")
        raise


@op(ins={"start": In(Nothing)}, retry_policy=DBT_RETRY_POLICY)
def validate_data_quality(context: OpExecutionContext, config: DbtConfig) -> None:
    context.log.info("Running data quality checks...")

    os.chdir("/opt/dbt")

    cmd = ["dbt", "test", "--profiles-dir", "/opt/dbt"]

    if config.select:
        cmd.extend(["--select", config.select])

    context.log.info(f"Running command: {' '.join(cmd)}")

    try:
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            check=True,
            timeout=300,
            env={**os.environ, "DBT_PROFILES_DIR": "/opt/dbt"},
        )

        context.log.info(f"dbt test output:\n{result.stdout}")
        context.log.info("Data quality checks passed")

        lines = result.stdout.split("\n")
        passed_tests = [line for line in lines if "pass" in line.lower()]

        context.log.info(f"Tests passed: {len(passed_tests)}")

    except subprocess.TimeoutExpired:
        context.log.error("dbt test timed out after 300 seconds")
        raise
    except subprocess.CalledProcessError as e:
        context.log.error(f"dbt test failed:\n{e.stderr}")
        raise


@job(tags={"team": "data-engineering", "priority": "high"})
def spacex_pipeline_job():
    validate_data_quality(run_dbt_transformations(extract_spacex_data()))


@job(tags={"team": "data-engineering", "priority": "medium"})
def dbt_run_job():
    validate_data_quality(run_dbt_transformations(start_op()))


@job(tags={"team": "data-engineering", "priority": "low"})
def dbt_test_job():
    validate_data_quality(start_op())
