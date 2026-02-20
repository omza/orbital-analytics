-- Performance indexes for SpaceX data tables
-- Run after initial data load

-- Launches table indexes
CREATE INDEX IF NOT EXISTS idx_launches_date ON spacex_data.launches (date_utc);
CREATE INDEX IF NOT EXISTS idx_launches_rocket ON spacex_data.launches (rocket);
CREATE INDEX IF NOT EXISTS idx_launches_launchpad ON spacex_data.launches (launchpad);
CREATE INDEX IF NOT EXISTS idx_launches_success ON spacex_data.launches (success);
CREATE INDEX IF NOT EXISTS idx_launches_upcoming ON spacex_data.launches (upcoming);

-- Payloads table indexes
CREATE INDEX IF NOT EXISTS idx_payloads_launch ON spacex_data.payloads (launch);
CREATE INDEX IF NOT EXISTS idx_payloads_orbit ON spacex_data.payloads (orbit);
CREATE INDEX IF NOT EXISTS idx_payloads_mass ON spacex_data.payloads (mass_kg) WHERE mass_kg IS NOT NULL;

-- Cores table indexes
CREATE INDEX IF NOT EXISTS idx_cores_status ON spacex_data.cores (status);
CREATE INDEX IF NOT EXISTS idx_cores_reuse ON spacex_data.cores (reuse_count);

-- Capsules table indexes
CREATE INDEX IF NOT EXISTS idx_capsules_status ON spacex_data.capsules (status);
CREATE INDEX IF NOT EXISTS idx_capsules_type ON spacex_data.capsules (type);

-- Launchpads table indexes
CREATE INDEX IF NOT EXISTS idx_launchpads_status ON spacex_data.launchpads (status);
CREATE INDEX IF NOT EXISTS idx_launchpads_region ON spacex_data.launchpads (region);

-- Analytics schema indexes
CREATE INDEX IF NOT EXISTS idx_kpi_tons_month ON analytics.kpi_tons_to_leo (month);
CREATE INDEX IF NOT EXISTS idx_kpi_tons_rocket ON analytics.kpi_tons_to_leo (rocket_name);

CREATE INDEX IF NOT EXISTS idx_kpi_success_month ON analytics.kpi_launch_success_rate (month);
CREATE INDEX IF NOT EXISTS idx_kpi_success_rocket ON analytics.kpi_launch_success_rate (rocket_name);

-- Analyze tables for query optimization
ANALYZE spacex_data.launches;
ANALYZE spacex_data.rockets;
ANALYZE spacex_data.payloads;
ANALYZE spacex_data.cores;
ANALYZE spacex_data.capsules;
ANALYZE spacex_data.launchpads;
