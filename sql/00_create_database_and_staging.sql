-- IPL Database Management System · file 1 of 12 · 00_create_database_and_staging.sql
-- Run the files in numerical order (the GitHub workflow does this automatically).

/* =============================================================================
   PART 1 : DATABASE + STAGING TABLES
   Staging = an exact copy of the CSV, every column as text, so loading never
   fails on bad values. Cleaning happens later in SQL.
   ============================================================================= */
DROP DATABASE IF EXISTS ipl_db;
CREATE DATABASE ipl_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE ipl_db;

CREATE TABLE stg_matches (
    id              VARCHAR(20),
    season          VARCHAR(20),
    city            VARCHAR(100),
    match_date      VARCHAR(20),
    match_type      VARCHAR(50),
    player_of_match VARCHAR(100),
    venue           VARCHAR(200),
    team1           VARCHAR(100),
    team2           VARCHAR(100),
    toss_winner     VARCHAR(100),
    toss_decision   VARCHAR(20),
    winner          VARCHAR(100),
    result          VARCHAR(30),
    result_margin   VARCHAR(20),
    target_runs     VARCHAR(20),
    target_overs    VARCHAR(20),
    super_over      VARCHAR(5),
    method          VARCHAR(20),
    umpire1         VARCHAR(100),
    umpire2         VARCHAR(100)
);

CREATE TABLE stg_deliveries (
    match_id         VARCHAR(20),
    inning           VARCHAR(5),
    batting_team     VARCHAR(100),
    bowling_team     VARCHAR(100),
    over_no          VARCHAR(5),      -- "over" in the CSV (OVER is a reserved word)
    ball_no          VARCHAR(5),
    batter           VARCHAR(100),
    bowler           VARCHAR(100),
    non_striker      VARCHAR(100),
    batsman_runs     VARCHAR(5),
    extra_runs       VARCHAR(5),
    total_runs       VARCHAR(5),
    extras_type      VARCHAR(20),
    is_wicket        VARCHAR(5),
    player_dismissed VARCHAR(100),
    dismissal_kind   VARCHAR(50),
    fielder          VARCHAR(150)
);
-- IPL Database Management System · file 2 of 12 · 01_load_csv_data.sql
-- Run the files in numerical order (the GitHub workflow does this automatically).
USE ipl_db;

/* =============================================================================
   PART 2 : LOAD THE CSV FILES  (paths are relative to the repository root)
   Run the mysql client from the repository root with --local-infile=1.
   Alternative: right-click the table in Workbench -> Table Data Import Wizard.
   ============================================================================= */
LOAD DATA LOCAL INFILE 'data/matches.csv'
INTO TABLE stg_matches
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/deliveries.csv'
INTO TABLE stg_deliveries
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Expected: about 1,095 matches and 260,920 deliveries
SELECT (SELECT COUNT(*) FROM stg_matches)    AS staged_matches,
       (SELECT COUNT(*) FROM stg_deliveries) AS staged_deliveries;

-- Pre-check before the strict constraints of PART 3 (should be 0).
-- If not 0, inspect these rows before running PART 5.
SELECT COUNT(*) AS rows_where_total_differs
FROM stg_deliveries
WHERE CAST(total_runs AS SIGNED) <> CAST(batsman_runs AS SIGNED) + CAST(extra_runs AS SIGNED);
