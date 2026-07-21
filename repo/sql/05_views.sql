-- ============================================================
-- 05_views.sql
-- The "dynamic recalculation" layer.
-- Views are saved queries that re-run live every time you
-- SELECT from them -- this is what mirrors Excel's automatic
-- recalculation for anything that spans MULTIPLE rows/tables
-- (score/flag inside factors.sql already handles same-row
-- recalculation via GENERATED COLUMNS).
-- ============================================================

USE website_audit_db;

DROP VIEW IF EXISTS overall_score;
DROP VIEW IF EXISTS category_scores;
DROP VIEW IF EXISTS subfactor_scores;

-- LEVEL 2 Score = AVERAGEIF(all factors under this sub-factor)
CREATE VIEW subfactor_scores AS
SELECT
  s.subfactor_id,
  s.subfactor_name,
  s.category_id,
  s.weight,
  ROUND(AVG(f.score), 2) AS score
FROM subfactors s
LEFT JOIN factors f ON f.subfactor_id = s.subfactor_id
GROUP BY s.subfactor_id, s.subfactor_name, s.category_id, s.weight;

-- LEVEL 1 Score = SUMPRODUCT(sub-factor weight, sub-factor score)
CREATE VIEW category_scores AS
SELECT
  c.category_id,
  c.category_name,
  c.weight,
  ROUND(SUM(sf.weight * sf.score) / SUM(sf.weight), 2) AS score,
  ROUND(SUM(sf.weight * sf.score) / SUM(sf.weight), 2) / 100 AS percentage,
  CASE
    WHEN SUM(sf.weight * sf.score) / SUM(sf.weight) >= 90 THEN 'Excellent'
    WHEN SUM(sf.weight * sf.score) / SUM(sf.weight) >= 70 THEN 'Good'
    WHEN SUM(sf.weight * sf.score) / SUM(sf.weight) >= 50 THEN 'Needs Improvement'
    ELSE 'Poor'
  END AS status
FROM categories c
JOIN subfactor_scores sf ON sf.category_id = c.category_id
WHERE sf.score IS NOT NULL
GROUP BY c.category_id, c.category_name, c.weight;

-- OVERALL Score = SUMPRODUCT(category weight, category score)
CREATE VIEW overall_score AS
SELECT
  'OVR' AS category_id,
  'OVERALL WEBSITE SCORE' AS category_name,
  SUM(c.weight) AS weight,
  ROUND(SUM(c.weight * cs.score), 2) AS score,
  ROUND(SUM(c.weight * cs.score), 2) / 100 AS percentage,
  CASE
    WHEN SUM(c.weight * cs.score) >= 90 THEN 'Excellent'
    WHEN SUM(c.weight * cs.score) >= 70 THEN 'Good'
    WHEN SUM(c.weight * cs.score) >= 50 THEN 'Needs Improvement'
    ELSE 'Poor'
  END AS status
FROM categories c
JOIN category_scores cs ON cs.category_id = c.category_id;
