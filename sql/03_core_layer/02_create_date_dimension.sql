CREATE TABLE core_data_model.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    day_of_month INTEGER,
    day_name VARCHAR(20),
    day_of_week INTEGER,
    week_of_year INTEGER,
    month_number INTEGER,
    month_name VARCHAR(20),
    quarter_number INTEGER,
    year_number INTEGER,
    is_weekend BOOLEAN
);

INSERT INTO core_data_model.dim_date (
    date_key,
    full_date,
    day_of_month,
    day_name,
    day_of_week,
    week_of_year,
    month_number,
    month_name,
    quarter_number,
    year_number,
    is_weekend
)
SELECT
    TO_CHAR(calendar_date, 'YYYYMMDD')::INTEGER,
    calendar_date,
    EXTRACT(DAY FROM calendar_date)::INTEGER,
    TRIM(TO_CHAR(calendar_date, 'Day')),
    EXTRACT(ISODOW FROM calendar_date)::INTEGER,
    EXTRACT(WEEK FROM calendar_date)::INTEGER,
    EXTRACT(MONTH FROM calendar_date)::INTEGER,
    TRIM(TO_CHAR(calendar_date, 'Month')),
    EXTRACT(QUARTER FROM calendar_date)::INTEGER,
    EXTRACT(YEAR FROM calendar_date)::INTEGER,
    EXTRACT(ISODOW FROM calendar_date) IN (6, 7)

FROM GENERATE_SERIES(
    DATE '2025-01-01',
    DATE '2027-12-31',
    INTERVAL '1 day'
) AS generated_dates(calendar_date);