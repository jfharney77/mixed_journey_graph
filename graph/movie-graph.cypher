MATCH (n)
DETACH DELETE n;

CREATE CONSTRAINT person_name IF NOT EXISTS
FOR (p:Person)
REQUIRE p.name IS UNIQUE;

CREATE CONSTRAINT movie_title IF NOT EXISTS
FOR (m:Movie)
REQUIRE m.title IS UNIQUE;

MERGE (keanu:Person {name: 'Keanu Reeves'})
SET keanu.born = 1964;

MERGE (carrie:Person {name: 'Carrie-Anne Moss'})
SET carrie.born = 1967;

MERGE (laurence:Person {name: 'Laurence Fishburne'})
SET laurence.born = 1961;

MERGE (hugo:Person {name: 'Hugo Weaving'})
SET hugo.born = 1960;

MERGE (lana:Person {name: 'Lana Wachowski'})
SET lana.born = 1965;

MERGE (lilly:Person {name: 'Lilly Wachowski'})
SET lilly.born = 1967;

MERGE (tom:Person {name: 'Tom Hanks'})
SET tom.born = 1956;

MERGE (robert:Person {name: 'Robert Zemeckis'})
SET robert.born = 1951;

MERGE (matrix:Movie {title: 'The Matrix'})
SET matrix.tagline = 'Welcome to the Real World', matrix.released = 1999;

MERGE (reloaded:Movie {title: 'The Matrix Reloaded'})
SET reloaded.tagline = 'Free your mind', reloaded.released = 2003;

MERGE (forrest:Movie {title: 'Forrest Gump'})
SET forrest.tagline = 'Life is like a box of chocolates', forrest.released = 1994;

MERGE (keanu)-[:ACTED_IN {roles: ['Neo']}]->(matrix)
MERGE (carrie)-[:ACTED_IN {roles: ['Trinity']}]->(matrix)
MERGE (laurence)-[:ACTED_IN {roles: ['Morpheus']}]->(matrix)
MERGE (hugo)-[:ACTED_IN {roles: ['Agent Smith']}]->(matrix)
MERGE (lana)-[:DIRECTED]->(matrix)
MERGE (lilly)-[:DIRECTED]->(matrix)

MERGE (keanu)-[:ACTED_IN {roles: ['Neo']}]->(reloaded)
MERGE (carrie)-[:ACTED_IN {roles: ['Trinity']}]->(reloaded)
MERGE (laurence)-[:ACTED_IN {roles: ['Morpheus']}]->(reloaded)
MERGE (hugo)-[:ACTED_IN {roles: ['Agent Smith']}]->(reloaded)
MERGE (lana)-[:DIRECTED]->(reloaded)
MERGE (lilly)-[:DIRECTED]->(reloaded)

MERGE (tom)-[:ACTED_IN {roles: ['Forrest Gump']}]->(forrest)
MERGE (robert)-[:DIRECTED]->(forrest);