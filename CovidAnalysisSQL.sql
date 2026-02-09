

USE PortfolioProject;
GO

/* =========================================================
   1. BASIC DATA VALIDATION
   Check if data is loaded correctly
   ========================================================= */

-- Total rows in CovidDeaths table
SELECT COUNT(*) AS TotalRows
FROM dbo.CovidDeaths;

-- Preview sample records
SELECT TOP 10 *
FROM dbo.CovidDeaths;

-- Total rows in CovidVaccinations table
SELECT COUNT(*) AS TotalRows
FROM dbo.CovidVaccinations;

-- Preview sample records
SELECT TOP 10 *
FROM dbo.CovidVaccinations;


/* =========================================================
   2. SELECT REQUIRED DATA FOR ANALYSIS
   ========================================================= */

SELECT
    location,
    date,
    total_cases,
    new_cases,
    population
FROM CovidDeaths
ORDER BY location, date;


/* =========================================================
   3. TOTAL CASES VS TOTAL DEATHS
   Shows death percentage for each country by date
   ========================================================= */

SELECT
    location,
    date,
    total_cases,
    total_deaths,
    (total_deaths * 100.0 / NULLIF(total_cases, 0)) AS DeathPercentage
FROM dbo.CovidDeaths
ORDER BY location, date;


/* =========================================================
   4. DEATH PERCENTAGE – UNITED STATES
   ========================================================= */

SELECT
    location,
    date,
    total_cases,
    total_deaths,
    (total_deaths * 100.0 / NULLIF(total_cases, 0)) AS DeathPercentage
FROM dbo.CovidDeaths
WHERE location LIKE '%states%'
ORDER BY date;


/* =========================================================
   5. TOTAL CASES VS POPULATION
   Shows percentage of population infected
   ========================================================= */

SELECT
    location,
    date,
    population,
    total_cases,
    (total_cases * 100.0 / population) AS PercentPopulationInfected
FROM dbo.CovidDeaths
ORDER BY location, date;


/* =========================================================
   6. COUNTRIES WITH HIGHEST INFECTION RATE
   ========================================================= */

SELECT
    location,
    population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(total_cases * 100.0 / population) AS PercentPopulationInfected
FROM dbo.CovidDeaths
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;


/* =========================================================
   7. COUNTRIES WITH HIGHEST DEATH COUNT
   ========================================================= */

SELECT
    location,
    MAX((cast(total_deaths as int))) AS TotalDeathCount
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;


/* =========================================================
   8. CONTINENT-WISE DEATH COUNT
   ========================================================= */

SELECT
    continent,
    MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;


/* =========================================================
   9. GLOBAL NUMBERS (CASES & DEATHS)
   ========================================================= */

SELECT
    SUM(new_cases) AS TotalCases,
    SUM(new_deaths) AS TotalDeaths,
    (SUM(new_deaths) * 100.0 / NULLIF(SUM(new_cases), 0)) AS GlobalDeathPercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL;


/* =========================================================
   10. JOIN: COVID DEATHS + VACCINATIONS
   ========================================================= */
SELECT
    d.continent,
    d.location,
    d.date,
    d.population
FROM dbo.CovidDeaths d
LEFT JOIN dbo.CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY d.location, d.date;





/* =========================================================
   11. VACCINATION PROGRESS (% POPULATION VACCINATED)
   ========================================================= */

SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    v.total_vaccinations,
    v.people_vaccinated
FROM dbo.CovidDeaths d
JOIN dbo.CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL
ORDER BY d.location, d.date;




/* =========================================================
   12. CREATE VIEW FOR EASY ANALYSIS 
   ========================================================= */

CREATE OR ALTER VIEW CovidAnalysis AS
SELECT
    d.continent,
    d.location,
    d.date,
    d.population,
    d.total_cases,
    d.total_deaths,
    v.total_vaccinations,
    v.people_vaccinated,
    (v.people_vaccinated * 100.0 / d.population) AS PercentVaccinated
FROM dbo.CovidDeaths d
LEFT JOIN dbo.CovidVaccinations v
    ON d.location = v.location
   AND d.date = v.date
WHERE d.continent IS NOT NULL;


/* =========================================================
   END OF PROJECT
   ========================================================= */
