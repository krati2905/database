-- ============================================================
-- 03_subfactors.sql
-- LEVEL 2 — Sub-Factor ID, Sub-Factor Name, Weight
-- Each sub-factor belongs to exactly one category (FOREIGN KEY).
-- ============================================================

USE website_audit_db;

DROP TABLE IF EXISTS subfactors;

CREATE TABLE subfactors (
  subfactor_id    VARCHAR(5) PRIMARY KEY,
  subfactor_name  VARCHAR(100),
  category_id     VARCHAR(5),
  weight          DECIMAL(4,2),
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

INSERT INTO subfactors (subfactor_id, subfactor_name, category_id, weight) VALUES
('P1', 'LCP — Largest Contentful Paint', 'C1', 0.25),
('P2', 'TBT — Total Blocking Time',      'C1', 0.30),
('P3', 'CLS — Cumulative Layout Shift',  'C1', 0.25),
('P4', 'FCP — First Contentful Paint',   'C1', 0.10),
('P5', 'Speed Index',                    'C1', 0.10),
('P6', 'Diagnostics & Opportunities (informational)', 'C1', 0.00),

('A1', 'Color Contrast',        'C2', 0.20),
('A2', 'Image Alt Text',        'C2', 0.20),
('A3', 'Form Labels',           'C2', 0.15),
('A4', 'Keyboard Navigation',   'C2', 0.15),
('A5', 'ARIA Attributes',       'C2', 0.15),
('A6', 'Heading Structure',     'C2', 0.15),

('B1', 'HTTPS Security',          'C3', 0.25),
('B2', 'JavaScript Errors',       'C3', 0.20),
('B3', 'Console Errors',          'C3', 0.15),
('B4', 'Deprecated APIs',         'C3', 0.15),
('B5', 'Third-Party Libraries',   'C3', 0.15),
('B6', 'Image Optimization',      'C3', 0.10),

('S1', 'Meta Title',              'C4', 0.25),
('S2', 'Meta Description',        'C4', 0.20),
('S3', 'Heading Structure (SEO)', 'C4', 0.20),
('S4', 'Robots.txt',              'C4', 0.15),
('S5', 'Sitemap.xml',             'C4', 0.10),
('S6', 'Mobile Friendliness',     'C4', 0.10);
