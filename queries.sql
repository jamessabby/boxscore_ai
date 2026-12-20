-- Example queries for the games table. Run with: python run_query.py

-- Team records for the season, best first
SELECT TEAM_ABBREVIATION,
       SUM(CASE WHEN WL = 'W' THEN 1 ELSE 0 END) AS wins,
       SUM(CASE WHEN WL = 'L' THEN 1 ELSE 0 END) AS losses
FROM games
GROUP BY TEAM_ABBREVIATION
ORDER BY wins DESC
LIMIT 5;

-- Home vs away win rate across the league
SELECT 
    CASE 
        WHEN MATCHUP LIKE '%vs.%' THEN 
        'Home' ELSE 
        'Away' END AS venue,    
    COUNT(*) AS games,
    ROUND(AVG(CASE WHEN WL = 'W' THEN 1.0 ELSE 0 END), 3) AS win_rate
FROM games
GROUP BY venue;

-- Average point margin per team (self-join on GAME_ID to get the opponent's points)
SELECT t.TEAM_ABBREVIATION,
       ROUND(AVG(t.PTS - o.PTS), 1) AS avg_margin
FROM games t
JOIN games o ON t.GAME_ID = o.GAME_ID AND t.TEAM_ID <> o.TEAM_ID
GROUP BY t.TEAM_ABBREVIATION
ORDER BY avg_margin DESC
LIMIT 5;
