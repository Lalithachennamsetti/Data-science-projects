create table Goals (
GOAL_ID varchar(10),
MATCH_ID varchar(10),
PID varchar(10),
DURATION int,
ASSIST varchar(10),
GOAL_DESC varchar
);
copy Goals from 'D:\SQL_csv\goals.csv' csv header;
Select * from Goals;


create table Matches(
MATCH_ID varchar(20),
SEASON varchar(20),
DATE date,
HOME_TEAM varchar(80),
AWAY_TEAM varchar(80),
STADIUM varchar(80),
HOME_TEAM_SCORE int,
AWAY_TEAM_SCORE int,
PENALTY_SHOOT_OUT int,
ATTENDANCE int
);
copy Matches from 'D:\SQL_csv\Matches.csv' csv header;
select * from Matches;


create table Players(
PLAYER_ID varchar(10),
FIRST_NAME varchar(50),
LAST_NAME varchar(50),
NATIONALITY varchar(50),
DOB date,
TEAM varchar(50),
JERSEY_NUMBER int,
POSITION varchar,
HEIGHT int,
WEIGHT int,
FOOT varchar
);
copy Players from 'D:\SQL_csv\Players.csv' csv header;
select * from Players;


create table teams(
TEAM_NAME varchar(50),
COUNTRY varchar(50),
HOME_STADIUM varchar(50)
);
copy teams from 'D:\SQL_csv\teams.csv' csv header;
select * from teams;

create table stadiums (
NAME varchar(50),
City varchar(50),
country varchar(50),
capacity int
);
copy stadiums from 'D:\SQL_csv\stadiums.csv' csv header;
select * from stadiums;


--1--  1.Which player scored the most goals in a each season?
SELECT season, pid, total_goals
FROM (
SELECT 
m.season,
g.pid,
COUNT(*) AS total_goals,
RANK() OVER (PARTITION BY m.season ORDER BY COUNT(*) DESC) AS rnk
FROM goals g
JOIN matches m ON g.match_id = m.match_id
GROUP BY m.season, g.pid
) t
WHERE rnk = 1
ORDER BY season;


--2-- How many goals did each player score in a given season?
SELECT M.SEASON, G.PID, COUNT(*) AS TOTAL_GOALS
FROM GOALS G
FULL JOIN MATCHES M ON G.MATCH_ID = M.MATCH_ID
GROUP BY M.SEASON, G.PID
ORDER BY M.SEASON, TOTAL_GOALS DESC;


--3--  3.What is the total number of goals scored in ‘mt403’ match?
SELECT MATCH_ID, COUNT(*) AS TOTAL_GOALS
FROM GOALS 
WHERE MATCH_ID = 'mt403'
GROUP BY MATCH_ID;


--4--  4.Which player assisted the most goals in a each season?
SELECT m.season, g.assist, COUNT(*) AS total_assists
FROM goals g
JOIN matches m ON g.match_id = m.match_id
WHERE g.assist IS NOT NULL
GROUP BY m.season, g.assist
ORDER BY m.season, total_assists DESC;


--5--  5.Which players have scored goals in more than 10 matches?
SELECT PID, COUNT(DISTINCT G.MATCH_ID) AS MATCHES_SCORED
FROM GOALS AS G

GROUP BY PID 
HAVING COUNT(DISTINCT G.MATCH_ID) > 10
ORDER BY MATCHES_SCORED DESC;


--6--  6.What is the average number of goals scored per match in a given season?
SELECT 
SEASON,
CAST(SUM(HOME_TEAM_SCORE + AWAY_TEAM_SCORE ) AS FLOAT) / COUNT(DISTINCT MATCH_ID) AS AVG_GOALS_PER_MATCH
FROM MATCHES
GROUP BY SEASON;


--7--  7.Which player has the most goals in a single match?
SELECT PID, MATCH_ID,COUNT(*) AS TOTAL_GOALS
FROM GOALS
GROUP BY PID,MATCH_ID
ORDER BY TOTAL_GOALS DESC
LIMIT 1;


