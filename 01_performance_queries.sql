-- 1. On-track performance and strategy

-- Q1: Top 10 drivers by total career wins
-- Sub-questions: Is our data trustworthy, and who are the highest performing drivers historically?
-- (Foundation check before building complex queries.)


SELECT
    d.forename || ' ' || d.surname AS driver_name,
    COUNT(*) AS total_wins
FROM results r 
JOIN drivers d ON r.driverId = d.driverId
WHERE r.positionOrder = 1
GROUP BY r.driverId
ORDER BY total_wins DESC
LIMIT 10;


-- Insight: Hamilton (105 wins) and Schumacher (91 wins) lead by a large margin, consistent with known F1 history.


--======================================================================================================================================================
-- Q2: DNF rate by constructor (>= year 2010)
-- Sub-question: Which constructors have the highest rate of drivers not finishing races?
-- (A proxy for mechanical/reliability risk relevant to resource allocation decisions)


SELECT
    c.name AS constructor_name,
    COUNT(*) AS total_races,
    SUM(CASE WHEN r.position IS NULL THEN 1 ELSE 0 END) AS dnf_count,
    ROUND(AVG(CASE WHEN r.position IS NULL THEN 1.0 ELSE 0 END) * 100, 1) AS dnf_rate_pct
FROM results r 
JOIN constructors c ON r.constructorId = c.constructorId
JOIN races ra ON r.raceId = ra.raceId
WHERE ra.year >= 2010
GROUP BY c.constructorId
HAVING total_races >= 50
ORDER BY dnf_rate_pct DESC
LIMIT 10;


-- Insight: Even restricted to 2010+, DNF rate still tracks resourcing-new entrants (Virgin, HRT, Caterham) and 
--          budget-constrained teams (Toro Rosso, Haas) show meaningfully higher DNF rates than top-tier teams


--======================================================================================================================================================
-- Q3: DNF/incident rate by circuit
-- Sub-quetions: Which circuits have the highest retirement rate? 
--              A proxy for track difficulty/danger relevant to a strategy team's risk tolerance, car setup conservatism, 
--              and spare parts logistics for that race.


SELECT
    ci.name AS circuit_name,
    ci.country,
    COUNT(*) AS total_entries,
    SUM(CASE WHEN r.position IS NULL THEN 1 ELSE 0 END) AS dnf_count,
    ROUND(AVG(CASE WHEN r.position IS NULL THEN 1.0 ELSE 0 END) * 100, 1) AS dnf_rate_pct
FROM results r 
JOIN races ra ON r.raceId = ra.raceId
JOIN circuits ci ON ra.circuitId = ci.circuitId 
WHERE ra.year >= 2010
GROUP BY ci.circuitId
HAVING total_entries >= 100 
ORDER BY dnf_rate_pct DESC
LIMIT 10;


-- Insight: Street circuits dominate the highest DNF-rate list (Albert Park, Monaco, Baku, Marina Bay, Villeneuve),
--          consistent with their tighter margins and higher wall-contact risk. 
--          This supports using circuit-level DNF history as an input to a team's risk tolerance and setup conservatism planning for specific races.


--======================================================================================================================================================
-- Q4: Average pit stop duration by constructor, by season
-- Sub-question: Which teams execute pit stops most efficiently, and how has that changed over time? 
--               A controllable, coachable lever for race outcomes.


SELECT
    ra.year AS season,
    c.name AS constructor_name,
    COUNT(*) AS total_stops,
    ROUND(AVG(p.milliseconds) / 1000.0, 2) AS avg_pit_stop_seconds -- round to seconds
FROM pit_stops p 
JOIN results r ON p.raceId = r.raceId AND p.driverId = r.driverId -- links each pit stop to the constructor that driver raced for, in that specific race
JOIN constructors c ON r.constructorId = c.constructorId 
JOIN races ra ON p.raceId = ra.raceId 
WHERE ra.year >= 2011 -- pit_stops data only starts being reliably recorded from 2011
    AND p.milliseconds <= 60000
GROUP BY ra.year, c.constructorId -- one row per constructor per season
HAVING total_stops >= 10
ORDER BY ra.year DESC, avg_pit_stop_seconds ASC 
LIMIT 20;


-- Insight: After excluding repair-length outliers, pit stop times cluster tightly across all teams in both seasons. (< 2s)
--          Pit crew execution has become commoditised at the top level; it is no longer a major differentiator between teams.


--======================================================================================================================================================
-- Q5: Teammate head-to-head (season-long win counts)
-- Sub-question: Within the identical machinery, which driver actually performs better than their teammate?
--               Isolates driver skill from car/team performance.


WITH teammate_ranks AS (
    SELECT
        ra.year,
        r.raceId,
        r.constructorId,
        r.driverId,
        RANK() OVER (
            PARTITION BY r.raceId, r.constructorId
            ORDER BY r.positionOrder
        ) AS teammate_rank
    FROM results r
    JOIN races ra ON r.raceId = ra.raceId
    WHERE ra.year >= 2010
)
SELECT
    tr.year,
    c.name AS constructor_name,
    d.forename || ' ' || d.surname AS driver_name,
    COUNT(*) AS races_as_teammate,
    SUM(CASE WHEN tr.teammate_rank = 1 THEN 1 ELSE 0 END) AS beat_teammate_count,
    ROUND(AVG(CASE WHEN tr.teammate_rank = 1 THEN 1.0 ELSE 0 END) * 100, 1) AS beat_teammate_pct
