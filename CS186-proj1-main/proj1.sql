-- Before running drop any existing views
DROP VIEW IF EXISTS q0;
DROP VIEW IF EXISTS q1i;
DROP VIEW IF EXISTS q1ii;
DROP VIEW IF EXISTS q1iii;
DROP VIEW IF EXISTS q1iv;
DROP VIEW IF EXISTS q2i;
DROP VIEW IF EXISTS q2ii;
DROP VIEW IF EXISTS q2iii;
DROP VIEW IF EXISTS q3i;
DROP VIEW IF EXISTS q3ii;
DROP VIEW IF EXISTS q3iii;
DROP VIEW IF EXISTS q4i;
DROP VIEW IF EXISTS q4ii;
DROP VIEW IF EXISTS q4iii;
DROP VIEW IF EXISTS q4iv;
DROP VIEW IF EXISTS q4v;

-- Question 0
CREATE VIEW q0(era)
AS
  SELECT MAX(era)
  FROM pitching
;

-- Question 1i
CREATE VIEW q1i(namefirst, namelast, birthyear)
AS
  SELECT nameFirst, nameLast, birthYear
  FROM people
  WHERE weight > 300
;

-- Question 1ii
CREATE VIEW q1ii(namefirst, namelast, birthyear)
AS
  SELECT nameFirst, nameLast, birthYear
  FROM people
  WHERE nameFirst LIKE '% %'
  ORDER BY nameFirst, nameLast
;

-- Question 1iii
CREATE VIEW q1iii(birthyear, avgheight, count)
AS
  SELECT birthYear, AVG(height), COUNT(*)
  FROM people
  GROUP BY birthYear
  ORDER BY birthYear
;

-- Question 1iv
CREATE VIEW q1iv(birthyear, avgheight, count)
AS
    SELECT birthYear, AVG(height) , COUNT(*)
    FROM people
    GROUP BY birthYear
    HAVING AVG(height) > 70
    ORDER BY birthYear
;

-- Question 2i
CREATE VIEW q2i(namefirst, namelast, playerid, yearid)
AS
  SELECT p.nameFirst, p.nameLast, h.playerID, h.yearid
  FROM people p INNER JOIN halloffame h on p.playerID = h.playerID
  WHERE h.inducted = 'Y'
  ORDER BY h.yearid DESC, h.playerID ASC
;

-- Question 2ii
CREATE VIEW q2ii(namefirst, namelast, playerid, schoolid, yearid)
AS
  SELECT p.nameFirst, p.nameLast, p.playerID, cp.schoolID, h.yearid
  FROM people p
        INNER JOIN halloffame h on p.playerID = h.playerID
        INNER JOIN collegeplaying cp on p.playerID = cp.playerid
        INNER JOIN schools s on cp.schoolID = s.schoolID
  WHERE h.inducted = 'Y'
  AND s.schoolState = 'CA'
  ORDER BY h.yearid DESC, cp.schoolID ASC, p.playerID ASC
;

-- Question 2iii
CREATE VIEW q2iii(playerid, namefirst, namelast, schoolid)
AS
  SELECT p.playerID, p.nameFirst, p.nameLast, cp.schoolID
  FROM people p
        INNER JOIN halloffame h on p.playerID = h.playerID
        LEFT OUTER JOIN collegeplaying cp on p.playerID = cp.playerid
        -- whether or not they played in college
  WHERE h.inducted = 'Y'
  ORDER BY p.playerID DESC, cp.schoolID ASC
;

-- Question 3i
CREATE VIEW q3i(playerid, namefirst, namelast, yearid, slg)
AS
  SELECT p.playerID, p.nameFirst,p.nameLast, b.yearID, (b.H + b.H2B + 2*b.H3B + 3*b.HR) * 1.0 / b.AB AS slg
  FROM people p
        INNER JOIN batting b ON p.playerID = b.playerID
  WHERE b.AB > 50
  ORDER BY slg DESC, b.yearID ASC, b.playerID ASC
  LIMIT 10
;

