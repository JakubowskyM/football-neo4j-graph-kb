LOAD CSV WITH HEADERS FROM 'file:///results.csv' AS row
WITH row
WHERE row.home_team IS NOT NULL
  AND row.away_team IS NOT NULL
  AND row.tournament IS NOT NULL
  AND row.city IS NOT NULL
  AND row.country IS NOT NULL

// Match details
MERGE (home:Team {name: row.home_team})
MERGE (away:Team {name: row.away_team})
MERGE (tournament:Tournament {name: row.tournament})
MERGE (city:City {name: row.city})
MERGE (country:Country {name: row.country})
MERGE (city)-[:LOCATED_IN]->(country)

// Match
CREATE (match:Match {
  date: date(row.date),
  home_score: toInteger(row.home_score),
  away_score: toInteger(row.away_score),
  neutral: row.neutral = "TRUE"
})

// Relations
MERGE (home)-[:PLAYED_AS {role: "home"}]->(match)
MERGE (away)-[:PLAYED_AS {role: "away"}]->(match)
MERGE (match)-[:IN_TOURNAMENT]->(tournament)
MERGE (match)-[:PLAYED_IN]->(city);
