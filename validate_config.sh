#!/bin/bash

echo "🔍 Orbital Analytics Configuration Validator"
echo "============================================"
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ ERROR: .env file not found!"
    echo "   Please copy .env.example to .env and configure your credentials:"
    echo "   cp .env.example .env"
    exit 1
fi

echo "✅ .env file found"
echo ""

# Load environment variables
export $(cat .env | grep -v '^#' | xargs)

# Check required variables
REQUIRED_VARS=(
    "POSTGRES_DB"
    "POSTGRES_USER"
    "POSTGRES_PASSWORD"
    "DBT_POSTGRES_USER"
    "DBT_POSTGRES_PASSWORD"
    "DLT_POSTGRES_USER"
    "DLT_POSTGRES_PASSWORD"
    "GF_SECURITY_ADMIN_USER"
    "GF_SECURITY_ADMIN_PASSWORD"
    "SPACEX_API_URL"
)

echo "Checking required environment variables..."
MISSING_VARS=0

for VAR in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!VAR}" ]; then
        echo "❌ $VAR is not set"
        MISSING_VARS=$((MISSING_VARS + 1))
    else
        echo "✅ $VAR is set"
    fi
done

echo ""

if [ $MISSING_VARS -gt 0 ]; then
    echo "❌ Configuration incomplete: $MISSING_VARS variable(s) missing"
    echo "   Please edit .env and set all required variables"
    exit 1
fi

# Check for default passwords
echo "Checking for default/insecure passwords..."
WARNINGS=0

if [ "$POSTGRES_PASSWORD" = "orbital_password" ]; then
    echo "⚠️  WARNING: POSTGRES_PASSWORD is using default value"
    WARNINGS=$((WARNINGS + 1))
fi

if [ "$GF_SECURITY_ADMIN_PASSWORD" = "admin123" ]; then
    echo "⚠️  WARNING: GF_SECURITY_ADMIN_PASSWORD is using default value"
    WARNINGS=$((WARNINGS + 1))
fi

if [ "$DBT_POSTGRES_PASSWORD" = "dbt_password" ]; then
    echo "⚠️  WARNING: DBT_POSTGRES_PASSWORD is using default value"
    WARNINGS=$((WARNINGS + 1))
fi

if [ "$DLT_POSTGRES_PASSWORD" = "dlt_password" ]; then
    echo "⚠️  WARNING: DLT_POSTGRES_PASSWORD is using default value"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""

if [ $WARNINGS -gt 0 ]; then
    echo "⚠️  Found $WARNINGS insecure default password(s)"
    echo "   Please change them in .env for production use"
    echo ""
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Test Docker
echo "Checking Docker..."
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed"
    exit 1
fi
echo "✅ Docker is installed"

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed"
    exit 1
fi
echo "✅ Docker Compose is installed"

echo ""
echo "✅ Configuration validation complete!"
echo ""
echo "Ready to start services:"
echo "  ./scripts/start.sh"
echo ""