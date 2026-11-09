-- Step 1: raw table for the EEA passenger car CO2 data (one row per registration record)
CREATE TABLE cars_raw (
    id                    bigint,
    country               text,
    vfn                   text,
    mp                    text,   -- manufacturer pooling
    mh                    text,   -- manufacturer name (EU standard)
    man                   text,   -- manufacturer name (OEM declaration)
    mms                   text,
    tan                   text,
    t                     text,
    va                    text,
    ve                    text,
    mk                    text,   -- make
    cn                    text,   -- commercial name
    ct                    text,
    cr                    text,
    r                     integer,  -- registrations
    m_kg                  numeric,
    mt                    numeric,
    enedc_g_km            numeric,
    ewltp_g_km            numeric,  -- CO2 (WLTP)
    ft                    text,   -- fuel type
    fm                    text,
    ec_cm3                numeric,
    ep_kw                 numeric,
    z_wh_km               numeric,
    it                    text,
    ernedc_g_km           numeric,
    erwltp_g_km           numeric,
    de                    numeric,
    vf                    numeric,
    status                text,   -- P = provisional, F = final
    year                  integer,
    date_of_registration  date,
    fuel_consumption      numeric,
    ech                   text,
    rlfi                  text,
    electric_range_km     numeric
);
