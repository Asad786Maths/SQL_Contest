/* ============================================================================
   PROJECT: Analyzing Business Metrics with SQL (Mineblocks KPI Analytics Contest)
   DATABASE ENVIRONMENT: SQLite (Pre-configured Mineblocks Database)
   ============================================================================
   NOTE ON DATABASE SETUP:
   The database is already set up and populated within SQLite using the
   Mineblocks dataset. Table creation (CREATE TABLE) and manual data insertion
   (INSERT INTO) steps are skipped to preserve the integrity of the raw data.

   DATABASE SCHEMA OVERVIEW:
   1. Table: purchases (2,000 rows)
      - id          (INT)  : Unique identifier for each purchase transaction
      - user_id     (INT)  : Identifier for the player making the purchase
      - price       (REAL) : Transaction amount (in USD)
      - refunded_at (TEXT) : Timestamp if the purchase was refunded (NULL if not refunded)
      - created_at  (TEXT) : Timestamp when the purchase was made

   2. Table: gameplays (14,000 rows)
      - id          (INT)  : Unique identifier for each gameplay session
      - user_id     (INT)  : Identifier for the player logging into the game
      - created_at  (TEXT) : Timestamp when the gameplay session started
      - platform    (TEXT) : Device/platform used to play (Web, iOS, Android)
   ============================================================================ */


-- ============================================================================
-- QUERY 1: Daily Revenue (Excluding Refunds)
-- Problem Statement: Calculate accurate net daily revenue from the 'purchases'
-- table by summing prices per day while excluding refunded transactions
-- (where refunded_at IS NOT NULL).
-- ============================================================================
SELECT
    DATE(created_at) AS purchase_date,
    ROUND(SUM(price), 2) AS daily_revenue
FROM purchases
WHERE refunded_at IS NULL
GROUP BY DATE(created_at)
ORDER BY purchase_date;


-- ============================================================================
-- QUERY 2: Daily Active Users (DAU)
-- Problem Statement: Determine Daily Active Users (DAU) by counting unique
-- players who logged gameplay sessions each day.
-- ============================================================================
SELECT
    DATE(created_at) AS gameplay_date,
    COUNT(DISTINCT user_id) AS DAU
FROM gameplays
GROUP BY DATE(created_at)
ORDER BY gameplay_date;


-- ============================================================================
-- QUERY 3: Daily Active Users (DAU) by Platform
-- Problem Statement: Break down daily unique active players across platforms
-- (Web, iOS, Android) to evaluate platform engagement over time.
-- ============================================================================
SELECT
    DATE(created_at) AS gameplay_date,
    platform,
    COUNT(DISTINCT user_id) AS DAU
FROM gameplays
GROUP BY DATE(created_at), platform
ORDER BY gameplay_date, platform;


-- ============================================================================
-- QUERY 4: Daily Average Revenue Per Purchasing User (Daily ARPPU)
-- Problem Statement: Compute daily ARPPU (net revenue divided by unique
-- purchasing users per day) to track average spending per buyer over time.
-- ============================================================================
SELECT
    DATE(created_at) AS purchase_date,
    ROUND(SUM(price) / COUNT(DISTINCT user_id), 2) AS daily_ARPPU
FROM purchases
WHERE refunded_at IS NULL
GROUP BY DATE(created_at)
ORDER BY purchase_date;


-- ============================================================================
-- QUERY 5: Daily Average Revenue Per User (Daily ARPU)
-- Problem Statement: Calculate Daily ARPU by combining net daily revenue with
-- daily unique active players (DAU) and dividing daily revenue by total
-- daily players to measure monetization across all active players.
-- ============================================================================
WITH daily_revenue AS (
    SELECT
        DATE(created_at) AS dt,
        ROUND(SUM(price), 2) AS rev
    FROM purchases
    WHERE refunded_at IS NULL
    GROUP BY DATE(created_at)
),
daily_players AS (
    SELECT
        DATE(created_at) AS dt,
        COUNT(DISTINCT user_id) AS players
    FROM gameplays
    GROUP BY DATE(created_at)
)
SELECT
    daily_revenue.dt,
    ROUND(1.0 * daily_revenue.rev / daily_players.players, 2) AS daily_ARPU
FROM daily_revenue
JOIN daily_players
    USING (dt)
ORDER BY daily_revenue.dt;


