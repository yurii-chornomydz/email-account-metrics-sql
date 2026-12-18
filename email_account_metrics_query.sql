-- Account and email metrics by date, country and account settings (BigQuery)
-- Keeps only countries that are in the top 10 by accounts or by sent emails

-- Account metrics
WITH account_metrics AS (
  SELECT
    s.date AS date,
    sp.country AS country,
    a.send_interval AS send_interval,
    a.is_verified AS is_verified,
    a.is_unsubscribed AS is_unsubscribed,
    COUNT(DISTINCT a.id) AS account_cnt,
    0 AS sent_msg,
    0 AS open_msg,
    0 AS visit_msg
  FROM `DA.account` a
  JOIN `DA.account_session` acs ON a.id = acs.account_id
  JOIN `DA.session` s ON acs.ga_session_id = s.ga_session_id
  JOIN `DA.session_params` sp ON acs.ga_session_id = sp.ga_session_id
  GROUP BY 1, 2, 3, 4, 5
),

-- Email metrics
email_metrics AS (
  SELECT
    DATE_ADD(s.date, INTERVAL es.sent_date DAY) AS date,
    sp.country AS country,
    a.send_interval AS send_interval,
    a.is_verified AS is_verified,
    a.is_unsubscribed AS is_unsubscribed,
    0 AS account_cnt,
    COUNT(es.id_message) AS sent_msg,
    COUNT(eo.id_message) AS open_msg,
    COUNT(ev.id_message) AS visit_msg
  FROM `DA.email_sent` es
  LEFT JOIN `DA.email_open` eo ON es.id_message = eo.id_message
  LEFT JOIN `DA.email_visit` ev ON es.id_message = ev.id_message
  JOIN `DA.account` a ON es.id_account = a.id
  JOIN `DA.account_session` acs ON a.id = acs.account_id
  JOIN `DA.session` s ON acs.ga_session_id = s.ga_session_id
  JOIN `DA.session_params` sp ON acs.ga_session_id = sp.ga_session_id
  GROUP BY 1, 2, 3, 4, 5
),

-- Combine metrics
union_tables AS (
  SELECT date, country, send_interval, is_verified, is_unsubscribed,
    account_cnt, 0 AS sent_msg, 0 AS open_msg, 0 AS visit_msg
  FROM account_metrics

  UNION ALL

  SELECT date, country, send_interval, is_verified, is_unsubscribed,
    0 AS account_cnt, sent_msg, open_msg, visit_msg
  FROM email_metrics
),

-- Aggregate across all segments
aggregated_data AS (
  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    SUM(account_cnt) AS account_cnt,
    SUM(sent_msg)    AS sent_msg,
    SUM(open_msg)    AS open_msg,
    SUM(visit_msg)   AS visit_msg
  FROM union_tables
  GROUP BY 1, 2, 3, 4, 5
),

-- Country totals and ranks
country_ranks AS (
  SELECT
    country,
    SUM(account_cnt) AS total_country_account_cnt,
    SUM(sent_msg)    AS total_country_sent_cnt,
    DENSE_RANK() OVER (ORDER BY SUM(account_cnt) DESC) AS rank_total_country_account_cnt,
    DENSE_RANK() OVER (ORDER BY SUM(sent_msg) DESC)    AS rank_total_country_sent_cnt
  FROM aggregated_data
  GROUP BY country
)

-- Final query
SELECT
  a.date,
  a.country,
  a.send_interval,
  a.is_verified,
  a.is_unsubscribed,
  a.account_cnt,
  a.sent_msg,
  a.open_msg,
  a.visit_msg,
  cr.total_country_account_cnt,
  cr.total_country_sent_cnt,
  cr.rank_total_country_account_cnt,
  cr.rank_total_country_sent_cnt
FROM aggregated_data a
JOIN country_ranks cr ON a.country = cr.country
WHERE cr.rank_total_country_account_cnt <= 10
   OR cr.rank_total_country_sent_cnt <= 10
ORDER BY a.date, a.country
