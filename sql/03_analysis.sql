-- Step 4, query 1: top 20 manufacturers by registrations,
-- average CO2 (WLTP, weighted by registrations) and electric share
SELECT manufacturer_group,
       SUM(registrations) AS cars,
       ROUND(SUM(co2_g_km * registrations)
             / SUM(registrations) FILTER (WHERE co2_g_km IS NOT NULL), 1) AS avg_co2_g_km,
       ROUND(100.0 * SUM(registrations) FILTER (WHERE powertrain = 'Electric')
             / SUM(registrations), 1) AS electric_share_pct
FROM cars_clean
GROUP BY manufacturer_group
ORDER BY cars DESC
LIMIT 20;