--8--  8.Which team scored the most goals in the all seasons?
SELECT 
T.TEAM_NAME,
COUNT(G.GOAL_ID) AS TOTAL_GOALS
FROM GOALS G
JOIN MATCHES M ON G.MATCH_ID = M.MATCH_ID
JOIN TEAMS T 
ON (M.HOME_TEAM = T.TEAM_NAME OR M.AWAY_TEAM = T.TEAM_NAME)
GROUP BY T.TEAM_NAME
ORDER BY TOTAL_GOALS DESC
LIMIT 1;




--9--  9.Which stadium hosted the most goals scored in a single season?
SELECT 
M.SEASON,
M.STADIUM,
COUNT(G.GOAL_ID) AS TOTAL_GOALS
FROM Matches M
JOIN Goals G ON M.MATCH_ID = G.MATCH_ID
GROUP BY M.SEASON, M.STADIUM
ORDER BY TOTAL_GOALS DESC
LIMIT 5;


--10--  10.What was the highest-scoring match in a particular season?
SELECT
SEASON,
MATCH_ID,
HOME_TEAM_SCORE,
AWAY_TEAM_SCORE,
(HOME_TEAM_SCORE + AWAY_TEAM_SCORE) AS TOTAL_SCORE
FROM MATCHES
WHERE SEASON = '2019-2020' 
ORDER BY TOTAL_SCORE DESC
LIMIT 1;


--11-- 11.How many matches ended in a draw in a given season?
SELECT
SEASON,
COUNT(*) AS TOTAL_DRAWS
FROM MATCHES
WHERE SEASON = '2019-2020' AND HOME_TEAM_SCORE = AWAY_TEAM_SCORE
GROUP BY SEASON;


--12-- 12.Which team had the highest average score (home and away) in the season 2021-2022?
SELECT 
TEAM,
AVG(SCORE) AS AVG_SCORE
FROM(
SELECT HOME_TEAM AS TEAM, HOME_TEAM_SCORE AS SCORE
FROM MATCHES
WHERE SEASON ='2021-2022'

 UNION ALL
 
SELECT AWAY_TEAM AS TEAM, AWAY_TEAM_SCORE AS SCORE
FROM MATCHES
WHERE SEASON ='2021-2022'
) AS ALL_SCORES
GROUP BY TEAM
ORDER BY AVG_SCORE DESC
LIMIT 1;


--13-- 13.How many penalty shootouts occurred in a each season?
SELECT 
SEASON,
COUNT(PENALTY_SHOOT_OUT) AS TOTAL_PENALTY_SHOOT_OUT
FROM MATCHES
WHERE PENALTY_SHOOT_OUT = 1
GROUP BY SEASON
ORDER BY SEASON;


--14--  14.What is the average attendance for home teams in the 2021-2022 season?
SELECT 
SEASON,
HOME_TEAM,
AVG(ATTENDANCE) AS AVG_ATTENDENCE
FROM MATCHES
WHERE SEASON = '2021-2022'
GROUP BY HOME_TEAM, SEASON
ORDER BY AVG_ATTENDENCE DESC;


--15--  15.Which stadium hosted the most matches in a each season?
SELECT STADIUM,SEASON, NO_OF_MATCHES
FROM(
SELECT 
STADIUM,
SEASON,
COUNT(MATCH_ID) AS NO_OF_MATCHES,
RANK() OVER(PARTITION BY SEASON ORDER BY COUNT(MATCH_ID) DESC) AS RNK
FROM MATCHES
GROUP BY STADIUM,SEASON 
)AS RANKED
WHERE RNK = 1
ORDER BY SEASON;


