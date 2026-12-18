# Email and Account Metrics: SQL Analysis and Looker Studio Dashboard

SQL query in Google BigQuery that builds a dataset of account and email campaign metrics, and a Looker Studio dashboard based on it.

## Dashboard

[Dashboard on Looker Studio](https://datastudio.google.com/reporting/83ea48cb-c62d-4cc0-996b-fb81a89e04a0)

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

- **Accounts by country:** the USA has the most accounts (12,384), followed by India (2,687) and Canada (2,067). The USA has about 4.6 times more accounts than India.
- **Sent emails by country:** the same three countries lead by emails sent: USA, India and Canada, then the United Kingdom, France and Italy.
- **Top 10 filter:** the dashboard shows 11 countries, because a country stays in the data if it is in the top 10 by accounts or by sent emails.
- **Trend over time:** daily sent emails grow from November, peak in December at about 6,000 per day, and fall to almost zero by the end of February.
