CREATE TABLE raw_data.transactions (
    transaction_id VARCHAR(20),
    transaction_timestamp TIMESTAMP,
    user_id VARCHAR(10),
    game_id VARCHAR(10),
    country_id VARCHAR(10),
    device_id VARCHAR(10),
    amount_usd NUMERIC(10,2),
    payment_method VARCHAR(50),
    transaction_status VARCHAR(20)
);

CREATE TABLE raw_data.installs (
    install_id VARCHAR(20),
    install_timestamp TIMESTAMP,
    user_id VARCHAR(10),
    game_id VARCHAR(10),
    country_id VARCHAR(10),
    device_id VARCHAR(10),
    install_status VARCHAR(20),
    failure_reason VARCHAR(100),
    install_duration_seconds INTEGER
);

CREATE TABLE raw_data.sessions (
    session_id VARCHAR(20),
    session_start TIMESTAMP,
    user_id VARCHAR(10),
    game_id VARCHAR(10),
    country_id VARCHAR(10),
    device_id VARCHAR(10),
    session_duration_minutes INTEGER,
    purchase_during_session VARCHAR(1),
    crash_flag VARCHAR(1)
);

CREATE TABLE raw_data.monitoring_events (
    monitoring_event_id VARCHAR(20),
    event_timestamp TIMESTAMP,
    pipeline_name VARCHAR(100),
    run_status VARCHAR(20),
    runtime_seconds INTEGER,
    freshness_delay_minutes INTEGER,
    sla_breached VARCHAR(1),
    failure_reason VARCHAR(100)
);