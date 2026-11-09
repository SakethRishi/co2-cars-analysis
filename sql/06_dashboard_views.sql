-- Step 7: small summary views for the Power BI dashboard
-- (Power BI loads these instead of the 10.8 million-row table)

CREATE OR REPLACE VIEW v_powertrain_share AS
SELECT powertrain,
       SUM(registrations) AS cars,
       ROUND(100.0 * SUM(registrations) / SUM(SUM(registrations)) OVER (), 1) AS share_pct
FROM cars_clean
GROUP BY powertrain;

CREATE OR REPLACE VIEW v_manufacturers AS
SELECT manufacturer_group,
       SUM(registrations) AS cars,
       ROUND(SUM(co2_g_km * registrations)
             / SUM(registrations) FILTER (WHERE co2_g_km IS NOT NULL), 1) AS avg_co2_g_km,
       ROUND(100.0 * SUM(registrations) FILTER (WHERE powertrain = 'Electric')
             / SUM(registrations), 1) AS electric_share_pct
FROM cars_clean
GROUP BY manufacturer_group
HAVING SUM(registrations) >= 20000;

CREATE OR REPLACE VIEW v_manufacturer_powertrain AS
SELECT manufacturer_group, powertrain, SUM(registrations) AS cars
FROM cars_clean
WHERE manufacturer_group IN (
    SELECT manufacturer_group FROM cars_clean
    GROUP BY manufacturer_group HAVING SUM(registrations) >= 100000)
GROUP BY manufacturer_group, powertrain;

CREATE OR REPLACE VIEW v_countries AS
SELECT country,
       SUM(registrations) AS cars,
       ROUND(100.0 * COALESCE(SUM(registrations) FILTER (WHERE powertrain = 'Electric'), 0)
             / SUM(registrations), 1) AS electric_pct,
       ROUND(100.0 * COALESCE(SUM(registrations) FILTER (WHERE powertrain = 'Plug-in hybrid'), 0)
             / SUM(registrations), 1) AS plugin_hybrid_pct,
       ROUND(100.0 * COALESCE(SUM(registrations) FILTER (WHERE powertrain = 'Hybrid (non plug-in)'), 0)
             / SUM(registrations), 1) AS hybrid_pct,
       ROUND(SUM(co2_g_km * registrations)
             / SUM(registrations) FILTER (WHERE co2_g_km IS NOT NULL), 1) AS avg_co2_g_km
FROM cars_clean
GROUP BY country;

CREATE OR REPLACE VIEW v_mass_co2 AS
SELECT powertrain,
       (FLOOR(mass_kg / 250) * 250)::int AS mass_band_kg,
       SUM(registrations) AS cars,
       ROUND(AVG(co2_g_km), 1) AS avg_co2_g_km,
       ROUND(AVG(engine_power_kw), 1) AS avg_power_kw
FROM cars_clean
WHERE powertrain IN ('Petrol', 'Diesel')
  AND co2_g_km IS NOT NULL AND co2_g_km > 0 AND mass_kg IS NOT NULL
GROUP BY powertrain, mass_band_kg
HAVING SUM(registrations) >= 1000;
