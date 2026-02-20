import dlt
import requests
import os
import logging
import time
from typing import Any, Iterator
from functools import wraps
from dotenv import load_dotenv
from pydantic import BaseModel, Field

load_dotenv()

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s - %(name)s - %(levelname)s - %(message)s"
)
logger = logging.getLogger(__name__)

SPACEX_API_BASE = os.getenv("SPACEX_API_URL", "https://api.spacexdata.com/v4")
REQUEST_TIMEOUT = int(os.getenv("SPACEX_API_TIMEOUT", "30"))
MAX_RETRIES = int(os.getenv("SPACEX_API_MAX_RETRIES", "3"))
RETRY_BACKOFF_FACTOR = float(os.getenv("SPACEX_API_RETRY_BACKOFF", "2.0"))


def retry_with_backoff(
    max_retries: int = MAX_RETRIES, backoff_factor: float = RETRY_BACKOFF_FACTOR
):
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            last_exception: Exception | None = None
            for attempt in range(max_retries):
                try:
                    return func(*args, **kwargs)
                except requests.exceptions.RequestException as e:
                    last_exception = e
                    if attempt < max_retries - 1:
                        wait_time = backoff_factor**attempt
                        logger.warning(
                            f"Request failed (attempt {attempt + 1}/{max_retries}): {e}. "
                            f"Retrying in {wait_time:.1f}s..."
                        )
                        time.sleep(wait_time)
                    else:
                        logger.error(
                            f"All {max_retries} attempts failed for {func.__name__}"
                        )
            if last_exception:
                raise last_exception
            raise RuntimeError(f"No attempts made for {func.__name__}")

        return wrapper

    return decorator


class LaunchModel(BaseModel):
    id: str
    name: str
    date_utc: str | None = None
    success: bool | None = None
    details: str | None = None
    rocket: str | None = None
    launchpad: str | None = None
    flight_number: int | None = None
    date_precision: str | None = None
    upcoming: bool = False
    static_fire_date_utc: str | None = None
    net: bool = False
    window: int | None = None
    tbd: bool = False


class RocketModel(BaseModel):
    id: str
    name: str
    type: str | None = None
    active: bool = False
    stages: int | None = None
    boosters: int | None = None
    cost_per_launch: int | None = None
    success_rate_pct: int | None = None
    first_flight: str | None = None
    country: str | None = None
    company: str | None = None


class PayloadModel(BaseModel):
    id: str
    name: str | None = None
    type: str | None = None
    mass_kg: float | None = None
    mass_lbs: float | None = None
    orbit: str | None = None
    launch: str | None = None


class CoreModel(BaseModel):
    id: str
    serial: str | None = None
    status: str | None = None
    launches: list[str] = Field(default_factory=list)
    reuse_count: int = 0


class CapsuleModel(BaseModel):
    id: str
    serial: str | None = None
    status: str | None = None
    type: str | None = None
    launches: list[str] = Field(default_factory=list)


class LaunchpadModel(BaseModel):
    id: str
    name: str | None = None
    full_name: str | None = None
    status: str | None = None
    locality: str | None = None
    region: str | None = None
    latitude: float | None = None
    longitude: float | None = None


def fetch_api_data(endpoint: str) -> list[dict[str, Any]]:
    url = f"{SPACEX_API_BASE}/{endpoint}"
    logger.info(f"Fetching data from {url}")

    response = requests.get(url, timeout=REQUEST_TIMEOUT)
    response.raise_for_status()

    data = response.json()
    logger.info(f"Successfully fetched {len(data)} records from {endpoint}")
    return data


@retry_with_backoff()
def get_launches() -> list[dict[str, Any]]:
    logger.info("Fetching launches data...")
    return fetch_api_data("launches")


@retry_with_backoff()
def get_rockets() -> list[dict[str, Any]]:
    logger.info("Fetching rockets data...")
    return fetch_api_data("rockets")


@retry_with_backoff()
def get_payloads() -> list[dict[str, Any]]:
    logger.info("Fetching payloads data...")
    return fetch_api_data("payloads")


@retry_with_backoff()
def get_cores() -> list[dict[str, Any]]:
    logger.info("Fetching cores data...")
    return fetch_api_data("cores")


