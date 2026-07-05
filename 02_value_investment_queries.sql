-- 2. Value and investment lens

-- Q9: Drivers with the most podiums but zero championships
-- Sub-question: Which drivers delivered consistently strong results but never won a title?
--               likely talent underserved by their car/team


WITH podium_counts AS (
    SELECT
        r.driverId,
        COUNT(*) AS podium_count
    FROM results r 
    WHERE r.positionOrder <= 3
    GROUP BY r.driverId
),
champions AS (
    SELECT DISTINCT ds.driverId
    FROM driver_standings AS ds 
    JOIN races ra ON ds.raceId = ra.raceId
    WHERE ds.position = 1
        AND ra.round = (
            SELECT MAX(round) FROM races ra2 WHERE ra2.year = ra.year
        )
)
SELECT 
    d.forename ||' '|| d.surname AS driver_name,
    pc.podium_count
FROM podium_counts pc 
JOIN drivers d ON pc.driverId = d.driverId
WHERE pc.driverId NOT IN (SELECT driverId FROM champions) 
ORDER BY pc.podium_count DESC 
LIMIT 15;


-- Insight: Barrichello (68) and Coulthard (62) top the list, both spent prime career years as a "number two" driver alongside a
--          dominant teammate (Schumacher, Häkkinen), capping title chances despite consistently strong results. 
--          Reutemann and Webber represent drivers who were genuine title contenders in competitive cars but narrowly missed.
--          Leclerc, Pérez, and Ricciardo are current/recent-era "undervalued talent" in a present-day investment conversation, 
--          since their podium output suggests capability beyond what their championship record alone reflects.


--======================================================================================================================================================
-- Q10: Consistency vs Volatility (stddev of points-per-race)
-- Sub-question: Which drivers deliver steady, predictable performance vs high-variance, boom-bust results?
--               Direct input for sponsorship / investment decisions, where predictability has value independent of average output. 


WITH driver_race_points AS (
    SELECT
        r.driverId,
        ra.year,
        r.points 
    FROM results r 
    JOIN races ra ON r.raceId = ra.raceId 
    WHERE ra.year >= 2010
),
driver_stats AS(
    SELECT
        driverId,
        COUNT(*) AS races, 
        AVG(points) AS avg_points,
        AVG(points * points) - AVG(points) * AVG(points) AS variance 
    FROM driver_race_points
    GROUP BY driverId 
)
SELECT
    d.forename ||' '|| d.surname AS driver_name,
    ds.races,
    ROUND(ds.avg_points, 2) AS avg_points_per_race,
    ROUND(SQRT(ds.variance), 2) AS points_stddev
FROM driver_stats ds 
JOIN drivers d ON ds.driverId = d.driverId 
WHERE ds.races >= 40 -- meaningful sample size, avoids short-career noise
ORDER BY ds.avg_points DESC 
LIMIT 15;


-- Insight: Hamilton and Verstappen post similar average points-per-race, but Verstappen shows higher volatility, 
--          consistent with his more aggressive driving reputation.
--          Webber stands out as the most "reliable" high performer (11.4 avg, lowest stddev at 7.34 among the top tier). 
--          Bottas is a clear boom-bust case. Moderate average (7.24) paired with high volatility (7.85) relative to similarly-scoring peers. 
--          For a sponsorship decision, this two-axis view (performance level vs. predictability) is more useful than average points alone.


--======================================================================================================================================================
-- Q11: Career longevity (rate of decline in final seasons before retirement)
-- Sub-question: Do drivers typically decline gradually or fall off sharply late in their careers?
--               Relevant to assessing multi-year contract risk for veteran drivers.


WITH driver_season_avg AS(
    SELECT
        r.driverId,
        ra.year,
        AVG(r.points) AS avg_points
    FROM results r 
    JOIN races ra ON r.raceId = ra.raceId 
    GROUP BY r.driverId, ra.year 
),
driver_season_marked AS(
    SELECT 
        driverId,
        year,
        avg_points,
        MAX(avg_points) OVER (PARTITION BY driverId) AS peak_avg_points, -- best season
        MAX(year) OVER (PARTITION BY driverId) AS last_season,
        MIN(year) OVER (PARTITION BY driverId) AS first_season,
        COUNT(*) OVER (PARTITION BY driverId) AS seasons_active,
        LAG(avg_points, 1) OVER (PARTITION BY driverId ORDER BY year) AS prev_season_points,
        LAG(avg_points, 2) OVER (PARTITION BY driverId ORDER BY year) AS two_seasons_ago_points

    FROM driver_season_avg
)
SELECT
    d.forename ||' '|| d.surname AS driver_name,
    dsm.first_season,
    dsm.last_season, 
    dsm.seasons_active,
    prev_season_points,
    two_seasons_ago_points,
    ROUND(dsm.peak_avg_points, 2) AS peak_season_avg_points,
    ROUND(dsm.avg_points, 2) AS final_season_avg_points,
    ROUND(dsm.peak_avg_points - dsm.avg_points, 2) AS decline_from_peak
FROM driver_season_marked dsm  
JOIN drivers d ON dsm.driverId = d.driverId 
WHERE dsm.year = dsm.last_season -- keep only each driver's final-season row
    AND dsm.seasons_active >= 8 
    AND dsm.first_season >= 1970 -- excludes the early Indy-500-inclusive era
    AND dsm.last_season <= 2022
    AND (dsm.last_season - dsm.first_season + 1) = dsm.seasons_active -- ensures no career gaps
ORDER BY decline_from_peak DESC
LIMIT 15;


 -- Insight: Some veterans settle into a lower but stable output level for years (predictable, lower-risk to extend), 
 --          while others stay strong until a sudden final-year drop (harder to predict, higher risk on a multi-year renewal)


--======================================================================================================================================================
-- Q12: Rookie performance vs subsequent career output
-- Sub-question: Does a strong rookie season predict long-term success
--               A direct test of whether early performance is a reliable signal for investing in a young driver's long-term contract.


WITH driver_season_avg AS (
    SELECT
        r.driverId,
        ra.year,
        AVG(r.points) AS avg_points
    FROM results r 
    JOIN races ra ON r.raceId = ra.raceId 
    GROUP BY r.driverId, ra.year 
),
driver_marked AS (
    SELECT
        driverId,
        year, 
        avg_points,
        MIN(year) OVER (PARTITION BY driverId) AS rookie_year, -- first season
        COUNT(*) OVER (PARTITION BY driverId) AS seasons_active
    FROM driver_season_avg
)
SELECT
    d.forename ||' '|| d.surname AS driver_name,
    rookie.avg_points AS rookie_season_points,
    ROUND(AVG(later.avg_points), 2) AS career_avg_after_rookie,
    rookie.seasons_active - 1 AS seasons_after_rookie
FROM driver_marked rookie 
JOIN drivers d ON rookie.driverId = d.driverId 
JOIN driver_marked later 
    ON rookie.driverId = later.driverId 
    AND later.year > rookie.rookie_year
WHERE rookie.year = rookie.rookie_year
    AND rookie.seasons_active >= 5
    AND rookie.rookie_year >= 1970   -- excludes early Indy-500-inclusive era
GROUP BY rookie.driverId 
ORDER BY rookie.avg_points DESC 
LIMIT 20;


-- -- Insight: Rookie-season output is a weak, often inverted predictor of career performance. 
--             Hamilton and Verstappen both had modest rookie seasons but went on to career averages 2-6x higher. 
--             Conversely, several of the strongest rookie seasons (Villeneuve, Albon, Regazzoni) were followed by sharp declines. 


--======================================================================================================================================================