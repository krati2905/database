-- ============================================================
-- 04_factors.sql
-- LEVEL 3 — Factor ID, Sub-Factor ID (FK), Factor Name, Value,
--           Unit, Type, Good (=100 pts), Poor (=0 pts),
--           Score (0-100), Good Range, Flag
--
-- score and flag are GENERATED COLUMNS: MySQL recalculates them
-- automatically the instant 'value' changes -- the direct SQL
-- equivalent of an Excel formula cell.
-- ============================================================

USE website_audit_db;

DROP TABLE IF EXISTS factors;

CREATE TABLE factors (
  factor_id     VARCHAR(15) PRIMARY KEY,
  subfactor_id  VARCHAR(5),
  factor_name   VARCHAR(150),
  value         VARCHAR(20),      -- text so it can hold numbers AND 'Yes'/'No'
  unit          VARCHAR(10),
  type          VARCHAR(20),      -- Scaled | Boolean | BooleanInverse | Reference
  good_score    DECIMAL(10,2) NULL,
  poor_score    DECIMAL(10,2) NULL,
  good_range    VARCHAR(120),

  score DECIMAL(6,2) AS (
    CASE
      WHEN type = 'Scaled' THEN
        GREATEST(0, LEAST(100, 100 * (poor_score - CAST(value AS DECIMAL(10,2))) / (poor_score - good_score)))
      WHEN type = 'Boolean' THEN
        CASE WHEN value = 'Yes' THEN 100 ELSE 0 END
      WHEN type = 'BooleanInverse' THEN
        CASE WHEN value = 'No' THEN 100 ELSE 0 END
      ELSE NULL   -- Reference type: informational only, not scored
    END
  ) STORED,

  flag VARCHAR(10) AS (
    CASE
      WHEN type = 'Reference' THEN NULL
      WHEN (CASE
              WHEN type = 'Scaled' THEN GREATEST(0, LEAST(100, 100 * (poor_score - CAST(value AS DECIMAL(10,2))) / (poor_score - good_score)))
              WHEN type = 'Boolean' THEN CASE WHEN value = 'Yes' THEN 100 ELSE 0 END
              WHEN type = 'BooleanInverse' THEN CASE WHEN value = 'No' THEN 100 ELSE 0 END
            END) < 70 THEN '⚠ Fix'
      ELSE 'OK'
    END
  ) STORED,

  FOREIGN KEY (subfactor_id) REFERENCES subfactors(subfactor_id)
);