-- Question 3ii
CREATE VIEW q3ii(playerid, namefirst, namelast, lslg)
AS
  SELECT p.playerID, p.nameFirst, p.nameLast, (SUM(b.H) + SUM(b.H2B) + 2*SUM(b.H3B) + 3*SUM(b.HR)) * 1.0 / SUM(b.AB) AS lslg
  FROM people p
        INNER JOIN batting b ON p.playerID = b.playerID
  GROUP BY p.playerID, p.nameFirst, p.nameLast
  HAVING SUM(b.AB) > 50
  ORDER BY lslg DESC, p.playerID ASC
  LIMIT 10
;

-- Question 3iii
CREATE VIEW q3iii(namefirst, namelast, lslg)
AS
  SELECT p.nameFirst, p.nameLast, (SUM(b.H) + SUM(b.H2B) + 2*SUM(b.H3B) + 3*SUM(b.HR)) * 1.0 / SUM(b.AB) AS lslg
  FROM people p
        INNER JOIN batting b ON p.playerID = b.playerID
  GROUP BY p.playerID, p.nameFirst, p.nameLast
  HAVING SUM(b.AB) > 50
  AND lslg > (
      SELECT (SUM(b2.H) + SUM(b2.H2B) + 2*SUM(b2.H3B) + 3*SUM(b2.HR)) * 1.0 / SUM(b2.AB)
      FROM batting b2
      WHERE b2.playerID = 'mayswi01'
      )
;

-- Question 4i
CREATE VIEW q4i(yearid, min, max, avg)
AS
  SELECT yearID, MIN(salary), MAX(salary), AVG(salary)
  FROM salaries
  GROUP BY yearID
  ORDER BY yearID ASC
;

-- Question 4ii
CREATE VIEW q4ii(binid, low, high, count)
AS
WITH
  stats AS (
      SELECT min(salary) AS minsal, max(salary) AS maxsal, (max(salary) - min(salary)) * 1.0 / 10 AS binwidth
      FROM salaries
      WHERE yearID = 2016
  ),

  binned AS (
      SELECT min(CAST((salary - minsal) / binwidth AS INT), 9) AS binid
      FROM salaries,stats
      WHERE yearID = 2016
  )
SELECT b.binid,
       stats.minsal + b.binid * stats.binwidth AS low,
       stats.minsal + (b.binid + 1) * stats.binwidth AS high,
       COUNT(bn.binid) AS count
FROM binids b
        LEFT OUTER JOIN binned bn ON b.binid = bn.binid
        CROSS JOIN stats
GROUP BY b.binid
ORDER BY b.binid
;

-- Question 4iii
CREATE VIEW q4iii(yearid, mindiff, maxdiff, avgdiff)
AS
  SELECT curr.yearID,
         min(curr.salary) - min(prev.salary) AS mindiff,
         max(curr.salary) - max(prev.salary) AS maxdiff,
         avg(curr.salary) - avg(prev.salary) AS avgdiff
  FROM salaries curr, salaries prev
  WHERE curr.yearID = prev.yearID + 1
  GROUP BY curr.yearID
  ORDER BY curr.yearID
;

-- Question 4iv
CREATE VIEW q4iv(playerid, namefirst, namelast, salary, yearid)
AS
  SELECT p.playerID, p.nameFirst, p.nameLast, s.salary, s.yearID
  FROM people p
        INNER JOIN salaries s ON p.playerID = s.playerID
  WHERE s.yearID IN (2000, 2001)
  AND s.salary = (
      SELECT max(s2.salary)
      FROM salaries s2
      WHERE s2.yearID = s.yearID
      )
  ORDER BY s.yearID
;
-- Question 4v
CREATE VIEW q4v(team, diffAvg) AS
  SELECT a.teamID,
         max(s.salary) - min(s.salary) AS diffAvg
  FROM allstarfull a
        INNER JOIN salaries s ON a.playerID = s.playerID
        AND a.yearID = s.yearID
  WHERE a.yearID = 2016
  GROUP BY a.teamID
;

