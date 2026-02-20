#!/bin/bash
set -e

# Create database extensions for better performance
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    
    -- Create schema for dlt data
    CREATE SCHEMA IF NOT EXISTS spacex_data;
    
    -- Create schema for dbt transformed data
    CREATE SCHEMA IF NOT EXISTS analytics;
    
    -- Create dlt_user if it doesn't exist
    DO \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dlt_user') THEN
            CREATE ROLE dlt_user WITH LOGIN PASSWORD '${DLT_POSTGRES_PASSWORD}';
        END IF;
    END
    \$\$;
    
    -- Create dbt_user if it doesn't exist
    DO \$\$
    BEGIN
        IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'dbt_user') THEN
            CREATE ROLE dbt_user WITH LOGIN PASSWORD '${DBT_POSTGRES_PASSWORD}';
        END IF;
    END
    \$\$;
    
    -- Grant permissions for dlt_user
    GRANT CREATE ON DATABASE orbital_analytics TO dlt_user;
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA spacex_data TO dlt_user;
    GRANT ALL PRIVILEGES ON SCHEMA spacex_data TO dlt_user;
    GRANT USAGE ON SCHEMA spacex_data TO dlt_user;
    GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA spacex_data TO dlt_user;
    ALTER DEFAULT PRIVILEGES FOR ROLE dlt_user IN SCHEMA spacex_data GRANT SELECT ON TABLES TO dbt_user;
    
    -- Grant permissions for dbt_user
    GRANT CREATE ON DATABASE orbital_analytics TO dbt_user;
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA analytics TO dbt_user;
    GRANT ALL PRIVILEGES ON SCHEMA analytics TO dbt_user;
    GRANT USAGE ON SCHEMA analytics TO dbt_user;
    GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA analytics TO dbt_user;
    GRANT USAGE ON SCHEMA spacex_data TO dbt_user;
    GRANT SELECT ON ALL TABLES IN SCHEMA spacex_data TO dbt_user;
    ALTER DEFAULT PRIVILEGES FOR ROLE dbt_user IN SCHEMA analytics GRANT SELECT ON TABLES TO orbital_user;
    
    -- Grant permissions for orbital_user to read analytics schema
    GRANT USAGE ON SCHEMA analytics TO orbital_user;
    GRANT SELECT ON ALL TABLES IN SCHEMA analytics TO orbital_user;
EOSQL
