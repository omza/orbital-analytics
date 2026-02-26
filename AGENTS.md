# AGENTS.md - Orbital Analytics Development Guide

Orbital Analytics is a modern data stack platform for satellite/space launch analytics using dlt, dbt, PostgreSQL, Grafana, and Dagster.

## Architecture

```
SpaceX API → dlt (Extract) → PostgreSQL → dbt (Transform) → Grafana
                                    ↑
                            Dagster (Orchestrate)
```

## Build/Lint/Test Commands

### Docker Compose

```bash
docker-compose up -d           # Start all services
docker-compose up              # Start with logs
docker-compose restart dagster # Restart service
docker-compose logs -f dagster  # View logs
```

### dlt Pipeline

```bash
docker-compose exec dlt_pipeline python -m pipelines.spacex.main
docker-compose exec dagster python -c "from pipelines.spacex.main import load_spacex_data; load_spacex_data()"
```

### dbt Commands

```bash
docker-compose exec dagster dbt run --project-dir /opt/dbt
docker-compose exec dagster dbt run --project-dir /opt/dbt --select model_name
docker-compose exec dagster dbt run --project-dir /opt/dbt --full-refresh
docker-compose exec dagster dbt test --project-dir /opt/dbt
docker-compose exec dagster dbt test --project-dir /opt/dbt --select model_name
docker-compose exec dagster dbt test --project-dir /opt/dbt --select test_name:model_name
```

### Linting (Ruff)

```bash
pip install -r requirements.txt
ruff check .
ruff check . --fix
ruff format .
```

### Pre-Commit Hooks

Pre-commit hooks run ruff on every commit to ensure code quality.

```bash
pip install -r requirements.txt
pre-commit install        # Install git hooks
pre-commit run --all-files  # Run on all files
```

## Code Style

### Imports - Order: stdlib → third-party → local

```python
import os
import logging
from typing import Any, Optional

import dlt
import requests
from dagster import job, op
from pydantic import BaseModel, Field

from .local_module import something
```

### Type Hints - Use Python 3.10+ syntax

```python
def fetch_data() -> list[dict[str, Any]]:
    value: str | None = None
```

### Naming

- Functions/variables: `snake_case` (e.g., `load_spacex_data`)
- Classes: `PascalCase` (e.g., `ExtractionConfig`)
- Constants: `UPPER_SNAKE_CASE` (e.g., `DEFAULT_RETRY_POLICY`)
- Files: `snake_case.py`

### Pydantic Models

```python
from pydantic import BaseModel, Field

class ExtractionConfig(Config):
    pipeline_name: str = Field(default="spacex_pipeline", description="Pipeline name")
    timeout_seconds: int = Field(default=300, description="Timeout in seconds")
```

### Error Handling

```python
try:
    result = subprocess.run(cmd, capture_output=True, text=True, check=True)
except subprocess.TimeoutExpired:
    context.log.error("Command timed out")
    raise
except subprocess.CalledProcessError as e:
    context.log.error(f"Command failed: {e.stderr}")
    raise
```

### Logging

```python
import logging
logger = logging.getLogger(__name__)

def some_function():
    logger.info("Starting operation...")
    logger.error("Operation failed")
```

### Environment Variables

```python
host = os.getenv("DLT_POSTGRES_HOST", "localhost")
from dotenv import load_dotenv
load_dotenv()
```

## Project Structure

```
orbital-analytics/
├── dagster_project/      # Orchestration (ops, jobs, schedules)
├── dlt/pipelines/spacex/ # Data extraction
├── dbt/                  # Transformation (staging, intermediate, marts)
├── grafana/              # Dashboards
└── docker-compose.yml   # Service orchestration
```

## Adding New Data Sources

1. Create dlt pipeline in `dlt/pipelines/[provider]/`
2. Add staging model in `dbt/models/staging/`
3. Update `dbt/models/sources.yml`
4. Create intermediate and mart models
5. Add Grafana panels

## Configuration

All credentials in `.env` file - never hardcode passwords.

```bash
cp .env.example .env
```

## Service Ports

- Grafana: http://localhost:3000
- Dagster: http://localhost:3001
- Postgres: localhost:5432
