use world;

-- ---------------------------------------------------------------------------------
-- Nested selects

-- Countries
SELECT * 
FROM   country;

-- Countries with GNP over 5000
SELECT * 
FROM   country
WHERE  gnp > 5000;

-- GNP of UK
SELECT GNP
FROM   country 
WHERE  name="United Kingdom";

-- How can I get countries with GNP greater than that of UK?

-- Template
SELECT * 
FROM   country
WHERE  gnp > ?;

-- GNP of UK
SELECT GNP
FROM   country 
WHERE  name="United Kingdom"

-- Solution: Countries with GNP greater than UK using nested select
SELECT * 
FROM   country
WHERE  gnp > (SELECT GNP
FROM   country 
WHERE  name="United Kingdom");


-- Countries with a population more than Switzerland but less than Sweden

-- Template
SELECT *
FROM   country
WHERE  population>?
AND    population<?;

-- Popuation of switzerland and sweden
SELECT population FROM country WHERE name="Switzerland";
SELECT population FROM country WHERE name="Sweden";

-- Solution: Countries with a population more than Switzerland but less than Sweden using 2 nested selects
SELECT *
FROM   country
WHERE  population>= (SELECT population FROM country WHERE name="Switzerland")
AND    population<= (SELECT population FROM country WHERE name="Sweden")
ORDER BY Population;


-- ---------------------------------------------------------------------------------
-- GROUP BY / HAVING

SELECT DISTINCT Region from country;

SELECT region, count(*)
FROM   country
GROUP BY region;

-- How can we get only regions that have > 10 countries?

SELECT region, count(*)
FROM   country
GROUP BY region
WHERE COUNT(*) > 10;

-- Solution : Use HAVING, can't use WHERE
SELECT region, count(*)
FROM   country
GROUP BY region
HAVING COUNT(*) > 10;


-- ---------------------------------------------------------------------------------
-- EXISTS

-- List all countries that have at least one city with a population greater than 5 million.
-- This is a classic case for EXISTS:
-- We don’t care how many such cities there are
-- We only care whether at least one exists

-- Cities with a population > 5m
SELECT ci.name, ci.countryCode
    FROM   City ci
    WHERE  ci.Population > 5000000;

-- Countries
SELECT c.name, c.code
FROM country c;

-- Combined
SELECT c.name, c.code
FROM   Country c
WHERE EXISTS (
    SELECT *
    FROM   City ci
    WHERE  ci.Population > 5000000
     AND   ci.CountryCode = c.Code
);

-- LEss efficient using IN
SELECT c.name, c.code
FROM   Country c
WHERE c.code IN (
    SELECT ci.CountryCode
    FROM   City ci
    WHERE  ci.Population > 5000000
);

-- ---------------------------------------------------------------------------------
-- RANK
-- Rank cities within each country by population

-- Get raw data needed
SELECT   c.Name AS country,
         ci.Name AS city,
         ci.Population
FROM     Country c
JOIN     City ci
  ON     ci.CountryCode = c.Code
ORDER BY c.Name;

-- Add ranking
SELECT   c.Name AS country,
		 ci.Name AS city,
		 ci.Population,
		 RANK() OVER (
		   PARTITION BY c.Name
		   ORDER BY ci.Population DESC
	     ) AS population_rank
FROM     Country c
JOIN     City ci
  ON     ci.CountryCode = c.Code
ORDER BY c.Name,
         population_rank;
    

-- ---------------------------------------------------------------------------------
-- Window functions vs aggregate
SELECT   c.Name AS country,
         ci.Name AS city,
         ci.Population as city_population,
         SUM(ci.Population) OVER (
            PARTITION BY c.Name
         ) AS country_population
FROM     Country c
JOIN     City ci
  ON     ci.CountryCode = c.Code
ORDER BY c.Name,
         country_population;
         
         
SELECT   c.Name AS country,
         SUM(ci.Population)
FROM     Country c
JOIN     City ci
  ON     ci.CountryCode = c.Code
GROUP BY country
ORDER BY c.Name



-- ---------------------------------------------------------------------------------
-- CTEs
 
 WITH country_city_averages AS (
    SELECT
        c.Code,
        c.Name AS country,
        AVG(ci.Population) AS avg_city_population
    FROM Country c
    JOIN City ci
      ON ci.CountryCode = c.Code
    GROUP BY c.Code, c.Name
),
global_average AS (
    SELECT
        AVG(Population) AS global_avg_population
    FROM City
)
SELECT
    cca.country,
    cca.avg_city_population
FROM country_city_averages cca
JOIN global_average ga
  ON cca.avg_city_population > ga.global_avg_population
ORDER BY cca.avg_city_population DESC;



-- ---------------------------------------------------------------------------------
-- Self-join

SELECT   c1.Name AS smaller_city,    
         c2.Name AS larger_city
FROM     City c1
JOIN     City c2  
  ON     c1.CountryCode = c2.CountryCode 
 AND     c1.Population < c2.Population 
WHERE    c1.CountryCode = 'GBR'
ORDER BY smaller_city;



-- ---------------------------------------------------------------------------------
-- Challenging problem solution 1 using correlated subquery
SELECT 
    c1.Name AS city,
    c1.Population,
    c2.Name AS next_larger_city,
    c2.Population AS next_larger_population
FROM City c1
LEFT JOIN City c2
  ON c1.CountryCode = c2.CountryCode
 AND c2.Population = (
        SELECT MIN(c3.Population)
        FROM City c3
        WHERE c3.CountryCode = c1.CountryCode
          AND c3.Population > c1.Population
     )
 WHERE c1.CountryCode = 'GBR'
ORDER BY c1.Population;

-- ---------------------------------------------------------------------------------
-- Challenging problem solution 2 using window function
SELECT 
    Name AS city,
    CountryCode,
    Population,
    LEAD(Name) OVER (
        PARTITION BY CountryCode
        ORDER BY Population
    ) AS next_larger_city,
    LEAD(Population) OVER (
        PARTITION BY CountryCode
        ORDER BY Population
    ) AS next_larger_population  
FROM City
 WHERE CountryCode = 'GBR'
ORDER BY Population;