--16--  16.What is the distribution of matches played in different countries in a season?
SELECT M.SEASON, P.NATIONALITY,
COUNT(DISTINCT M.MATCH_ID) AS TOTAL_MATCHES
FROM MATCHES AS M
JOIN PLAYERS AS P
ON M.HOME_TEAM = P.TEAM
GROUP BY M.SEASON,P.NATIONALITY
ORDER BY TOTAL_MATCHES DESC;


--17--  17.What was the most common result in matches (home win, away win, draw)?
SELECT RESULT, COUNT(*) AS TOTAL_MATCHES
FROM(
SELECT
MATCH_ID,
CASE
	WHEN HOME_TEAM_SCORE > AWAY_TEAM_SCORE THEN 'HOME WIN'
	WHEN HOME_TEAM_SCORE < AWAY_TEAM_SCORE THEN 'AWAY WIN'
	ELSE 'DRAW'
END AS RESULT
FROM MATCHES
) AS  RESULTS
GROUP BY RESULT
ORDER BY TOTAL_MATCHES DESC
limit 1
;



--18--  18.Which players have the highest total goals scored (including assists)?
SELECT 
    P.PLAYER_ID,
    P.FIRST_NAME,
    P.LAST_NAME,
    COUNT(G.PID) AS GOALS,
    COUNT(G.ASSIST) AS ASSISTS,
    COUNT(G.PID) + COUNT(G.ASSIST) AS TOTAL_CONTRIBUTIONS
FROM PLAYERS P
LEFT JOIN GOALS G 
    ON P.PLAYER_ID = G.PID 
GROUP BY P.PLAYER_ID, P.FIRST_NAME, P.LAST_NAME
ORDER BY TOTAL_CONTRIBUTIONS DESC
LIMIT 10;



--19--  19.What is the average height and weight of players per position?
SELECT PLAYER_ID, POSITION, AVG(WEIGHT) AS AVG_WEIGHT,
AVG(HEIGHT) AS AVG_HEIGHT
FROM PLAYERS
WHERE WEIGHT IS NOT NULL
GROUP BY POSITION,PLAYER_ID
ORDER BY PLAYER_ID;


--20-- 20.Which player has the most goals scored with their left foot?
SELECT G.PID, P.FIRST_NAME, P.LAST_NAME, COUNT(G.GOAL_ID) AS TOTAL_GOALS
FROM GOALS AS G
JOIN PLAYERS AS P
ON P.PLAYER_ID = G.PID
WHERE FOOT = 'L'
GROUP BY G.PID,P.FIRST_NAME, P.LAST_NAME
ORDER BY TOTAL_GOALS DESC
LIMIT 1;


--21-- 21.What is the average age of players per team?
SELECT 
TEAM,
AVG(EXTRACT(YEAR FROM AGE(DOB))) AS AVERAGE_AGE
FROM PLAYERS
GROUP BY TEAM;


--22-- 22.How many players are listed as playing for a each team in a season?
SELECT P.TEAM, M.SEASON, COUNT(P.PLAYER_ID) AS TOTAL_PLAYERS
FROM MATCHES AS M
JOIN PLAYERS AS P
ON M.HOME_TEAM = P.TEAM OR M.AWAY_TEAM = P.TEAM
GROUP BY SEASON,TEAM
ORDER BY SEASON;


--23--  23.Which player has played in the most matches in the each season?
SELECT SEASON,
PLAYER_ID,
MATCHES_PLAYED
FROM (
SELECT 
M.SEASON,
G.PID AS PLAYER_ID,
COUNT(DISTINCT G.MATCH_ID) AS MATCHES_PLAYED,
RANK() OVER (PARTITION BY M.SEASON ORDER BY COUNT(DISTINCT G.MATCH_ID) DESC) AS RNK
FROM GOALS G
JOIN MATCHES M ON G.MATCH_ID = M.MATCH_ID
GROUP BY M.SEASON, G.PID
) AS RankedPlayers
WHERE RNK = 1 
ORDER BY SEASON;


