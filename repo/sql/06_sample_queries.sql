-- ============================================================
-- 06_sample_queries.sql
-- A few queries worth running to understand and demo the model.
-- ============================================================

USE website_audit_db;

-- 1. See every table's raw data
SELECT * FROM categories;
SELECT * FROM subfactors ORDER BY category_id, subfactor_id;
SELECT * FROM factors LIMIT 10;

-- 2. See the live-calculated scores at every level
SELECT * FROM subfactor_scores ORDER BY category_id;
SELECT * FROM category_scores;
SELECT * FROM overall_score;

-- 3. Every hard failure across the whole audit, with full context
SELECT f.factor_name, f.value, f.unit, f.flag, s.subfactor_name, c.category_name
FROM factors f
JOIN subfactors s ON f.subfactor_id = s.subfactor_id
JOIN categories c ON s.category_id = c.category_id
WHERE f.flag = '⚠ Fix';

-- 4. Count of OK vs Fix per category
SELECT c.category_name, f.flag, COUNT(*) AS total
FROM factors f
JOIN subfactors s ON f.subfactor_id = s.subfactor_id
JOIN categories c ON s.category_id = c.category_id
WHERE f.flag IS NOT NULL
GROUP BY c.category_name, f.flag
ORDER BY c.category_name, f.flag;

-- 5. THE LIVE-DYNAMIC DEMO
-- Change one raw input value, and watch it ripple through
-- every level automatically -- zero manual recalculation.
UPDATE factors SET value = 400 WHERE factor_id = 'P1F1';

SELECT * FROM subfactor_scores WHERE subfactor_id = 'P1';
SELECT * FROM category_scores  WHERE category_id  = 'C1';
SELECT * FROM overall_score;
