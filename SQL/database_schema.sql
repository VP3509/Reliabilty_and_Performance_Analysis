-- =====================================================
-- CAE HPC SIMULATION ANALYTICS - DATABASE SCHEMA
-- PostgreSQL/MySQL Compatible
-- =====================================================

-- Drop existing tables
DROP TABLE IF EXISTS correlation_mapping CASCADE;
DROP TABLE IF EXISTS simulation_results CASCADE;
DROP TABLE IF EXISTS physical_test_data CASCADE;
DROP TABLE IF EXISTS model_metadata CASCADE;
DROP TABLE IF EXISTS simulation_jobs CASCADE;
DROP TABLE IF EXISTS cost_reference CASCADE;

-- =====================================================
-- TABLE 1: SIMULATION JOBS
-- =====================================================
CREATE TABLE simulation_jobs (
    job_id VARCHAR(50) PRIMARY KEY,
    job_name VARCHAR(200),
    submission_timestamp TIMESTAMP,
    start_timestamp TIMESTAMP,
    end_timestamp TIMESTAMP,
    job_status VARCHAR(20),
    discipline VARCHAR(20),
    load_case VARCHAR(100),
    design_iteration VARCHAR(20),
    solver VARCHAR(50),
    solver_version VARCHAR(20),
    cores_requested INTEGER,
    cores_used INTEGER,
    core_hours_consumed DECIMAL(10,2),
    memory_gb INTEGER,
    disk_io_gb DECIMAL(10,2),
    exit_code INTEGER,
    error_message TEXT,
    rerun_of_job_id VARCHAR(50),
    submitted_by VARCHAR(50),
    priority VARCHAR(10),
    queue_time_minutes INTEGER
);

-- =====================================================
-- TABLE 2: MODEL METADATA
-- =====================================================
CREATE TABLE model_metadata (
    job_id VARCHAR(50) PRIMARY KEY,
    model_name VARCHAR(200),
    element_count INTEGER,
    node_count INTEGER,
    part_count INTEGER,
    contact_count INTEGER,
    material_count INTEGER,
    element_types VARCHAR(200),
    avg_element_quality DECIMAL(5,3),
    min_element_quality DECIMAL(5,3),
    mesh_size_mm DECIMAL(5,2),
    simulation_time_ms DECIMAL(10,3),
    timestep_size_us DECIMAL(8,5),
    mass_kg DECIMAL(8,2),
    has_composites BOOLEAN,
    has_welds BOOLEAN,
    connection_count INTEGER,
    rigid_body_count INTEGER,
    FOREIGN KEY (job_id) REFERENCES simulation_jobs(job_id)
);

-- =====================================================
-- TABLE 3: SIMULATION RESULTS
-- =====================================================
CREATE TABLE simulation_results (
    result_id SERIAL PRIMARY KEY,
    job_id VARCHAR(50),
    discipline VARCHAR(20),
    load_case VARCHAR(100),
    design_iteration VARCHAR(20),
    metric_name VARCHAR(100),
    metric_value DECIMAL(12,4),
    target_value DECIMAL(12,4),
    tolerance DECIMAL(8,4),
    meets_target BOOLEAN,
    body_region VARCHAR(50),
    measurement_location VARCHAR(100),
    FOREIGN KEY (job_id) REFERENCES simulation_jobs(job_id)
);

-- =====================================================
-- TABLE 4: PHYSICAL TEST DATA
-- =====================================================
CREATE TABLE physical_test_data (
    test_id VARCHAR(50) PRIMARY KEY,
    test_date DATE,
    discipline VARCHAR(20),
    load_case VARCHAR(100),
    prototype_build VARCHAR(20),
    metric_name VARCHAR(100),
    measured_value DECIMAL(12,4),
    body_region VARCHAR(50),
    measurement_location VARCHAR(100),
    test_condition VARCHAR(100)
);

-- =====================================================
-- TABLE 5: CORRELATION MAPPING
-- =====================================================
CREATE TABLE correlation_mapping (
    mapping_id SERIAL PRIMARY KEY,
    job_id VARCHAR(50),
    test_id VARCHAR(50),
    design_iteration VARCHAR(20),
    correlation_coefficient DECIMAL(5,3),
    cora_score DECIMAL(5,3),
    bias_percent DECIMAL(6,2),
    rmse DECIMAL(10,4),
    validation_status VARCHAR(20),
    FOREIGN KEY (job_id) REFERENCES simulation_jobs(job_id),
    FOREIGN KEY (test_id) REFERENCES physical_test_data(test_id)
);

-- =====================================================
-- TABLE 6: COST REFERENCE
-- =====================================================
CREATE TABLE cost_reference (
    cost_id SERIAL PRIMARY KEY,
    core_hour_cost_usd DECIMAL(6,3),
    effective_from DATE,
    effective_to DATE
);

-- =====================================================
-- CREATE INDEXES FOR PERFORMANCE
-- =====================================================
CREATE INDEX idx_jobs_discipline ON simulation_jobs(discipline);
CREATE INDEX idx_jobs_status ON simulation_jobs(job_status);
CREATE INDEX idx_jobs_iteration ON simulation_jobs(design_iteration);
CREATE INDEX idx_jobs_timestamp ON simulation_jobs(submission_timestamp);
CREATE INDEX idx_results_job ON simulation_results(job_id);
CREATE INDEX idx_results_metric ON simulation_results(metric_name);
CREATE INDEX idx_metadata_quality ON model_metadata(min_element_quality);

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================
-- Count records in each table
SELECT 'simulation_jobs' as table_name, COUNT(*) as record_count FROM simulation_jobs
UNION ALL
SELECT 'model_metadata', COUNT(*) FROM model_metadata
UNION ALL
SELECT 'simulation_results', COUNT(*) FROM simulation_results
UNION ALL
SELECT 'physical_test_data', COUNT(*) FROM physical_test_data
UNION ALL
SELECT 'correlation_mapping', COUNT(*) FROM correlation_mapping
UNION ALL
SELECT 'cost_reference', COUNT(*) FROM cost_reference;