--24--  24.What is the most common position for players across all teams?
SELECT POSITION, COUNT(*) AS TOTAL_PLAYERS
FROM PLAYERS
GROUP BY POSITION
ORDER BY TOTAL_PLAYERS DESC
LIMIT 1;


--25--  25.Which players have never scored a goal?
SELECT P.PLAYER_ID,
       P.FIRST_NAME,
       P.LAST_NAME,
       P.TEAM
FROM PLAYERS AS P
LEFT JOIN GOALS AS G ON P.PLAYER_ID = G.PID
WHERE G.PID IS NULL;



--26--  26.Which team has the largest home stadium in terms of capacity?
SELECT t.TEAM_NAME, s.CAPACITY
FROM TEAMS t
JOIN STADIUMS s ON t.COUNTRY = s.COUNTRY
WHERE s.CAPACITY = (
SELECT MAX(CAPACITY)
FROM STADIUMS
)LIMIT 1;


--27--  Which teams from a each country participated in the UEFA competition in a season?
SELECT DISTINCT M.SEASON,
T.COUNTRY,
T.TEAM_NAME
FROM MATCHES AS M
JOIN TEAMS AS T
ON T.TEAM_NAME = M.HOME_TEAM OR
T.TEAM_NAME = M.AWAY_TEAM
ORDER BY M.SEASON, T.TEAM_NAME, T.COUNTRY;


--28--  28.Which team scored the most goals across home and away matches in a given season?
SELECT 
SEASON,
TEAM,
SUM(GOALS) AS TOTAL_GOALS
FROM (
SELECT SEASON, HOME_TEAM AS TEAM, HOME_TEAM_SCORE AS GOALS FROM MATCHES
UNION ALL
SELECT SEASON, AWAY_TEAM AS TEAM, AWAY_TEAM_SCORE FROM MATCHES
) AS AllGoals
GROUP BY SEASON, TEAM
ORDER BY SEASON, TOTAL_GOALS DESC;


--29-- 29.How many teams have home stadiums in a each city or country?
SELECT COUNTRY,
COUNT(*) AS TOTAL_TEAMS
FROM TEAMS
GROUP BY COUNTRY
ORDER BY TOTAL_TEAMS DESC;


--30--  30.Which teams had the most home wins in the 2021-2022 season?
SELECT 
HOME_TEAM AS TEAM,
COUNT(*) AS HOME_WINS
FROM MATCHES
WHERE SEASON = '2021-2022'
AND HOME_TEAM_SCORE > AWAY_TEAM_SCORE
GROUP BY HOME_TEAM
ORDER BY HOME_WINS DESC;


--31-- 31.Which stadium has the highest capacity?
SELECT T.HOME_STADIUM, MAX(S.CAPACITY) AS HIGHEST_CAPACITY
FROM STADIUMS AS S
JOIN TEAMS AS T ON T.COUNTRY = S.COUNTRY
GROUP BY HOME_STADIUM
ORDER BY HIGHEST_CAPACITY DESC
LIMIT 1;

--32-- 32.How many stadiums are located in a ‘Russia’ country or ‘London’ city?
SELECT COUNT(*) AS total_stadiums
FROM stadiums
WHERE country = 'Russia'
OR city = 'London';



--33-- 33.Which stadium hosted the most matches during a season?
SELECT SEASON,  STADIUM, COUNT(*) AS TOTAL_MATCHES
FROM MATCHES
GROUP BY SEASON, STADIUM
ORDER BY TOTAL_MATCHES DESC
LIMIT 1;


--34--  34.What is the average stadium capacity for teams participating in a each season?
SELECT 
SEASON, 
AVG(S.CAPACITY) AS AVG_CAPACITY
FROM MATCHES M
JOIN TEAMS T ON M.HOME_TEAM = T.TEAM_NAME
JOIN STADIUMS S ON T.HOME_STADIUM = S.NAME
GROUP BY SEASON;


