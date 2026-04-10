# Project 1: SQL

This is Project 1 of UC Berkeley's CS186 (Introduction to Database Systems). The goal is to practice writing SQL queries using the [Lahman Baseball Statistics Database](http://www.seanlahman.com/baseball-archive/statistics/), which contains pitching, hitting, and fielding data for Major League Baseball from 1871 through 2019.

## Setup

- Make sure you have SQLite 3 and Python 3 installed.
- The database file is `lahman.db`.

## Usage

Open the database:

```bash
sqlite3 -header lahman.db
```

Run tests:

```bash
python3 test.py          # run all tests
python3 test.py -q 1i    # run a specific test
```

## Tasks

All queries are written in `proj1.sql`. Each task creates a SQL view:

- **q0**: Warm-up query
- **q1i-q1iv**: Basic SELECT, WHERE, GROUP BY, HAVING
- **q2i-q2iii**: JOINs (inner join, left outer join)
- **q3i-q3iii**: Aggregation and Slugging Percentage calculations
- **q4i-q4v**: Salary statistics, histograms, and year-over-year analysis

## References

- [Course website](https://cs186.gitbook.io/project/)
- [Lahman database documentation](http://www.seanlahman.com/files/database/readme2019.txt)
