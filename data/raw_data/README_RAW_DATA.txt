PlayIQ Raw Data Package
========================

Purpose:
Synthetic Google Play-style data for the PlayIQ Loyalty & Monitoring analytics project.

TOTAL ROWS: 102,000
- users.csv: 5,000
- developers.csv: 200
- games.csv: 800
- countries.csv: 20
- devices.csv: 8
- transactions.csv: 35,000
- installs.csv: 35,000
- sessions.csv: 23,972
- monitoring_events.csv: 2,000

Recommended PostgreSQL raw_data load order:
1. countries.csv
2. devices.csv
3. developers.csv
4. games.csv
5. users.csv
6. transactions.csv
7. installs.csv
8. sessions.csv
9. monitoring_events.csv

Important:
This is synthetic interview-practice data, not Google internal data.
The data contains deliberately embedded anomalies that we will later use for monitoring and root-cause analysis.
Do not derive loyalty as a raw input; we will calculate loyalty from user behavior in the staging/business-mart stages.