--35--  35.How many teams play in stadiums with a capacity of more than 50,000?
SELECT 
NAME,
MAX(CAPACITY) AS TOTAL_CAPACITY
FROM STADIUMS
GROUP BY NAME
HAVING MAX(CAPACITY) > 50000
ORDER BY TOTAL_CAPACITY DESC;


--36--  36.Which stadium had the highest attendance on average during a season?

SELECT 
SEASON, STADIUM, AVG_ATTENDANCE
FROM(
SELECT SEASON,
STADIUM,
AVG(ATTENDANCE) AS AVG_ATTENDANCE,
RANK() OVER(PARTITION BY SEASON ORDER BY AVG(ATTENDANCE) DESC) AS RNK
FROM MATCHES
GROUP BY SEASON, STADIUM
) T
WHERE RNK=1;


--37--  37.What is the distribution of stadium capacities by country?
SELECT 
COUNTRY, 
AVG(CAPACITY) AS AVG_CAPACITY,
MIN(CAPACITY) AS MIN_CAPACITY,
MAX(CAPACITY) AS MAX_CAPACITY,
COUNT(*) AS TOTAL_STADIUMS
FROM STADIUMS
GROUP BY COUNTRY
ORDER BY COUNTRY;




--38--  38.Which players scored the most goals in matches held at a specific stadium?
SELECT 
p.FIRST_NAME || ' ' || p.LAST_NAME AS PLAYER_NAME,
COUNT(g.GOAL_ID) AS TOTAL_GOALS
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PID = p.PLAYER_ID
WHERE m.STADIUM = 'Old Trafford' 
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY TOTAL_GOALS DESC;


--39--  39.Which team won the most home matches in the season 2021-2022 (based on match scores)?
SELECT HOME_TEAM, COUNT(HOME_TEAM_SCORE) AS TOTAL_SCORE
FROM MATCHES
WHERE SEASON = '2021-2022'
GROUP BY HOME_TEAM
ORDER BY TOTAL_SCORE DESC
LIMIT 1;



--40--  Which players played for a team that scored the most goals in the 2021-2022 season?
SELECT 
p.TEAM,
COUNT(*) AS total_goals
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players p ON g.PID = p.PLAYER_ID
WHERE m.SEASON = '2021-2022' AND TEAM IS NOT NULL
GROUP BY p.TEAM
ORDER BY total_goals DESC
LIMIT 1;


--41--  41.How many goals were scored by home teams in matches where the attendance was above 50,000?
SELECT M.HOME_TEAM,  COUNT(*) AS TOTAL_GOALS
FROM GOALS AS G
JOIN MATCHES AS M
ON M.MATCH_ID = G.MATCH_ID
GROUP BY M.HOME_TEAM
HAVING MAX(ATTENDANCE) > 50000
ORDER BY TOTAL_GOALS DESC;

--42--  42.Which players played in matches where the score difference (home team score - away team score) was the highest?
SELECT DISTINCT p.FIRST_NAME || ' ' || p.LAST_NAME AS PLAYER_NAME,
p.TEAM
FROM Players p
JOIN Goals g ON p.PLAYER_ID = g.PID
WHERE g.MATCH_ID = (
SELECT m.MATCH_ID
FROM Matches m
JOIN Goals g ON m.MATCH_ID = g.MATCH_ID
JOIN Players p ON g.PID = p.PLAYER_ID
GROUP BY m.MATCH_ID, m.HOME_TEAM, m.AWAY_TEAM
ORDER BY ABS(
SUM(CASE WHEN p.TEAM = m.HOME_TEAM THEN 1 ELSE 0 END) -
SUM(CASE WHEN p.TEAM = m.AWAY_TEAM THEN 1 ELSE 0 END)
) DESC
LIMIT 1
);

