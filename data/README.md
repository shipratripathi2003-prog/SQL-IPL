# IPL Database Management System

A normalised MySQL 8 database for 17 seasons of Indian Premier League cricket (2008–2024): every match and every ball, designed in third normal form and queried with views, stored procedures, triggers, transactions, indexes and 18 analysis queries.

**DBMS course project** · MSc Mathematics with Data Science and AI, CSJM University

| Team member | Roll no. |
| --- | --- |
| Shipra Tripathi | 25225100028 |
| Pallavi Yadav | 25225100020 |

---

## Dataset

**IPL Complete Dataset (2008–2024)**, Kaggle: https://www.kaggle.com/datasets/patrickb1912/ipl-complete-dataset-20082020

| File | Rows | Columns | One row per |
| --- | --- | --- | --- |
| `matches.csv` | about 1,095 | 20 | match |
| `deliveries.csv` | about 260,920 | 17 | ball bowled |

Original ball-by-ball data: [Cricsheet](https://cricsheet.org/). See [`data/README.md`](data/README.md) for how to add the files.

## Repository structure

```
ipl-dbms-project/
├── .github/workflows/run-sql.yml      runs all SQL on a MySQL 8 server on every push
├── data/                              put matches.csv and deliveries.csv here
├── docs/                              ER diagrams and the presentation
├── sql/
│   ├── 00_create_database_and_staging.sql
│   ├── 01_load_csv_data.sql
│   ├── 02_schema_3nf.sql
│   ├── 03_functions.sql
│   ├── 04_etl.sql
│   ├── 05_data_quality_checks.sql
│   ├── 06_views.sql
│   ├── 07_stored_procedures.sql
│   ├── 08_triggers.sql
│   ├── 09_transaction_demo.sql
│   ├── 10_indexing_demo.sql
│   └── 11_analysis_queries.sql
└── ipl_dbms_project_all_in_one.sql    the same SQL in one file, for MySQL Workbench
```

## How to run

### 1. On GitHub (no installation)

1. Add the two CSV files to `data/` (or set Kaggle secrets, see [`data/README.md`](data/README.md)).
2. Push to GitHub. The **Run IPL DBMS SQL** workflow starts a MySQL 8.0 server, runs the 12 files in order and prints every result.
3. Open the **Actions** tab › the latest run to see the output of each file.
4. Download **ipl-dbms-results** (bottom of the run page) for the query results as text files.

### 2. In MySQL Workbench (on your own computer)

1. Download `matches.csv` and `deliveries.csv` from the Kaggle link above.
2. In Workbench, run `SHOW VARIABLES LIKE 'secure_file_priv';` to find MySQL's upload folder (on Windows usually `C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\`).
3. Copy both CSV files into that folder.
4. Open `ipl_dbms_project_all_in_one.sql`. If your folder differs, change the two paths in PART 2 (use `/`, not `\`).
5. Run the whole script with **Ctrl+Shift+Enter**.

This way needs no extra settings and avoids *Error 3948: Loading local data is disabled*.

### 3. From the command line

From the repository root:

```bash
for f in sql/*.sql; do mysql -u root -p --local-infile=1 --table < "$f"; done
```

## Database design

**Conceptual ER diagram**

![Conceptual ER diagram](docs/er_diagram_conceptual.png)

**Resultant schema after normalisation** — 8 tables, 18 foreign keys, 5 generated columns

![Resultant ER diagram](docs/er_diagram_resultant.png)

| Table | Primary key | Holds |
| --- | --- | --- |
| `seasons` | `season_year` | one IPL edition |
| `teams` | `team_id` | one team name and its franchise |
| `venues` | `venue_id` | one stadium and its city |
| `players` | `player_id` | one player |
| `umpires` | `umpire_id` | one umpire |
| `matches` | `match_id` | one match (9 foreign keys) |
| `deliveries` | `delivery_id` | one ball (8 foreign keys) |
| `match_result_audit` | `audit_id` | every change of a match winner (filled by a trigger) |

**Normalisation:** 1NF gives every ball its own key; 2NF moves match-level facts (season, venue, teams, result) out of each ball into `matches`; 3NF moves city into `venues` and every name into its own lookup table. Batting and bowling team stay in `deliveries` on purpose, to save a join; an `innings` table would remove that last partial dependency.

## DBMS features used

| Feature | Where |
| --- | --- |
| Staging tables and `LOAD DATA LOCAL INFILE` | `00`, `01` |
| Primary, foreign, unique keys; `CHECK`; `ENUM`; `NOT NULL` | `02` |
| Generated (computed) columns for cricket rules | `02` |
| Stored functions: `fn_clean`, `fn_strike_rate`, `fn_economy` | `03` |
| ETL with `INSERT … SELECT` and joins | `04` |
| Data-quality checks | `05` |
| 4 views | `06` |
| 4 stored procedures (IN and OUT parameters) | `07` |
| 2 triggers (validation with `SIGNAL`, audit log) | `08` |
| Transaction with `SAVEPOINT` and `ROLLBACK` | `09` |
| Index measured with `EXPLAIN ANALYZE` | `10` |
| 18 queries: joins, `GROUP BY`/`HAVING`, CTEs, window functions, `CASE` pivots, `EXISTS` | `11` |

## The 18 analysis queries

| # | Question | # | Question |
| --- | --- | --- | --- |
| Q1 | Matches per season | Q10 | Orange Cap of every season |
| Q2 | Wins by franchise | Q11 | Purple Cap of every season |
| Q3 | Title winners | Q12 | Hundreds and fifties per player |
| Q4 | Does winning the toss help? | Q13 | Run rate by phase across seasons |
| Q5 | Top run scorers | Q14 | Venue average score and bat-first win % |
| Q6 | Top wicket takers | Q15 | Most Player-of-the-Match awards |
| Q7 | Best strike rates | Q16 | Chase success by target size |
| Q8 | Best economy rates | Q17 | 50 runs and 3 wickets in one match |
| Q9 | Highest team totals | Q18 | Running count of titles |

## Requirements

MySQL **8.0.18 or newer** (window functions, CTEs, enforced `CHECK` constraints and `EXPLAIN ANALYZE`).

## Credits

Data: Kaggle “IPL Complete Dataset (2008–2024)” by patrickb1912, built from [Cricsheet](https://cricsheet.org/) ball-by-ball data. Used for education.
