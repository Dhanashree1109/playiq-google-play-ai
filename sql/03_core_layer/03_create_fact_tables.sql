CREATE TABLE core_data_model.fact_transaction (
    transaction_key BIGSERIAL PRIMARY KEY,

    transaction_id VARCHAR(20) UNIQUE NOT NULL,

    date_key INTEGER,
    user_key INTEGER,
    game_key INTEGER,
    country_key INTEGER,
    device_key INTEGER,

    transaction_timestamp TIMESTAMP,
    amount_usd NUMERIC(10,2),
    payment_method VARCHAR(50),
    transaction_status VARCHAR(20),

    FOREIGN KEY (date_key)
        REFERENCES core_data_model.dim_date(date_key),

    FOREIGN KEY (user_key)
        REFERENCES core_data_model.dim_user(user_key),

    FOREIGN KEY (game_key)
        REFERENCES core_data_model.dim_game(game_key),

    FOREIGN KEY (country_key)
        REFERENCES core_data_model.dim_country(country_key),

    FOREIGN KEY (device_key)
        REFERENCES core_data_model.dim_device(device_key)
);

-- #populate
INSERT INTO core_data_model.fact_transaction (
    transaction_id,
    date_key,
    user_key,
    game_key,
    country_key,
    device_key,
    transaction_timestamp,
    amount_usd,
    payment_method,
    transaction_status
)
SELECT
    transaction.transaction_id,

    date_dimension.date_key,
    user_dimension.user_key,
    game_dimension.game_key,
    country_dimension.country_key,
    device_dimension.device_key,

    transaction.transaction_timestamp,
    transaction.amount_usd,
    transaction.payment_method,
    transaction.transaction_status

FROM staging_data.transactions AS transaction

JOIN core_data_model.dim_date AS date_dimension
    ON DATE(transaction.transaction_timestamp) = date_dimension.full_date

JOIN core_data_model.dim_user AS user_dimension
    ON transaction.user_id = user_dimension.user_id

JOIN core_data_model.dim_game AS game_dimension
    ON transaction.game_id = game_dimension.game_id

JOIN core_data_model.dim_country AS country_dimension
    ON transaction.country_id = country_dimension.country_id

JOIN core_data_model.dim_device AS device_dimension
    ON transaction.device_id = device_dimension.device_id;


-- #fact_install

CREATE TABLE core_data_model.fact_install (
    install_key BIGSERIAL PRIMARY KEY,

    install_id VARCHAR(20) UNIQUE NOT NULL,

    date_key INTEGER,
    user_key INTEGER,
    game_key INTEGER,
    country_key INTEGER,
    device_key INTEGER,

    install_timestamp TIMESTAMP,
    install_status VARCHAR(20),
    failure_reason VARCHAR(100),
    install_duration_seconds INTEGER,

    FOREIGN KEY (date_key)
        REFERENCES core_data_model.dim_date(date_key),

    FOREIGN KEY (user_key)
        REFERENCES core_data_model.dim_user(user_key),

    FOREIGN KEY (game_key)
        REFERENCES core_data_model.dim_game(game_key),

    FOREIGN KEY (country_key)
        REFERENCES core_data_model.dim_country(country_key),

    FOREIGN KEY (device_key)
        REFERENCES core_data_model.dim_device(device_key)
);

-- #populate
INSERT INTO core_data_model.fact_install (
    install_id,
    date_key,
    user_key,
    game_key,
    country_key,
    device_key,
    install_timestamp,
    install_status,
    failure_reason,
    install_duration_seconds
)
SELECT
    install.install_id,
    date_dimension.date_key,
    user_dimension.user_key,
    game_dimension.game_key,
    country_dimension.country_key,
    device_dimension.device_key,
    install.install_timestamp,
    install.install_status,
    install.failure_reason,
    install.install_duration_seconds

FROM staging_data.installs AS install

JOIN core_data_model.dim_date AS date_dimension
    ON DATE(install.install_timestamp) = date_dimension.full_date

