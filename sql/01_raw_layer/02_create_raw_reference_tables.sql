CREATE TABLE raw_data.countries (
    country_id VARCHAR(10),
    country_name VARCHAR(100),
    region VARCHAR(100),
    currency_code VARCHAR(10)
);

CREATE TABLE raw_data.devices (
    device_id VARCHAR(10),
    device_name VARCHAR(100),
    operating_system VARCHAR(100),
    device_category VARCHAR(100)
);

CREATE TABLE raw_data.developers (
    developer_id VARCHAR(10),
    developer_name VARCHAR(150),
    developer_tier VARCHAR(50),
    country_id VARCHAR(10),
    onboard_date DATE,
    active_flag VARCHAR(1)
);

CREATE TABLE raw_data.games (
    game_id VARCHAR(10),
    game_name VARCHAR(150),
    developer_id VARCHAR(10),
    category VARCHAR(100),
    monetization_model VARCHAR(100),
    release_date DATE,
    content_rating VARCHAR(50),
    active_flag VARCHAR(1)
);

CREATE TABLE raw_data.users (
    user_id VARCHAR(10),
    signup_date DATE,
    country_id VARCHAR(10),
    primary_device_id VARCHAR(10),
    acquisition_channel VARCHAR(100),
    user_segment VARCHAR(100),
    marketing_opt_in VARCHAR(1)
);