--43--  43.How many goals did players score in matches that ended in penalty shootouts?
SELECT 
p.FIRST_NAME || ' ' || p.LAST_NAME AS PLAYER_NAME,
COUNT(g.GOAL_ID) AS TOTAL_GOALS
FROM Goals g
JOIN Players p ON g.PID = p.PLAYER_ID
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE G.GOAL_DESC = 'penalty'
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME
ORDER BY TOTAL_GOALS DESC;

--44--  44.What is the distribution of home team wins vs away team wins by country for all seasons?
SELECT 
    t.COUNTRY,
    SUM(CASE WHEN home_goals > away_goals THEN 1 ELSE 0 END) AS HOME_WINS,
    SUM(CASE WHEN away_goals > home_goals THEN 1 ELSE 0 END) AS AWAY_WINS
FROM (
    SELECT 
        m.MATCH_ID,
        m.HOME_TEAM,
        m.AWAY_TEAM,
        SUM(CASE WHEN p.TEAM = m.HOME_TEAM THEN 1 ELSE 0 END) AS home_goals,
        SUM(CASE WHEN p.TEAM = m.AWAY_TEAM THEN 1 ELSE 0 END) AS away_goals
    FROM Matches m
    JOIN Goals g ON m.MATCH_ID = g.MATCH_ID
    JOIN Players p ON g.PID = p.PLAYER_ID
    GROUP BY m.MATCH_ID, m.HOME_TEAM, m.AWAY_TEAM
) AS results
JOIN Teams t ON results.HOME_TEAM = t.TEAM_NAME
GROUP BY t.COUNTRY 
ORDER BY T.COUNTRY;


--45--  45.Which team scored the most goals in the highest-attended matches?
SELECT p.TEAM, COUNT(*) AS GOALS
FROM Goals g
JOIN Players p ON g.PID = p.PLAYER_ID
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.ATTENDANCE = (SELECT MAX(ATTENDANCE) FROM Matches)
GROUP BY p.TEAM
ORDER BY GOALS DESC
LIMIT 1;


--46-- 46.Which players assisted the most goals in matches where their team lost(you can include 3)?
SELECT 
    p.FIRST_NAME || ' ' || p.LAST_NAME AS PLAYER_NAME,
    p.TEAM,
    COUNT(g.ASSIST) AS TOTAL_ASSISTS
FROM Goals g
JOIN Players p ON g.ASSIST = p.PLAYER_ID
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
JOIN Players scorer ON g.PID = scorer.PLAYER_ID
GROUP BY p.PLAYER_ID, p.FIRST_NAME, p.LAST_NAME, p.TEAM, m.MATCH_ID, m.HOME_TEAM, m.AWAY_TEAM
HAVING (
    SUM(CASE WHEN scorer.TEAM = m.HOME_TEAM THEN 1 ELSE 0 END) <
    SUM(CASE WHEN scorer.TEAM = m.AWAY_TEAM THEN 1 ELSE 0 END) 
    AND p.TEAM = m.HOME_TEAM
)
OR (
    SUM(CASE WHEN scorer.TEAM = m.AWAY_TEAM THEN 1 ELSE 0 END) <
    SUM(CASE WHEN scorer.TEAM = m.HOME_TEAM THEN 1 ELSE 0 END) 
    AND p.TEAM = m.AWAY_TEAM
)
ORDER BY TOTAL_ASSISTS DESC
LIMIT 3;


--47--  47.What is the total number of goals scored by players who are positioned as defenders?
SELECT COUNT(*) AS TOTAL_GOALS
FROM Goals g
JOIN Players p ON g.PID = p.PLAYER_ID
WHERE p.POSITION = 'Defender';


--48--  48.Which players scored goals in matches that were held in stadiums with a capacity over 60,000?
SELECT DISTINCT 
p.FIRST_NAME,
p.LAST_NAME,
s.NAME AS STADIUM,
s.CAPACITY
FROM GOALS g
JOIN PLAYERS p ON g.PID = p.PLAYER_ID
JOIN MATCHES m ON g.MATCH_ID = m.MATCH_ID
JOIN STADIUMS s ON m.STADIUM = s.NAME
WHERE s.CAPACITY > 60000;



