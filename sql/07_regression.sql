-- Step 8: how much does weight explain CO2? (simple linear regression in SQL)
-- Petrol and diesel only (electric = 0 g/km and would distort the relationship).
-- Run each query separately.

-- 8a) How many cars are in each 250 kg weight band? (check that bands are not tiny)
SELECT powertrain,
       FLOOR(mass_kg / 250) * 250 AS mass_band_kg,
       COUNT(*) AS cars
FROM cars_clean
WHERE powertrain IN ('Petrol', 'Diesel')
  AND mass_kg IS NOT NULL AND co2_g_km IS NOT NULL
GROUP BY 1, 2
ORDER BY 1, 2;

-- 8b) Regression: co2 = intercept + slope * mass
SELECT powertrain,
       COUNT(*)                                          AS cars,
       ROUND(regr_slope(co2_g_km, mass_kg)::numeric * 100, 2) AS extra_g_km_per_100kg,
       ROUND(regr_intercept(co2_g_km, mass_kg)::numeric, 1)   AS intercept,
       ROUND(regr_r2(co2_g_km, mass_kg)::numeric, 3)          AS r_squared,
       ROUND(corr(co2_g_km, mass_kg)::numeric, 3)             AS correlation
FROM cars_clean
WHERE powertrain IN ('Petrol', 'Diesel')
  AND mass_kg IS NOT NULL AND co2_g_km IS NOT NULL
GROUP BY powertrain;

-- 8c) Does engine power explain more than weight? (compare R-squared)
SELECT powertrain,
       ROUND(regr_r2(co2_g_km, engine_power_kw)::numeric, 3) AS r2_power,
       ROUND(regr_r2(co2_g_km, mass_kg)::numeric, 3)         AS r2_mass
FROM cars_clean
WHERE powertrain IN ('Petrol', 'Diesel')
  AND mass_kg IS NOT NULL AND engine_power_kw IS NOT NULL AND co2_g_km IS NOT NULL
GROUP BY powertrain;
