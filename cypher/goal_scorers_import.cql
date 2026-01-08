LOAD CSV WITH HEADERS FROM 'file:///goalscorers.csv' AS row
WITH row
WHERE row.scorer IS NOT NULL
  AND row.team IS NOT NULL
  AND row.home_team IS NOT NULL
  AND row.away_team IS NOT NULL
  AND row.date IS NOT NULL

// Player and his team
MERGE (player:Player {name: row.scorer})
MERGE (team:Team {name: row.team})
MERGE (player)-[:PLAYS_FOR]->(team)

WITH row, player

// Match matching
MATCH (match:Match)
MATCH (home:Team {name: row.home_team})-[:PLAYED_AS {role: "home"}]->(match)
MATCH (away:Team {name: row.away_team})-[:PLAYED_AS {role: "away"}]->(match)
WHERE match.date = date(row.date)

// Goal
CREATE (player)-[:SCORED_GOAL {
  own_goal: row.own_goal = "TRUE",
  penalty: row.penalty = "TRUE"
}]->(match);
