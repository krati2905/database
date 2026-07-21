-- ============================================================
-- 02_categories.sql
-- LEVEL 1 — Category, Category ID, Weight
-- The four top-level pillars every score rolls up into.
-- ============================================================

USE website_audit_db;

DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
  category_id     VARCHAR(5) PRIMARY KEY,
  category_name   VARCHAR(50),
  weight          DECIMAL(4,2)
);

INSERT INTO categories (category_id, category_name, weight) VALUES
('C1', 'Performance',    0.25),
('C2', 'Accessibility',  0.25),
('C3', 'Best Practices', 0.25),
('C4', 'SEO',            0.25);