INSERT INTO factors (factor_id, subfactor_id, factor_name, value, unit, type, good_score, poor_score, good_range) VALUES
('P1F1', 'P1', 'Time to First Byte', 1300, 'ms', 'Scaled', 800, 1800, '<= 800 ms (poor >= 1800)'),
('P1F2', 'P1', 'HTML Download Time', 180, 'ms', 'Scaled', 300, 600, '<= 300 ms (poor >= 600)'),
('P1F3', 'P1', 'CSS Blocking Time', 350, 'ms', 'Scaled', 200, 400, '<= 200 ms (poor >= 400)'),
('P1F4', 'P1', 'Largest Image Download', 1400, 'ms', 'Scaled', 500, 1000, '<= 500 ms (poor >= 1000)'),
('P1F5', 'P1', 'Largest Element Render (= LCP, Lab)', 3300, 'ms', 'Scaled', 2500, 4000, '<= 2500 ms (poor >= 4000)'),
('P1F6', 'P1', 'Font Loading Time', 200, 'ms', 'Scaled', 100, 200, '<= 100 ms (poor >= 200)'),
('P2F1', 'P2', 'JavaScript Execution Time (= TBT, Lab)', 40, 'ms', 'Scaled', 200, 600, '<= 200 ms (poor >= 600)'),
('P2F2', 'P2', 'Long Tasks Found', 8, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P2F3', 'P2', 'Main Thread Blocking', 320, 'ms', 'Scaled', 200, 400, '<= 200 ms (poor >= 400)'),
('P2F4', 'P2', 'Third-Party Script Time', 210, 'ms', 'Scaled', 100, 200, '<= 100 ms (poor >= 200)'),
('P2F5', 'P2', 'DOM Processing Time', 120, 'ms', 'Scaled', 100, 200, '<= 100 ms (poor >= 200)'),
('P3F1', 'P3', 'Images Without Dimensions', 6, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P3F2', 'P3', 'Ads Causing Shift', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P3F3', 'P3', 'Dynamic Content Shifts', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P3F4', 'P3', 'Font Swap Events', 4, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P3F5', 'P3', 'Layout Shift Events', 5, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('P3F6', 'P3', 'Cumulative Layout Shift (Lab, overall)', 0.04, 'score', 'Reference', NULL, NULL, NULL),
('P4F1', 'P4', 'DNS Lookup', 35, 'ms', 'Scaled', 50, 100, '<= 50 ms (poor >= 100)'),
('P4F2', 'P4', 'TCP Connection', 60, 'ms', 'Scaled', 100, 200, '<= 100 ms (poor >= 200)'),
('P4F3', 'P4', 'SSL Handshake', 90, 'ms', 'Scaled', 100, 200, '<= 100 ms (poor >= 200)'),
('P4F4', 'P4', 'Time to First Byte', 1300, 'ms', 'Scaled', 800, 1800, '<= 800 ms (poor >= 1800)'),
('P4F5', 'P4', 'CSS Blocking', 500, 'ms', 'Scaled', 200, 400, '<= 200 ms (poor >= 400)'),
('P4F6', 'P4', 'First Paint Render (= FCP, Lab)', 2000, 'ms', 'Scaled', 1800, 3000, '<= 1800 ms (poor >= 3000)'),
('P5F1', 'P5', 'Above-Fold Image Load', 1200, 'ms', 'Scaled', 800, 1600, '<= 800 ms (poor >= 1600)'),
('P5F2', 'P5', 'CSS Render Time', 500, 'ms', 'Scaled', 200, 400, '<= 200 ms (poor >= 400)'),
('P5F3', 'P5', 'JavaScript Render Time', 650, 'ms', 'Scaled', 300, 600, '<= 300 ms (poor >= 600)'),
('P5F4', 'P5', 'DOM Render Time', 400, 'ms', 'Scaled', 200, 400, '<= 200 ms (poor >= 400)'),
('P5F5', 'P5', 'Visual Completion (= Speed Index, Lab)', 2200, 'ms', 'Scaled', 3400, 5800, '<= 3400 ms (poor >= 5800)'),
('P6F1', 'P6', 'Render-Blocking Requests (est. savings)', 1000, 'ms', 'Reference', NULL, NULL, NULL),
('P6F2', 'P6', 'Reduce Unused JavaScript (est. savings)', 320, 'KiB', 'Reference', NULL, NULL, NULL),
('P6F3', 'P6', 'Reduce Unused CSS (est. savings)', 44, 'KiB', 'Reference', NULL, NULL, NULL),
('P6F4', 'P6', 'Efficient Cache Lifetimes (est. savings)', 158, 'KiB', 'Reference', NULL, NULL, NULL),
('P6F5', 'P6', 'Legacy JavaScript (est. savings)', 9, 'KiB', 'Reference', NULL, NULL, NULL),
('P6F6', 'P6', 'Interaction to Next Paint (Field)', 185, 'ms', 'Reference', NULL, NULL, NULL),
('A1F1', 'A1', 'Contrast Ratio', 3.8, 'ratio', 'Scaled', 4.5, 1.35, '>= 4.5 ratio (poor <= 1.35)'),
('A1F2', 'A1', 'Low Contrast Text', 5, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A1F3', 'A1', 'Low Contrast Buttons', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A1F4', 'A1', 'Low Contrast Links', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A2F1', 'A2', 'Missing Alt Text', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A2F2', 'A2', 'Empty Alt Attributes', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A2F3', 'A2', 'Decorative Images Tagged', 4, 'count', 'Reference', NULL, NULL, NULL),
('A2F4', 'A2', 'Total Images Scanned', 50, 'count', 'Reference', NULL, NULL, NULL),
('A3F1', 'A3', 'Missing Labels', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A3F2', 'A3', 'Placeholder-Only Inputs', 4, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A3F3', 'A3', 'Required Fields', 8, 'count', 'Reference', NULL, NULL, NULL),
('A3F4', 'A3', 'Total Inputs Scanned', 18, 'count', 'Reference', NULL, NULL, NULL),
('A4F1', 'A4', 'Keyboard Traps', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A4F2', 'A4', 'Missing Focus Indicators', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A4F3', 'A4', 'Tab Order Errors', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A4F4', 'A4', 'Focusable Elements', 82, 'count', 'Reference', NULL, NULL, NULL),
('A5F1', 'A5', 'Missing ARIA Labels', 4, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A5F2', 'A5', 'Invalid ARIA Roles', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A5F3', 'A5', 'Missing Descriptions', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A5F4', 'A5', 'Landmark Errors', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A6F1', 'A6', 'Missing Headings', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A6F2', 'A6', 'Incorrect Heading Order', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('A6F3', 'A6', 'H1 Count', 1, 'count', 'Reference', NULL, NULL, NULL),
('A6F4', 'A6', 'H2 Count', 8, 'count', 'Reference', NULL, NULL, NULL),
('A6F5', 'A6', 'List Items Use Valid Markup', 'No', 'pass/fail', 'Boolean', NULL, NULL, 'Should be Yes'),
('A6F6', 'A6', 'Passed Automated Audits', 28, 'count', 'Reference', NULL, NULL, NULL),
('A6F7', 'A6', 'Not Applicable Audits', 33, 'count', 'Reference', NULL, NULL, NULL),
('A6F8', 'A6', 'Manual Check Required', 10, 'count', 'Reference', NULL, NULL, NULL),
('B1F1', 'B1', 'Mixed Content Warnings', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B1F2', 'B1', 'HTTPS Enabled', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F3', 'B1', 'SSL Certificate Valid', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F4', 'B1', 'Secure Cookies', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F5', 'B1', 'Uses Third-Party Cookies', 'Yes', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('B1F6', 'B1', 'CSP Effective Against XSS', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F7', 'B1', 'Strong HSTS Policy', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F8', 'B1', 'Proper Origin Isolation (COOP)', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B1F9', 'B1', 'Trusted Types (DOM XSS Mitigation)', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('B2F1', 'B2', 'Runtime Errors', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B2F2', 'B2', 'Syntax Errors', 0, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B2F3', 'B2', 'Promise Rejections', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B2F4', 'B2', 'Failed Resource Loads', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B2F5', 'B2', 'Browser Errors Logged to Console', 'Yes', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('B2F6', 'B2', 'Issues Logged in DevTools Panel', 'Yes', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('B3F1', 'B3', 'Console Errors', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B3F2', 'B3', 'Console Warnings', 6, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B3F3', 'B3', 'Failed Network Requests', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B3F4', 'B3', 'Missing Resources', 4, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B3F5', 'B3', 'Missing Source Maps (large 1st-party JS)', 'Yes', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('B4F1', 'B4', 'Deprecated JS APIs', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B4F2', 'B4', 'Deprecated HTML Tags', 0, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B4F3', 'B4', 'Deprecated CSS Properties', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B4F4', 'B4', 'Vendor-Prefixed Code', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B5F1', 'B5', 'Outdated Libraries', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B5F2', 'B5', 'Vulnerable Libraries', 1, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B5F3', 'B5', 'Total Libraries Detected', 12, 'count', 'Reference', NULL, NULL, NULL),
('B5F4', 'B5', 'CDN-Hosted Libraries', 8, 'count', 'Reference', NULL, NULL, NULL),
('B6F1', 'B6', 'Oversized Images', 5, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('B6F2', 'B6', 'WebP/AVIF Images Used', 18, 'count', 'Reference', NULL, NULL, NULL),
('B6F3', 'B6', 'Lazy-Loaded Images', 12, 'count', 'Reference', NULL, NULL, NULL),
('B6F4', 'B6', 'Compressed Images', 25, 'count', 'Reference', NULL, NULL, NULL),
('B6F5', 'B6', 'Images with Incorrect Aspect Ratio', 'Yes', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('S1F1', 'S1', 'Title Length', 58, 'chars', 'Scaled', 60, 120, '<= 60 chars (poor >= 120)'),
('S1F2', 'S1', 'Title Exists', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S1F3', 'S1', 'Duplicate Title', 'No', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('S1F4', 'S1', 'Keyword Present in Title', 2, 'count', 'Reference', NULL, NULL, NULL),
('S2F1', 'S2', 'Description Length', 145, 'chars', 'Scaled', 160, 320, '<= 160 chars (poor >= 320)'),
('S2F2', 'S2', 'Description Exists', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S2F3', 'S2', 'Duplicate Description', 'No', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('S2F4', 'S2', 'Keyword Present in Description', 3, 'count', 'Reference', NULL, NULL, NULL),
('S3F1', 'S3', 'Missing H1', 'No', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No'),
('S3F2', 'S3', 'H1 Count', 1, 'count', 'Reference', NULL, NULL, NULL),
('S3F3', 'S3', 'H2 Count', 8, 'count', 'Reference', NULL, NULL, NULL),
('S3F4', 'S3', 'H3 Count', 12, 'count', 'Reference', NULL, NULL, NULL),
('S3F5', 'S3', 'Valid rel=canonical Present', 'No', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S3F6', 'S3', 'Page Indexable (bot warning only)', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S4F1', 'S4', 'Robots.txt Exists', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S4F2', 'S4', 'Crawling Allowed', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S4F3', 'S4', 'Sitemap Referenced in Robots.txt', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S4F4', 'S4', 'Disallow Rules', 3, 'count', 'Reference', NULL, NULL, NULL),
('S4F5', 'S4', 'Blocks archive.org_bot (partial)', 1, 'bot', 'Reference', NULL, NULL, 'Page still indexable overall'),
('S5F1', 'S5', 'Sitemap Exists', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S5F2', 'S5', 'Valid XML Format', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S5F3', 'S5', 'Total URLs Listed', 120, 'count', 'Reference', NULL, NULL, NULL),
('S5F4', 'S5', 'Recently Updated (< 30 days)', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S6F1', 'S6', 'Responsive Viewport', 'Yes', 'bool', 'Boolean', NULL, NULL, 'Should be Yes'),
('S6F2', 'S6', 'Text Too Small to Read', 2, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('S6F3', 'S6', 'Touch Targets Too Close', 3, 'count', 'Scaled', 0, 10, '<= 0 count (poor >= 10)'),
('S6F4', 'S6', 'Horizontal Scroll Present', 'No', 'bool', 'BooleanInverse', NULL, NULL, 'Should be No');
