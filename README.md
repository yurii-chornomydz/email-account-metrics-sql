# Email and Account Metrics: SQL Analysis and Looker Studio Dashboard

SQL query in Google BigQuery that builds a dataset of account and email campaign metrics, and a Looker Studio dashboard based on it.

## Dashboard

[Dashboard on Looker Studio](https://lookerstudio.google.com/reporting/83ea48cb-c62d-4cc0-996b-fb81a89e04a0)

## What the query does

- Counts accounts by date, country, send interval, email verification and unsubscribe status
- Counts sent, opened and visited emails (sent date = session date + days after sign-up)
- Combines both sets of metrics with `UNION ALL` and aggregates them into one table
- Ranks countries by total accounts and by total sent emails (`DENSE_RANK`)
- Keeps only countries that are in the top 10 by accounts or by sent emails

## Tools

- SQL (Google BigQuery): CTEs, JOINs, UNION ALL, window functions
- Looker Studio

## Files

- `email_account_metrics_query.sql`: the full query

## Key findings

(to be added)
