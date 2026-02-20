# 🚀 Quick Deployment Guide

## 1. Configure Environment Variables

```bash
# Copy the example env file
cp .env.example .env

# Edit .env with your credentials
nano .env
```

**Important:** Never commit `.env` to version control!

## 2. Start the Platform

```bash
# Make scripts executable
chmod +x scripts/start.sh

# Start all services
./scripts/start.sh
```

## 3. Verify Services

Check that all services are running:

```bash
docker-compose ps
```

Expected output:
- `orbital-analytics-db` (PostgreSQL)
- `orbital-analytics-grafana` (Grafana)
- `orbital-analytics-dagster` (Dagster)
- `orbital-analytics-dlt` (dlt pipeline)

## 4. Access Services

### Grafana Dashboard
- URL: http://localhost:3000
- User: `${GF_SECURITY_ADMIN_USER}` (default: admin)
- Password: `${GF_SECURITY_ADMIN_PASSWORD}` (default: admin123)

### Dagster UI
- URL: http://localhost:3001
- Monitor pipeline runs
- Trigger manual executions
- View schedules

### PostgreSQL
- Host: localhost
- Port: 5432
- Database: `${POSTGRES_DB}` (default: orbital_analytics)
- User: `${POSTGRES_USER}` (default: orbital_user)
- Password: `${POSTGRES_PASSWORD}` (default: orbital_password)

## 5. Run Initial Data Pipeline

### Option A: Via Dagster UI
1. Open http://localhost:3001
2. Go to "Jobs" tab
3. Click "spacex_pipeline_job"
4. Click "Launch Run"

### Option B: Via Command Line
```bash
docker-compose exec dagster python -m dagster.repository
```

### Option C: Run dlt directly
```bash
docker-compose exec dlt_pipeline python -m pipelines.spacex.main
```

## 6. Verify Data

Check that data was loaded:

```bash
docker-compose exec postgres psql -U orbital_user -d orbital_analytics -c "SELECT COUNT(*) FROM spacex_data.launches;"
```

Check dbt transformations:

```bash
docker-compose exec postgres psql -U orbital_user -d orbital_analytics -c "SELECT * FROM analytics.kpi_launch_success_rate LIMIT 5;"
```

## 7. View Dashboards

1. Open Grafana: http://localhost:3000
2. Navigate to Dashboards
3. Open "SpaceX Analytics Dashboard"
4. View KPIs:
   - Tons to LEO by rocket type
   - Launch success rate
   - Geographic distribution
   - Launchpad performance

## 8. Set Up Alerts (Optional)

### In Grafana:
1. Go to Alerting → Alert Rules
2. Create new alert rule
3. Select metric (e.g., launch success rate < 90%)
4. Configure notification channel
5. Save and test

## Troubleshooting

### PostgreSQL won't start
```bash
docker-compose logs postgres
docker-compose restart postgres
```

### Dagster errors
```bash
docker-compose logs dagster
# Check environment variables are loaded
docker-compose exec dagster env | grep POSTGRES
```

### dbt connection issues
```bash
# Test dbt connection
docker-compose exec dagster dbt debug --project-dir /opt/dbt
```

### Grafana datasource issues
```bash
docker-compose logs grafana
# Check datasource configuration
docker-compose exec grafana cat /etc/grafana/provisioning/datasources/datasources.yml
```

## Stopping the Platform

```bash
# Stop all services
docker-compose down

# Stop and remove volumes (WARNING: deletes data)
docker-compose down -v
```

## Backup & Restore

### Backup database
```bash
docker-compose exec postgres pg_dump -U orbital_user orbital_analytics > backup.sql
```

### Restore database
```bash
cat backup.sql | docker-compose exec -T postgres psql -U orbital_user orbital_analytics
```

## Environment Variables Reference

All credentials are managed via `.env` file:

| Variable | Description | Default |
|----------|-------------|---------|
| POSTGRES_DB | Database name | orbital_analytics |
| POSTGRES_USER | Main DB user | orbital_user |
| POSTGRES_PASSWORD | Main DB password | orbital_password |
| DAGSTER_POSTGRES_* | Dagster database config | Same as above |
| DBT_POSTGRES_* | dbt database config | dbt_user |
| DLT_POSTGRES_* | dlt database config | dlt_user |
| GF_SECURITY_ADMIN_* | Grafana admin credentials | admin/admin123 |
| SPACEX_API_URL | SpaceX API endpoint | https://api.spacexdata.com/v4 |

## Security Best Practices

1. **Change default passwords** in `.env`
2. **Restrict network access** to services
3. **Use secrets management** for production (e.g., HashiCorp Vault)
4. **Enable SSL/TLS** for database connections
5. **Regular backups** of database and Grafana dashboards
6. **Monitor logs** for suspicious activity
7. **Update dependencies** regularly

## Production Deployment

For production, consider:

1. **External PostgreSQL**: Use managed database service
2. **Reverse proxy**: Nginx/Traefik for SSL termination
3. **Container orchestration**: Kubernetes/Docker Swarm
4. **Monitoring**: Prometheus + Grafana for infrastructure
5. **Log aggregation**: ELK stack or similar
6. **Secrets management**: External secrets (Vault, AWS Secrets Manager)
7. **High availability**: Multiple replicas, load balancing