CREATE TABLE core_data_model.dim_country (
    country_key SERIAL PRIMARY KEY,
    country_id VARCHAR(10) UNIQUE NOT NULL,
    country_name VARCHAR(100),
    region VARCHAR(100),
    currency_code VARCHAR(10)
);

INSERT INTO core_data_model.dim_country (
    country_id,
    country_name,
    region,
    currency_code
)
SELECT
    country_id,
    country_name,
    region,
    currency_code
FROM staging_data.countries;


CREATE TABLE core_data_model.dim_device (
    device_key SERIAL PRIMARY KEY,
    device_id VARCHAR(10) UNIQUE NOT NULL,
    device_name VARCHAR(100),
    operating_system VARCHAR(100),
    device_category VARCHAR(100)
);

INSERT INTO core_data_model.dim_device (
    device_id,
    device_name,
    operating_system,
    device_category
)
SELECT
    device_id,
    device_name,
    operating_system,
    device_category
FROM staging_data.devices;


CREATE TABLE core_data_model.dim_developer (
    developer_key SERIAL PRIMARY KEY,
    developer_id VARCHAR(10) UNIQUE NOT NULL,
    developer_name VARCHAR(150),
    developer_tier VARCHAR(50),
    country_id VARCHAR(10),
    onboard_date DATE,
    active_flag VARCHAR(1)
);

INSERT INTO core_data_model.dim_developer (
    developer_id,
    developer_name,
    developer_tier,
    country_id,
    onboard_date,
    active_flag
)
SELECT
    developer_id,
    developer_name,
    developer_tier,
    country_id,
    onboard_date,
    active_flag
FROM staging_data.developers;


CREATE TABLE core_data_model.dim_game (
    game_key SERIAL PRIMARY KEY,
    game_id VARCHAR(10) UNIQUE NOT NULL,
    game_name VARCHAR(150),
    developer_id VARCHAR(10),
    category VARCHAR(100),
    monetization_model VARCHAR(100),
    release_date DATE,
    content_rating VARCHAR(50),
    active_flag VARCHAR(1)
);

INSERT INTO core_data_model.dim_game (
    game_id,
    game_name,
    developer_id,
    category,
    monetization_model,
    release_date,
    content_rating,
    active_flag
)
SELECT
    game_id,
    game_name,
    developer_id,
    category,
    monetization_model,
    release_date,
    content_rating,
    active_flag
FROM staging_data.games;


CREATE TABLE core_data_model.dim_user (
    user_key SERIAL PRIMARY KEY,
    user_id VARCHAR(10) UNIQUE NOT NULL,
    signup_date DATE,
    country_id VARCHAR(10),
    primary_device_id VARCHAR(10),
    acquisition_channel VARCHAR(100),
    user_segment VARCHAR(100),
    marketing_opt_in VARCHAR(1)
);

INSERT INTO core_data_model.dim_user (
    user_id,
    signup_date,
    country_id,
    primary_device_id,
    acquisition_channel,
    user_segment,
    marketing_opt_in
)
SELECT
    user_id,
    signup_date,
    country_id,
    primary_device_id,
    acquisition_channel,
    user_segment,
    marketing_opt_in
FROM staging_data.users;