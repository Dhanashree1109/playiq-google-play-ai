CREATE TABLE staging_data.countries AS
SELECT
    TRIM(country_id) AS country_id,
    TRIM(country_name) AS country_name,
    TRIM(region) AS region,
    UPPER(TRIM(currency_code)) AS currency_code
FROM raw_data.countries;


CREATE TABLE staging_data.devices AS
SELECT
    TRIM(device_id) AS device_id,
    TRIM(device_name) AS device_name,
    TRIM(operating_system) AS operating_system,
    TRIM(device_category) AS device_category
FROM raw_data.devices;


CREATE TABLE staging_data.developers AS
SELECT
    TRIM(developer_id) AS developer_id,
    TRIM(developer_name) AS developer_name,
    TRIM(developer_tier) AS developer_tier,
    TRIM(country_id) AS country_id,
    onboard_date,
    UPPER(TRIM(active_flag)) AS active_flag
FROM raw_data.developers;


CREATE TABLE staging_data.games AS
SELECT
    TRIM(game_id) AS game_id,
    TRIM(game_name) AS game_name,
    TRIM(developer_id) AS developer_id,
    TRIM(category) AS category,
    TRIM(monetization_model) AS monetization_model,
    release_date,
    TRIM(content_rating) AS content_rating,
    UPPER(TRIM(active_flag)) AS active_flag
FROM raw_data.games;


CREATE TABLE staging_data.users AS
SELECT
    TRIM(user_id) AS user_id,
    signup_date,
    TRIM(country_id) AS country_id,
    TRIM(primary_device_id) AS primary_device_id,
    TRIM(acquisition_channel) AS acquisition_channel,
    TRIM(user_segment) AS user_segment,
    UPPER(TRIM(marketing_opt_in)) AS marketing_opt_in
FROM raw_data.users;