FROM teammate_ranks tr
JOIN constructors c ON tr.constructorId = c.constructorId
JOIN drivers d ON tr.driverId = d.driverId
GROUP BY tr.year, tr.constructorId, tr.driverId
HAVING races_as_teammate >= 15
ORDER BY beat_teammate_pct DESC, tr.year DESC
LIMIT 20;


-- Insight: Verstappen's 2024 season (95.8%) and 2013 Vettel (94.7%) stand out as the most dominant teammate head-to-head records.
--          Restricting to 2010+ (reliability era) and >=15 shared races (full-season pairings) was necessary. 
--          Without these filters, results were dominated by small-sample and DNF-driven distortions from earlier eras, not genuine driver dominance.


--======================================================================================================================================================
-- Q6: Year-over-year points improvement by constructor
-- Sub-question: Which constructors are improving fastest year-over-year?
--               A signal of upward trajectory relevant to forward-looking investment, separate from who's currently strongest.


WITH constructor_season_points AS(
    SELECT
        ra.year,
        c.constructorId,
        c.name AS constructor_name,
        SUM(r.points) AS total_points
    FROM results r 
    JOIN races ra ON r.raceId = ra.raceId
    JOIN constructors c ON r.constructorId = c.constructorId
    GROUP BY ra.year, c.constructorId
 )

 SELECT 
    year,
    constructor_name,
    total_points,
    LAG(total_points) OVER (
        PARTITION BY constructorId
        ORDER BY year 
    ) AS previous_year_points, 
    total_points - LAG(total_points) OVER (
        PARTITION BY constructorId
        ORDER BY year 
    ) AS points_change
FROM constructor_season_points
WHERE year != 2010  -- excludes the scoring-system-change year from comparison
ORDER BY points_change DESC 
LIMIT 20;


-- Insight: With the 2010 scoring-system transition excluded, Red Bull's 2011 season (+496.5) and McLaren's 2011 (+426) lead both reflect
--          genuine competitive shifts. Mercedes' 2014 turnaround (+341, new hybrid engine era) and Williams' 2014 recovery (+315, from 5 points the year before) 
--          remain standout, verified improvements.


--======================================================================================================================================================
-- Q7: Biggest comeback drives
-- Sub-question: Which drivers gain the most positions between start and finish?
--               A race-craft/overtaking signal independent of car pace, to evaluate driver skill beyond raw results.


SELECT
    d.forename || ' ' || d.surname AS driver_name,
    COUNT(*) AS comeback_count
FROM results r
JOIN races ra ON r.raceId = ra.raceId
JOIN drivers d ON r.driverId = d.driverId
JOIN qualifying q ON r.raceId = q.raceId AND r.driverId = q.driverId  -- links each result to that same driver's qualifying result for the same race
WHERE r.grid > 0
  AND r.position IS NOT NULL
  AND ra.year >= 2010
  AND ABS(r.grid - q.position) <=2 -- excludes grid-penalty cases (starting position roughly match qualifying)
  AND (r.grid - r.positionOrder) >= 10 -- only count substantial comebacks
GROUP BY r.driverId
ORDER BY comeback_count DESC
LIMIT 10;


-- Insight: Hamilton leads with 7 genuine comeback drives (10+ positions gained from a qualifying-consistent start), ahead of Pérez and Vettel.
--          Isolating penalty-driven starts from true qualifying-pace recoveries shows clean, actionable race-craft ranking


--======================================================================================================================================================
-- Q8: Points momentum (running total of points across a season)
-- Sub-question: How does a driver's championship position build over a season (steady / front-loaded / late-surge)?


WITH season_standings AS (
    SELECT 
        ra.year,
        r.driverId,
        SUM(r.points) AS season_total,
        RANK() OVER(
            PARTITION BY ra.year
            ORDER BY SUM(r.points) DESC
        ) AS season_rank 
    FROM results r 
    JOIN races ra ON r.raceId = ra.raceId
    WHERE ra.year >= 2010        
    GROUP BY ra.year, r.driverId 
), 
top_two AS(
    SELECT year, driverId
    FROM season_standings
    WHERE season_rank <= 2
)
SELECT
    ra.year,
    ra.round,
    d.forename ||' '|| d.surname AS driver_name,
    r.points AS race_points,
    SUM(r.points) OVER(
        PARTITION BY ra.year, r.driverId
        ORDER BY ra.round
    ) AS running_season_points
FROM results r 
JOIN races ra ON r.raceId = ra.raceId 
JOIN drivers d ON r.driverId = d.driverId
JOIN top_two tt ON ra.year = tt.year AND r.driverId = tt.driverId -- keeps only rows belonging to that season's top-2 finishers
ORDER BY ra.year, ra.round, driver_name;


-- Insight: Running totals reveal in-season momentum shifts a final points table hides.
--          Such trajectory data is a better predictor of a driver's in-season resilience than a static end-of-year points total.


--======================================================================================================================================================