@retry_with_backoff()
def get_capsules() -> list[dict[str, Any]]:
    logger.info("Fetching capsules data...")
    return fetch_api_data("capsules")


@retry_with_backoff()
def get_launchpads() -> list[dict[str, Any]]:
    logger.info("Fetching launchpads data...")
    return fetch_api_data("launchpads")


@dlt.source
def spacex_source():
    @dlt.resource(name="launches", write_disposition="merge", primary_key="id")
    def launches_resource() -> Iterator[dict[str, Any]]:
        yield from get_launches()

    @dlt.resource(name="rockets", write_disposition="merge", primary_key="id")
    def rockets_resource() -> Iterator[dict[str, Any]]:
        yield from get_rockets()

    @dlt.resource(name="payloads", write_disposition="merge", primary_key="id")
    def payloads_resource() -> Iterator[dict[str, Any]]:
        yield from get_payloads()

    @dlt.resource(name="cores", write_disposition="merge", primary_key="id")
    def cores_resource() -> Iterator[dict[str, Any]]:
        yield from get_cores()

    @dlt.resource(name="capsules", write_disposition="merge", primary_key="id")
    def capsules_resource() -> Iterator[dict[str, Any]]:
        yield from get_capsules()

    @dlt.resource(name="launchpads", write_disposition="merge", primary_key="id")
    def launchpads_resource() -> Iterator[dict[str, Any]]:
        yield from get_launchpads()

    return [
        launches_resource(),
        rockets_resource(),
        payloads_resource(),
        cores_resource(),
        capsules_resource(),
        launchpads_resource(),
    ]


def get_postgres_connection_string() -> str:
    host = os.getenv("DLT_POSTGRES_HOST", "localhost")
    port = os.getenv("DLT_POSTGRES_PORT", "5432")
    db = os.getenv("DLT_POSTGRES_DB", "orbital_analytics")
    user = os.getenv("DLT_POSTGRES_USER", "dlt_user")
    password = os.getenv("DLT_POSTGRES_PASSWORD", "dlt_password")

    return f"postgresql://{user}:{password}@{host}:{port}/{db}"


def create_pipeline() -> dlt.Pipeline:
    return dlt.pipeline(
        pipeline_name=os.getenv("PIPELINE_NAME", "spacex_pipeline"),
        destination=dlt.destinations.postgres(get_postgres_connection_string()),
        dataset_name=os.getenv("DATASET_NAME", "spacex_data"),
        full_refresh=False,
    )


def load_spacex_data() -> dict[str, Any]:
    logger.info("Starting SpaceX data pipeline...")

    pipeline = create_pipeline()
    source = spacex_source()

    try:
        result = pipeline.run(source)

        load_info = {
            "launches": len(list(get_launches())),
            "rockets": len(list(get_rockets())),
            "payloads": len(list(get_payloads())),
            "cores": len(list(get_cores())),
            "capsules": len(list(get_capsules())),
            "launchpads": len(list(get_launchpads())),
            "pipeline_status": "success",
        }

        logger.info(f"Pipeline completed successfully: {load_info}")
        return load_info

    except Exception as e:
        logger.error(f"Pipeline failed: {e}")
        raise


def load_spacex_data_incremental() -> dict[str, Any]:
    logger.info("Starting incremental SpaceX data pipeline...")

    pipeline = create_pipeline()

    results = {}
    resources = [
        ("launches", get_launches),
        ("rockets", get_rockets),
        ("payloads", get_payloads),
        ("cores", get_cores),
        ("capsules", get_capsules),
        ("launchpads", get_launchpads),
    ]

    for table_name, fetch_func in resources:
        try:
            logger.info(f"Loading {table_name} data...")
            data = fetch_func()

            info = pipeline.run(
                data, table_name=table_name, write_disposition="merge", primary_key="id"
            )

            results[table_name] = {"status": "success", "records": len(data)}
            logger.info(f"Successfully loaded {len(data)} records to {table_name}")

        except Exception as e:
            logger.error(f"Failed to load {table_name}: {e}")
            results[table_name] = {"status": "failed", "error": str(e)}

    return results


if __name__ == "__main__":
    load_spacex_data()
