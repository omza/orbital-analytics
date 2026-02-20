# 🚀 Orbital Analytics

Modern data stack platform for satellite and space launch analytics using dlt, dbt, PostgreSQL, Grafana, and Dagster.

> **🔐 Configuration:** All credentials are managed through the `.env` file - no hardcoded passwords anywhere in the codebase!

## Architecture

```
SpaceX API → dlt (Extract) → PostgreSQL (Storage) → dbt (Transform) → Grafana (Visualize)
                                    ↑
                            Dagster (Orchestrate)
```

## Components

- **dlt**: Data extraction from SpaceX API (launches, rockets, payloads, etc.)
- **PostgreSQL**: Central data warehouse with optimized schemas
- **dbt**: Data transformation and KPI calculation
- **Grafana**: Interactive dashboards and visualizations
- **Dagster**: Pipeline orchestration and scheduling

## Key KPIs

1. **Tons to LEO**: Total payload mass delivered to Low Earth Orbit by rocket type
2. **Launch Success Rate**: Success/failure tracking over time
3. **Geo Provider State**: Launch site performance by location
4. **Rocket Reusability**: Core landing and reuse metrics

## Quick Start

### Prerequisites

- Docker and Docker Compose
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd orbital-analytics
```

2. Configure environment variables:
```bash
cp .env.example .env
# Edit .env with your credentials (IMPORTANT: Change default passwords!)
nano .env
```

3. Start the platform:
```bash
chmod +x scripts/start.sh
./scripts/start.sh
```

3. Access services:
   - **Grafana**: http://localhost:3000 (admin/admin123)
   - **Dagster**: http://localhost:3001
   - **PostgreSQL**: localhost:5432

## Manual Operations

### Run data pipeline manually
```bash
docker-compose exec dagster python -m dagster.repository
```

### Run dbt transformations
```bash
docker-compose exec dagster dbt run --project-dir /opt/dbt
```

### Run data quality tests
```bash
docker-compose exec dagster dbt test --project-dir /opt/dbt
```

## Project Structure

```
orbital-analytics/
├── docker-compose.yml          # Service configurations
├── dagster_project/            # Orchestration
│   ├── jobs.py                # Pipeline jobs
│   ├── schedules.py           # Daily schedules
│   └── repository.py          # Dagster repository
├── dlt/                       # Data extraction
│   └── pipelines/
│       └── spacex/
│           └── main.py        # SpaceX API pipeline
├── dbt/                       # Data transformation
│   ├── models/
│   │   ├── staging/           # Raw data models
│   │   ├── intermediate/      # Joined data
│   │   └── marts/             # KPI calculations
│   ├── dbt_project.yml
│   └── profiles.yml
├── grafana/                   # Visualization
│   ├── dashboards/
│   │   └── spacex_dashboard.json
│   └── datasources/
│       └── datasources.yml
├── postgres/                  # Database
│   └── init/
│       └── 01_init.sql
├── scripts/                   # Utility scripts
│   └── start.sh
└── requirements.txt           # Python dependencies
```

## Data Sources

### Current
- **SpaceX API**: Comprehensive launch, rocket, payload, and capsule data

### Planned
- NASA APIs
- ESA (European Space Agency)
- Rocket Lab
- Blue Origin
- ULA (United Launch Alliance)

## Development

### Add new data source
1. Create new dlt pipeline in `dlt/pipelines/[provider]/`
2. Add staging model in `dbt/models/staging/`
3. Update sources.yml
4. Create intermediate and mart models
5. Add Grafana panels

### Update KPIs
1. Modify models in `dbt/models/marts/`
2. Run `dbt run` to apply changes
3. Update Grafana dashboard queries

## Monitoring

- **Dagster UI**: Monitor pipeline runs and schedules
- **Grafana**: View KPI dashboards and set alerts
- **PostgreSQL**: Query data directly for analysis

## Schedule

- **Daily**: Full data refresh at 6 AM UTC
- **On-demand**: Manual pipeline triggers via Dagster UI

## Environment Variables

**All credentials are managed through the `.env` file - the single source of truth for configuration.**

Copy `.env.example` to `.env` and configure:

```bash
# Database credentials
POSTGRES_DB=orbital_analytics
POSTGRES_USER=orbital_user
POSTGRES_PASSWORD=your_secure_password_here

# dbt user (separate from main user)
DBT_POSTGRES_USER=dbt_user
DBT_POSTGRES_PASSWORD=your_dbt_password_here

# dlt user (separate from main user)
DLT_POSTGRES_USER=dlt_user
DLT_POSTGRES_PASSWORD=your_dlt_password_here

# Grafana admin
GF_SECURITY_ADMIN_USER=admin
GF_SECURITY_ADMIN_PASSWORD=your_grafana_password_here

# API endpoints
SPACEX_API_URL=https://api.spacexdata.com/v4
```

**Security Note:** Never commit `.env` to version control! Use strong, unique passwords in production.

## Troubleshooting

### PostgreSQL connection issues
```bash
docker-compose logs postgres
docker-compose restart postgres
```

### Dagster not starting
```bash
docker-compose logs dagster
docker-compose restart dagster
```

### Grafana dashboard not loading
```bash
docker-compose logs grafana
docker-compose restart grafana
```

## License

MIT

## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Open pull request