-- ============================================================================
-- QUERY 6: Daily 1-Day Retention Rate (%)
-- Problem Statement: Calculate the daily 1-day retention rate (percentage of
-- Day N players who return to play again on Day N+1) using a LEFT JOIN so
-- non-returning players remain included in the denominator.
-- ============================================================================
SELECT
    DATE(g1.created_at) AS dt,
    COUNT(DISTINCT g1.user_id) AS total_users,
    COUNT(DISTINCT g2.user_id) AS retained_users,
    ROUND(100.0 * COUNT(DISTINCT g2.user_id) / COUNT(DISTINCT g1.user_id), 2) AS retention_rate_pct
FROM gameplays AS g1
LEFT JOIN gameplays AS g2
    ON g1.user_id = g2.user_id
   AND DATE(g1.created_at) = DATE(DATETIME(g2.created_at, '-1 day'))
GROUP BY DATE(g1.created_at)
ORDER BY dt;

-- ============================================================================
-- EXTRA QUERY 1: Repeat Purchase Rate 
-- Problem Statement: Calculate the percentage of non-refunded buyers who
-- make more than one purchase.
-- ============================================================================
SELECT
    COUNT(DISTINCT p1.user_id) AS total_unique_buyers,
    COUNT(DISTINCT p2.user_id) AS repeat_buyers,
    ROUND(100.0 * COUNT(DISTINCT p2.user_id) / COUNT(DISTINCT p1.user_id), 2) AS repeat_purchase_rate_pct
FROM purchases AS p1
LEFT JOIN purchases AS p2
    ON p1.user_id = p2.user_id
   AND p1.id < p2.id
   AND p2.refunded_at IS NULL
WHERE p1.refunded_at IS NULL;


-- ============================================================================
-- EXTRA QUERY 2: 7-Day Retention Rate (Day N to Day N+7)
-- Problem Statement: Calculate the percentage of unique players active on
-- Day N who return to play again 7 days later (Day N+7) using a LEFT JOIN
-- so non-returning players stay in the denominator.
-- ============================================================================
SELECT
    DATE(g1.created_at) AS dt,
    COUNT(DISTINCT g1.user_id) AS total_users,
    COUNT(DISTINCT g2.user_id) AS retained_users,
    ROUND(100.0 * COUNT(DISTINCT g2.user_id) / COUNT(DISTINCT g1.user_id), 2) AS retention_7d_pct
FROM gameplays AS g1
LEFT JOIN gameplays AS g2
    ON g1.user_id = g2.user_id
   AND DATE(g1.created_at) = DATE(DATETIME(g2.created_at, '-7 day'))
GROUP BY DATE(g1.created_at)
ORDER BY dt;


-- ============================================================================
-- EXTRA QUERY 3: Top 5 Highest Net Revenue Days (Spikes)
-- Problem Statement: Identify the five dates with the highest non-refunded
-- daily revenue to spotlight major monetization spikes.
-- ============================================================================
SELECT
    DATE(created_at) AS purchase_date,
    ROUND(SUM(price), 2) AS daily_revenue
FROM purchases
WHERE refunded_at IS NULL
GROUP BY DATE(created_at)
ORDER BY daily_revenue DESC
LIMIT 5;


-- ============================================================================
-- EXTRA QUERY 4: Top 5 Highest DAU Days (Traffic Spikes)
-- Problem Statement: Identify the five dates with the highest Daily Active
-- Users (DAU) to spotlight player engagement spikes.
-- ============================================================================
SELECT
    DATE(created_at) AS gameplay_date,
    COUNT(DISTINCT user_id) AS dau
FROM gameplays
GROUP BY DATE(created_at)
ORDER BY dau DESC
LIMIT 5;


-- ============================================================================
-- EXTRA QUERY 5: Daily DAU vs. Net Revenue & Net Orders (Pre-Aggregated CTEs)
-- Problem Statement: Combine daily active users with daily non-refunded
-- orders and net revenue using separate daily CTEs so row multiplication
-- does not inflate revenue or order counts.
-- ============================================================================
WITH daily_players AS (
    SELECT
        DATE(created_at) AS dt,
        COUNT(DISTINCT user_id) AS dau
    FROM gameplays
    GROUP BY DATE(created_at)
),
daily_purchases AS (
    SELECT
        DATE(created_at) AS dt,
        COUNT(id) AS net_orders,
        ROUND(SUM(price), 2) AS net_revenue
    FROM purchases
    WHERE refunded_at IS NULL
    GROUP BY DATE(created_at)
)
SELECT
    daily_players.dt,
    daily_players.dau,
    daily_purchases.net_orders,
    daily_purchases.net_revenue
FROM daily_players
JOIN daily_purchases
    ON daily_players.dt = daily_purchases.dt
ORDER BY daily_purchases.net_revenue DESC;
