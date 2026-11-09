-- Step 2: clean view with a simple powertrain category
-- Fuel mode (fm) codes as they appear in the data:
--   E = electric, P = plug-in hybrid, H = hybrid (not plug-in),
--   M = mono-fuel (single fuel), B = bi-fuel, F = flex-fuel
DROP VIEW IF EXISTS cars_clean;

CREATE VIEW cars_clean AS
SELECT
    id,
    country,
    mh                AS manufacturer,
    mk                AS make,
    cn                AS model_name,
    ft                AS fuel_type,
    fm                AS fuel_mode,
    CASE
        WHEN fm = 'E'                              THEN 'Electric'
        WHEN fm = 'P'                              THEN 'Plug-in hybrid'
        WHEN fm = 'H'                              THEN 'Hybrid (non plug-in)'
        WHEN ft = 'petrol' AND fm = 'M'            THEN 'Petrol'
        WHEN ft = 'diesel' AND fm = 'M'            THEN 'Diesel'
        ELSE 'Other'
    END               AS powertrain,
    r                 AS registrations,
    m_kg              AS mass_kg,
    ewltp_g_km        AS co2_g_km,
    ep_kw             AS engine_power_kw,
    ec_cm3            AS engine_capacity_cm3,
    z_wh_km           AS electric_consumption_wh_km,
    electric_range_km,
    date_of_registration,
    -- merge manufacturer spellings that belong to the same company
    CASE
        WHEN mh LIKE 'TOYOTA%'                    THEN 'TOYOTA'
        WHEN mh LIKE 'STELLANTIS%'                THEN 'STELLANTIS'
        WHEN mh LIKE 'HYUNDAI%'                   THEN 'HYUNDAI'
        WHEN mh LIKE 'KIA%'                       THEN 'KIA'
        WHEN mh LIKE 'AUDI%'                      THEN 'AUDI'
        WHEN mh LIKE 'MERCEDES%'                  THEN 'MERCEDES-BENZ'
        WHEN mh IN ('BMW AG', 'BMW GMBH')         THEN 'BMW'
        WHEN mh LIKE 'FORD%'                      THEN 'FORD'
        WHEN mh LIKE 'MAZDA%' OR mh = 'CHANGAN MAZDA' THEN 'MAZDA'
        WHEN mh LIKE '%SUZUKI%'                   THEN 'SUZUKI'
        WHEN mh LIKE 'MITSUBISHI%'                THEN 'MITSUBISHI'
        WHEN mh LIKE 'BYD%'                       THEN 'BYD'
        WHEN mh = 'VOLKSWAGEN'                    THEN 'VOLKSWAGEN'
        ELSE mh
    END               AS manufacturer_group
FROM cars_raw
-- remove rows the EEA marks as duplicates or out of scope
WHERE mh NOT IN ('DUPLICATE', 'OUT OF SCOPE', 'UNKNOWN');
