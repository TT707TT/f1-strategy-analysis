-- RESULTS
CREATE TABLE results_clean AS
SELECT
    CAST(resultId AS INTEGER) AS resultId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(constructorId AS INTEGER) AS constructorId,
    number,
    CAST(grid AS INTEGER) AS grid,
    NULLIF(position, '\N') AS position,
    positionText,
    CAST(positionOrder AS INTEGER) AS positionOrder,
    CAST(points AS REAL) AS points,
    CAST(laps AS INTEGER) AS laps,
    time,
    CAST(NULLIF(milliseconds, '\N') AS INTEGER) AS milliseconds,
    CAST(NULLIF(fastestLap, '\N') AS INTEGER) AS fastestLap,
    CAST(NULLIF(rank, '\N') AS INTEGER) AS rank,
    fastestLapTime,
    CAST(NULLIF(fastestLapSpeed, '\N') AS REAL) AS fastestLapSpeed,
    CAST(statusId AS INTEGER) AS statusId
FROM results;

DROP TABLE results;
ALTER TABLE results_clean RENAME TO results;


-- PIT_STOPS
CREATE TABLE pit_stops_clean AS 
SELECT
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(stop AS INTEGER) AS stop,
    lap,
    time,
    CAST(milliseconds AS INTEGER) AS milliseconds
FROM pit_stops;

DROP TABLE pit_stops;
ALTER TABLE pit_stops_clean RENAME TO pit_stops;


-- QUALIFYING
CREATE TABLE qualifying_clean AS
SELECT
    CAST(qualifyId AS INTEGER) AS qualifyId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(constructorId AS INTEGER) AS constructorId,
    number,
    CAST(NULLIF(position, '\N') AS INTEGER) AS position,
    q1, q2, q3
FROM qualifying;
DROP TABLE qualifying;
ALTER TABLE qualifying_clean RENAME TO qualifying;


-- LAP_TIMES
CREATE TABLE lap_times_clean AS
SELECT
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(lap AS INTEGER) AS lap,
    CAST(position AS INTEGER) AS position,
    time,
    CAST(milliseconds AS INTEGER) AS milliseconds
FROM lap_times;
DROP TABLE lap_times;
ALTER TABLE lap_times_clean RENAME TO lap_times;


-- DRIVER_STANDINGS
CREATE TABLE driver_standings_clean AS
SELECT
    CAST(driverStandingsId AS INTEGER) AS driverStandingsId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(points AS REAL) AS points,
    CAST(position AS INTEGER) AS position,
    positionText,
    CAST(wins AS INTEGER) AS wins
FROM driver_standings;
DROP TABLE driver_standings;
ALTER TABLE driver_standings_clean RENAME TO driver_standings;


-- CONSTRUCTOR_STANDINGS
CREATE TABLE constructor_standings_clean AS
SELECT
    CAST(constructorStandingsId AS INTEGER) AS constructorStandingsId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(constructorId AS INTEGER) AS constructorId,
    CAST(points AS REAL) AS points,
    CAST(position AS INTEGER) AS position,
    positionText,
    CAST(wins AS INTEGER) AS wins
FROM constructor_standings;
DROP TABLE constructor_standings;
ALTER TABLE constructor_standings_clean RENAME TO constructor_standings;


-- CONSTRUCTOR_RESULTS
CREATE TABLE constructor_results_clean AS
SELECT
    CAST(constructorResultsId AS INTEGER) AS constructorResultsId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(constructorId AS INTEGER) AS constructorId,
    CAST(points AS REAL) AS points,
    status
FROM constructor_results;
DROP TABLE constructor_results;
ALTER TABLE constructor_results_clean RENAME TO constructor_results;


-- CIRCUITS
CREATE TABLE circuits_clean AS
SELECT
    CAST(circuitId AS INTEGER) AS circuitId,
    circuitRef, name, location, country,
    CAST(lat AS REAL) AS lat,
    CAST(lng AS REAL) AS lng,
    CAST(alt AS INTEGER) AS alt,
    url
FROM circuits;
DROP TABLE circuits;
ALTER TABLE circuits_clean RENAME TO circuits;



-- DRIVERS
CREATE TABLE drivers_clean AS
SELECT
    CAST(driverId AS INTEGER) AS driverId,
    driverRef,
    CAST(NULLIF(number, '\N') AS INTEGER) AS number,
    code, forename, surname, dob, nationality, url
FROM drivers;
DROP TABLE drivers;
ALTER TABLE drivers_clean RENAME TO drivers;


-- CONSTRUCTORS
CREATE TABLE constructors_clean AS
SELECT
    CAST(constructorId AS INTEGER) AS constructorId,
    constructorRef, name, nationality, url
FROM constructors;
DROP TABLE constructors;
ALTER TABLE constructors_clean RENAME TO constructors;


-- RACES
CREATE TABLE races_clean AS
SELECT
    CAST(raceId AS INTEGER) AS raceId,
    CAST(year AS INTEGER) AS year,
    CAST(round AS INTEGER) AS round,
    CAST(circuitId AS INTEGER) AS circuitId,
    name, date, time, url,
    fp1_date, fp1_time, fp2_date, fp2_time, fp3_date, fp3_time,
    quali_date, quali_time, sprint_date, sprint_time
FROM races;
DROP TABLE races;
ALTER TABLE races_clean RENAME TO races;


-- SPRINT_RESULTS
CREATE TABLE sprint_results_clean AS
SELECT
    CAST(resultId AS INTEGER) AS resultId,
    CAST(raceId AS INTEGER) AS raceId,
    CAST(driverId AS INTEGER) AS driverId,
    CAST(constructorId AS INTEGER) AS constructorId,
    number,
    CAST(grid AS INTEGER) AS grid,
    NULLIF(position, '\N') AS position,
    positionText,
    CAST(positionOrder AS INTEGER) AS positionOrder,
    CAST(points AS REAL) AS points,
    CAST(laps AS INTEGER) AS laps,
    time,
    CAST(NULLIF(milliseconds, '\N') AS INTEGER) AS milliseconds,
    CAST(NULLIF(fastestLap, '\N') AS INTEGER) AS fastestLap,
    fastestLapTime,
    CAST(statusId AS INTEGER) AS statusId
FROM sprint_results;
DROP TABLE sprint_results;
ALTER TABLE sprint_results_clean RENAME TO sprint_results;