# EU Passenger Car CO2 Emissions: SQL + Power BI Analysis

An end-to-end analysis of **10.8 million newly registered passenger cars in the EU (2025, provisional data)**. I cleaned the raw data in PostgreSQL, built an interactive Power BI dashboard on top of it, and answered three business questions about the shift to electric cars and CO2 emissions.

## Business questions

1. How is the new-car market split by powertrain (petrol, diesel, hybrid, plug-in hybrid, electric), and how fast is electrification going in each country?
2. Which manufacturers have the lowest and highest average CO2 per car, and how does that relate to their powertrain mix?
3. How strongly does vehicle weight relate to CO2 emissions for petrol and diesel cars?

## Data

- Source: European Environment Agency (EEA), *Monitoring of CO2 emissions from passenger cars*, 2025 **provisional** data (status P). Reused with acknowledgement of the EEA as source.
- 10.83 million rows after cleaning; each row is one registered car.
- The raw file (about 2.5 GB) is **not** in this repository (see `.gitignore`). Download it from the EEA website and save it as `data/data.csv`.
- The EEA states that provisional data "may still contain inconsistencies and errors". Treat the figures as provisional.

## Tools and workflow

| Step | Tool | What I did |
|---|---|---|
| 1. Load | PostgreSQL 18, pgAdmin 4 | Created a table and imported the 2.5 GB CSV (`sql/01_create_table.sql`) |
| 2. Clean | SQL view | Removed rows labelled DUPLICATE, OUT OF SCOPE and UNKNOWN, merged manufacturer spellings, derived a `powertrain` column (`sql/02_clean_view.sql`) |
| 3. Analyse | SQL | Weighted averages, window functions, `FILTER`, `HAVING` (`sql/03` to `sql/05`) |
| 4. Summarise | SQL views | Small summary views so Power BI does not load 10.8M rows (`sql/06_dashboard_views.sql`) |
| 5. Quantify | SQL regression | Linear regression of CO2 on weight with `regr_slope`, `regr_r2`, `corr` (`sql/07_regression.sql`) |
| 6. Visualise | Power BI Desktop | 3-page dashboard with a DAX measure for electric share (`powerbi/co2-cars-analysis.pbix`) |

## Dashboard

![Overview page](images/01_overview.png)
![Manufacturers page](images/02_manufacturers.png)
![Weight vs CO2 page](images/03_weight_vs_co2.png)

- **Overview:** total new cars, electric share, powertrain split, electric share by country.
- **Manufacturers:** average CO2 per car and powertrain mix (100% stacked) by manufacturer.
- **Weight vs CO2:** average CO2 by 250 kg weight band for petrol and diesel.

## Key findings

- About **19% of new cars are fully electric**, across 29 reporting countries. Electrification differs strongly by country: Norway is around 96% and Denmark around 68%, while several countries are below 10%.
- Hybrids (non plug-in) are the largest single group, about a third of new cars.
- Manufacturers with a high share of electric and hybrid cars have a lower average CO2 per car. Volvo and BMW are among the lowest in the chart, Dacia and Mercedes-Benz among the highest.
- For both petrol and diesel, **average CO2 rises steadily with vehicle weight**. A simple linear regression (SQL, `sql/07_regression.sql`) quantifies it:

  | Fuel | Cars | Extra CO2 per +100 kg | R-squared |
  |---|---|---|---|
  | Diesel | 901,130 | about +9.9 g/km | 0.85 |
  | Petrol | 2,751,809 | about +10.9 g/km | 0.67 |

  Weight alone explains about 85% of the variation in diesel CO2 and about 67% in petrol. For petrol, engine power is the stronger single predictor (R-squared 0.79 vs 0.69 for weight, on cars with power data), while for diesel weight is much stronger (0.86 vs 0.34). So no single factor tells the whole story.

## Data-quality decisions and limitations

- Fuel-mode codes follow the EEA metadata: M mono-fuel, H hybrid, P plug-in hybrid, E electric, B bifuel, F flexfuel. The `powertrain` label is my own grouping of fuel type and fuel mode.
- Electric cars have CO2 = 0 in this data (tailpipe, WLTP), so manufacturer averages mix zero-emission and combustion cars. This does not include emissions from electricity production.
- Country shares for countries with fewer than 10,000 cars are excluded from the country chart (small samples, e.g. Malta).
- "Manufacturer" in the file is the **reporting legal entity**, not always the brand group, so I merged the obvious spellings (for example Stellantis, Toyota, Mercedes-Benz, BMW). Some entities are still separate.
- Averages are compared with the fleet average. The data contains no EU target values, so I do not claim that any manufacturer meets a target.
- Hybrid shares by country may depend on how each country reports hybrids. Romania shows an unusually high plug-in hybrid share that I could not explain from the data alone.
- The weight chart only shows 250 kg bands with at least 1,000 cars; the heaviest petrol bands have only a handful of cars and are excluded.
- This is a snapshot of provisional data for one year. It shows association (weight and CO2), not causation.

## How to reproduce

1. Install PostgreSQL and create a database.
2. Download the EEA 2025 provisional CSV into `data/data.csv`.
3. Run `sql/01` to `sql/07` in order in pgAdmin (import the CSV after step 01 with header on and escape character `"`).
4. Open `powerbi/co2-cars-analysis.pbix` and point the PostgreSQL connection to your database.

## Next steps

- Multiple regression (weight and power together) in Python.
- Add 2023 and 2024 data to show the trend over time.
