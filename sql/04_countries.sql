-- Step 5: powertrain mix and average CO2 by country (29 reporting countries)
SELECT country,
       SUM(registrations) AS cars,
       ROUND(100.0 * SUM(registrations) FILTER (WHERE powertrain = 'Electric')
             / SUM(registrations), 1) AS electric_pct,
       ROUND(100.0 * SUM(registrations) FILTER (WHERE powertrain = 'Plug-in hybrid')
             / SUM(registrations), 1) AS plugin_hybrid_pct,
       ROUND(100.0 * SUM(registrations) FILTER (WHERE powertrain = 'Hybrid (non plug-in)')
             / SUM(registrations), 1) AS hybrid_pct,
       ROUND(SUM(co2_g_km * registrations)
             / SUM(registrations) FILTER (WHERE co2_g_km IS NOT NULL), 1) AS avg_co2_g_km
FROM cars_clean
GROUP BY country
HAVING SUM(registrations) >= 10000
ORDER BY electric_pct DESC;
