-- One row per date, source, campaign, landing page, country and device.
-- Replace YOUR_PROJECT and YOUR_PROPERTY_ID with your own values.
CREATE SCHEMA IF NOT EXISTS `YOUR_PROJECT.reporting`
OPTIONS (location = 'US');

CREATE OR REPLACE VIEW `YOUR_PROJECT.reporting.v_leads_by_source` AS
WITH base AS (
  -- Open GA4's nested event data
  SELECT
    PARSE_DATE('%Y%m%d', event_date) AS event_day,
    event_name,
    event_timestamp,
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'page_location') AS page_url,
    geo.country AS country,
    device.category AS device,
    session_traffic_source_last_click.cross_channel_campaign.source AS source,
    session_traffic_source_last_click.cross_channel_campaign.medium AS medium,
    session_traffic_source_last_click.cross_channel_campaign.campaign_name AS campaign
  FROM `YOUR_PROJECT.analytics_YOUR_PROPERTY_ID.events_*`
),
sessions AS (
  -- Turn many events into one row per visit
  SELECT
    user_pseudo_id,
    session_id,
    MIN(event_day) AS date,
    COALESCE(MAX(source), '(not set)') AS source,
    COALESCE(MAX(medium), '(not set)') AS medium,
    COALESCE(MAX(campaign), '(not set)') AS campaign,
    ARRAY_AGG(REGEXP_EXTRACT(page_url, r'https?://[^/]+(/[^?#]*)')
      IGNORE NULLS ORDER BY event_timestamp LIMIT 1)[SAFE_OFFSET(0)] AS landing_page,
    MAX(country) AS country,
    MAX(device) AS device,
    COUNTIF(event_name = 'generate_lead') AS leads,
    -- Flag GTM Preview visits so tests are not counted as leads
    LOGICAL_OR(COALESCE(page_url LIKE '%gtm_debug%', FALSE)
      OR COALESCE(source = 'tagassistant.google.com', FALSE)) AS is_test
  FROM base
  WHERE user_pseudo_id IS NOT NULL AND session_id IS NOT NULL
  GROUP BY user_pseudo_id, session_id
)
SELECT
  date, source, medium, campaign, landing_page, country, device,
  COUNT(*) AS sessions,
  SUM(leads) AS leads
FROM sessions
WHERE NOT is_test
GROUP BY date, source, medium, campaign, landing_page, country, device;