JOIN core_data_model.dim_user AS user_dimension
    ON install.user_id = user_dimension.user_id

JOIN core_data_model.dim_game AS game_dimension
    ON install.game_id = game_dimension.game_id

JOIN core_data_model.dim_country AS country_dimension
    ON install.country_id = country_dimension.country_id

JOIN core_data_model.dim_device AS device_dimension
    ON install.device_id = device_dimension.device_id;


-- #fact_session

CREATE TABLE core_data_model.fact_session (
    session_key BIGSERIAL PRIMARY KEY,

    session_id VARCHAR(20) UNIQUE NOT NULL,

    date_key INTEGER,
    user_key INTEGER,
    game_key INTEGER,
    country_key INTEGER,
    device_key INTEGER,

    session_start TIMESTAMP,
    session_duration_minutes INTEGER,
    purchase_during_session VARCHAR(1),
    crash_flag VARCHAR(1),

    FOREIGN KEY (date_key)
        REFERENCES core_data_model.dim_date(date_key),

    FOREIGN KEY (user_key)
        REFERENCES core_data_model.dim_user(user_key),

    FOREIGN KEY (game_key)
        REFERENCES core_data_model.dim_game(game_key),

    FOREIGN KEY (country_key)
        REFERENCES core_data_model.dim_country(country_key),

    FOREIGN KEY (device_key)
        REFERENCES core_data_model.dim_device(device_key)
);


-- #populate
INSERT INTO core_data_model.fact_session (
    session_id,
    date_key,
    user_key,
    game_key,
    country_key,
    device_key,
    session_start,
    session_duration_minutes,
    purchase_during_session,
    crash_flag
)
SELECT
    session.session_id,
    date_dimension.date_key,
    user_dimension.user_key,
    game_dimension.game_key,
    country_dimension.country_key,
    device_dimension.device_key,
    session.session_start,
    session.session_duration_minutes,
    session.purchase_during_session,
    session.crash_flag

FROM staging_data.sessions AS session

JOIN core_data_model.dim_date AS date_dimension
    ON DATE(session.session_start) = date_dimension.full_date

JOIN core_data_model.dim_user AS user_dimension
    ON session.user_id = user_dimension.user_id

JOIN core_data_model.dim_game AS game_dimension
    ON session.game_id = game_dimension.game_id

JOIN core_data_model.dim_country AS country_dimension
    ON session.country_id = country_dimension.country_id

JOIN core_data_model.dim_device AS device_dimension
    ON session.device_id = device_dimension.device_id;


-- #fact_pipeline_run

CREATE TABLE core_data_model.fact_pipeline_run (
    pipeline_run_key BIGSERIAL PRIMARY KEY,

    monitoring_event_id VARCHAR(20) UNIQUE NOT NULL,

    date_key INTEGER,

    event_timestamp TIMESTAMP,
    pipeline_name VARCHAR(100),
    run_status VARCHAR(20),
    runtime_seconds INTEGER,
    freshness_delay_minutes INTEGER,
    sla_breached VARCHAR(1),
    failure_reason VARCHAR(100),

    FOREIGN KEY (date_key)
        REFERENCES core_data_model.dim_date(date_key)
);

-- #populate
INSERT INTO core_data_model.fact_pipeline_run (
    monitoring_event_id,
    date_key,
    event_timestamp,
    pipeline_name,
    run_status,
    runtime_seconds,
    freshness_delay_minutes,
    sla_breached,
    failure_reason
)
SELECT
    monitoring.monitoring_event_id,
    date_dimension.date_key,
    monitoring.event_timestamp,
    monitoring.pipeline_name,
    monitoring.run_status,
    monitoring.runtime_seconds,
    monitoring.freshness_delay_minutes,
    monitoring.sla_breached,
    monitoring.failure_reason

FROM staging_data.monitoring_events AS monitoring

JOIN core_data_model.dim_date AS date_dimension
    ON DATE(monitoring.event_timestamp) = date_dimension.full_date;