--49--  How many goals were scored in matches played in cities with specific stadiums in a season?
SELECT 
M.SEASON,
S.CITY,
COUNT(G.GOAL_ID) AS TOTAL_GOALS
FROM GOALS G
JOIN MATCHES M ON G.MATCH_ID = M.MATCH_ID
JOIN STADIUMS S ON M.STADIUM = S.NAME
GROUP BY M.SEASON, S.CITY
ORDER BY M.SEASON, S.CITY;



--50--  50.Which players scored goals in matches with the highest attendance (over 100,000)?
SELECT DISTINCT p.FIRST_NAME || ' ' || p.LAST_NAME AS PLAYER_NAME
FROM Goals g
JOIN Players p ON g.PID = p.PLAYER_ID
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.ATTENDANCE > 100000;




--51--  What is the average number of goals scored by each team in the first 30 minutes of a match?
SELECT P.TEAM, G.MATCH_ID, AVG(G.DURATION) AS AVG_DURATION
FROM GOALS AS G 
JOIN PLAYERS AS P
ON G.PID = P.PLAYER_ID
WHERE DURATION <=30
GROUP BY P.TEAM,G.MATCH_ID
ORDER BY AVG_DURATION DESC;


--52--  52.Which stadium had the highest average score difference between home and away teams?
SELECT STADIUM, 
AVG(ABS(HOME_TEAM_SCORE - AWAY_TEAM_SCORE)) AS AVG_SCORE
FROM MATCHES 
GROUP BY STADIUM
ORDER BY AVG_SCORE DESC
LIMIT 5;


--53--  53.How many players scored in every match they played during a given season?
SELECT COUNT(*) AS TOTAL_PLAYERS
FROM (
SELECT g.PID
FROM Goals g
JOIN Matches m ON g.MATCH_ID = m.MATCH_ID
WHERE m.SEASON = '2020-2021'                                         
GROUP BY g.PID
HAVING COUNT(DISTINCT g.MATCH_ID) = (                   
SELECT COUNT(DISTINCT g2.MATCH_ID)
FROM Goals g2
JOIN Matches m2 ON g2.MATCH_ID = m2.MATCH_ID
WHERE m2.SEASON = '2020-2021' AND g2.PID = g.PID
    )
) sub;



--54--  54.Which teams won the most matches with a goal difference of 3 or more in the 2021-2022 season?
SELECT TEAM, COUNT(*) AS BIG_WINS
FROM (
SELECT HOME_TEAM AS TEAM
FROM Matches
WHERE SEASON = '2021-2022'
AND HOME_TEAM_SCORE > AWAY_TEAM_SCORE
AND (HOME_TEAM_SCORE - AWAY_TEAM_SCORE) >= 3
   
UNION ALL
   
SELECT AWAY_TEAM AS TEAM
FROM Matches
WHERE SEASON = '2021-2022'
AND AWAY_TEAM_SCORE > HOME_TEAM_SCORE
AND (AWAY_TEAM_SCORE - HOME_TEAM_SCORE) >= 3
) t
GROUP BY TEAM
ORDER BY BIG_WINS DESC;


--55-- 55.Which player from a specific country has the highest goals per match ratio?
SELECT p.PLAYER_ID, p.FIRST_NAME,  p.NATIONALITY,
CAST(COUNT(g.GOAL_ID) AS FLOAT) / COUNT(DISTINCT g.MATCH_ID) AS GOALS_PER_MATCH
FROM Players p
JOIN Goals g ON p.PLAYER_ID = g.PID
WHERE p.NATIONALITY = 'Spain'   
GROUP BY p.PLAYER_ID, p.FIRST_NAME,  p.NATIONALITY
ORDER BY GOALS_PER_MATCH DESC
LIMIT 1;


