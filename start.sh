#!/bin/bash

echo "🚀 Starting Orbital Analytics Platform..."

echo "📦 Building Docker containers..."
docker compose build

echo "🗄️ Starting PostgreSQL..."
docker compose up -d postgres

echo "⏳ Waiting for PostgreSQL to be ready..."
sleep 10

echo "🔧 Starting Dagster..."
docker compose up -d dagster

echo "📊 Starting Grafana..."
docker compose up -d grafana

echo "🔄 Starting dlt pipeline..."
docker compose up -d dlt_pipeline

echo ""
echo "✅ Orbital Analytics Platform is ready!"
echo ""
echo "📍 Services:"
echo "  • Grafana Dashboard: http://localhost:3000 (admin/admin123)"
echo "  • Dagster UI: http://localhost:3001"
echo "  • PostgreSQL: localhost:5432"
echo ""
echo "🔄 To run the data pipeline:"
echo "  docker-compose exec dagster python -m dagster.repository"
echo ""
echo "📊 To view KPIs:"
echo "  Open Grafana at http://localhost:3000"