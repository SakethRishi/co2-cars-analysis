-- Step 6: how do vehicle mass and CO2 relate? (pure petrol and pure diesel cars only)
SELECT powertrain,
       (FLOOR(mass_kg / 250) * 250)::int AS mass_band_kg,
       SUM(registrations) AS cars,
       ROUND(AVG(co2_g_km), 1) AS avg_co2_g_km,
       ROUND(AVG(engine_power_kw), 1) AS avg_power_kw
FROM cars_clean
WHERE powertrain IN ('Petrol', 'Diesel')
  AND co2_g_km IS NOT NULL
  AND co2_g_km > 0
  AND mass_kg IS NOT NULL
GROUP BY powertrain, mass_band_kg
HAVING SUM(registrations) >= 1000
ORDER BY powertrain, mass_band_kg;
