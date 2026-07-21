<div align="center">

# 🔍 Website Audit Database

### A self-recalculating SQL model of a Lighthouse/PageSpeed-style website audit

*Change one raw metric → watch the score ripple upward through every level, automatically.*

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Status](https://img.shields.io/badge/status-active-brightgreen?style=for-the-badge)

</div>

---

## 💡 What this is

This project takes a real Website Audit spreadsheet — the kind that scores a site's Performance, Accessibility, Best Practices, and SEO from dozens of individual technical checks — and rebuilds its entire scoring engine **inside MySQL**, with none of the logic hardcoded.

The interesting part isn't the data. It's that the *math* lives in the database itself:

- Update one raw measurement (say, "Time to First Byte") →
- its factor score recalculates instantly →
- the sub-factor it belongs to re-averages →
- the category it rolls into re-weights →
- the overall website score shifts —

all without a single manual `UPDATE` beyond the one number you changed.

## 🧠 How the "auto-recalculation" actually works

MySQL doesn't have spreadsheet-style formula cells, so this uses the two real SQL tools that do the same job:

| Excel behavior | SQL equivalent | Why |
|---|---|---|
| A cell formula that depends on cells *in the same row* | **Generated Columns** (`STORED`) | `factors.score` and `factors.flag` recompute the moment `value` changes — no trigger, no app code |
| A cell formula that depends on *other rows / other tables* | **Views** | `subfactor_scores`, `category_scores`, `overall_score` re-run their aggregation live, every time you query them |

That's the whole trick: same-row math → generated column. Cross-row math → view.

## 🏗️ Data model

```
categories (Level 1)
    │  Performance · Accessibility · Best Practices · SEO
    │
    └──< subfactors (Level 2)
             │  e.g. P1 "LCP", A2 "Image Alt Text", B1 "HTTPS Security"...
             │
             └──< factors (Level 3)
                      value, good/poor targets, type
                      → score & flag GENERATED live
```

4 relational tables, 3 views, 122 individually-scored factors, 24 sub-factors, 4 categories.

## 📁 Repo structure

```
├── sql/
│   ├── 01_create_database.sql   → sets up the database
│   ├── 02_categories.sql        → Level 1: the 4 top-level pillars
│   ├── 03_subfactors.sql        → Level 2: 24 sub-factors, FK → categories
│   ├── 04_factors.sql           → Level 3: 122 factors, generated score/flag columns
│   ├── 05_views.sql             → the live recalculation layer
│   └── 06_sample_queries.sql    → verification + the live-demo query
├── docs/
│   └── formulas.md              → every formula, mapped 1:1 from spreadsheet → SQL
└── README.md
```

## 🚀 Getting started

```bash
git clone https://github.com/<your-username>/website-audit-database.git
cd website-audit-database
```

Run the files **in order** inside your MySQL client:

```sql
SOURCE sql/01_create_database.sql;
SOURCE sql/02_categories.sql;
SOURCE sql/03_subfactors.sql;
SOURCE sql/04_factors.sql;
SOURCE sql/05_views.sql;
SOURCE sql/06_sample_queries.sql;
```

---

## 📊 Walkthrough with real output

Below is what each layer actually returns, using the real audit data in this repo. (These are the real computed results, formatted as tables for readability — swap in your own MySQL Workbench screenshot here once you've run it, if you want the visual too.)

### 1. Level 1 — `categories` (raw table, no scores yet)

```sql
SELECT * FROM categories;
```

| category_id | category_name | weight |
|---|---|---|
| C1 | Performance | 0.25 |
| C2 | Accessibility | 0.25 |
| C3 | Best Practices | 0.25 |
| C4 | SEO | 0.25 |

**Why no score here:** this table only stores what's *fixed* — the category and its weight. The score isn't stored anywhere; it's calculated fresh every time from Level 3, via the views below. That's what "dynamic" means in practice.

### 2. Level 3 — `factors` (this is where the formula lives)

```sql
SELECT factor_id, factor_name, value, type, score, flag
FROM factors WHERE subfactor_id = 'P1';
```

| factor_id | factor_name | value | type | score | flag |
|---|---|---|---|---|---|
| P1F1 | Time to First Byte | 1300 | Scaled | 50.00 | OK |
| P1F2 | HTML Download Time | 180 | Scaled | 100.00 | OK |
| P1F3 | CSS Blocking Time | 350 | Scaled | 25.00 | ⚠ Fix |
| P1F4 | Largest Image Download | 1400 | Scaled | 0.00 | ⚠ Fix |
| P1F5 | Largest Element Render | 3300 | Scaled | 46.67 | ⚠ Fix |
| P1F6 | Font Loading Time | 200 | Scaled | 0.00 | ⚠ Fix |

**What's happening:** `score` and `flag` were never inserted — they're `GENERATED COLUMNS`. MySQL computed all 6 of these the instant the `INSERT` ran, straight from `value`, `good_score`, and `poor_score`.

### 3. Level 2 — `subfactor_scores` view (averages Level 3 live)

```sql
SELECT * FROM subfactor_scores WHERE category_id = 'C1';
```

| subfactor_id | subfactor_name | weight | score |
|---|---|---|---|
| P1 | LCP — Largest Contentful Paint | 0.25 | 36.94 |
| P2 | TBT — Total Blocking Time | 0.30 | 48.00 |
| P3 | CLS — Cumulative Layout Shift | 0.25 | 60.00 |
| P4 | FCP — First Contentful Paint | 0.10 | 72.22 |
| P5 | Speed Index | 0.10 | 30.00 |
| P6 | Diagnostics & Opportunities | 0.00 | *(NULL — informational only)* |

**What's happening:** `36.94` for P1 is the average of the 6 factor scores above (50, 100, 25, 0, 46.67, 0). Nobody calculated that by hand — the view's `AVG()` did it.

### 4. Level 1 — `category_scores` view (weighted rollup)

```sql
SELECT * FROM category_scores;
```

| category_id | category_name | score | status |
|---|---|---|---|
| C1 | Performance | 48.86 | Poor |
| C2 | Accessibility | 71.14 | Good |
| C3 | Best Practices | 54.61 | Needs Improvement |
| C4 | SEO | 92.08 | Excellent |

### 5. `overall_score` view (the single final number)

```sql
SELECT * FROM overall_score;
```

| category_name | score | status |
|---|---|---|
| OVERALL WEBSITE SCORE | 66.67 | Needs Improvement |

---

## ⚡ The live-recalculation demo

This is the actual point of the whole project — proving the ripple effect works without touching anything but one number.

```sql
-- BEFORE
SELECT * FROM subfactor_scores WHERE subfactor_id = 'P1';
-- score: 36.94

SELECT * FROM category_scores WHERE category_id = 'C1';
-- score: 48.86 | status: Poor
```

```sql
-- Change one raw input — nothing else
UPDATE factors SET value = 400 WHERE factor_id = 'P1F1';
```

```sql
-- AFTER — same two queries, run again
SELECT * FROM subfactor_scores WHERE subfactor_id = 'P1';
-- score: 45.28   ⬆ (was 36.94)

SELECT * FROM category_scores WHERE category_id = 'C1';
-- score: 50.94   ⬆ (was 48.86)   status: still Poor, but closing in on 50
```

| | Before | After |
|---|---|---|
| `P1F1.score` | 50.00 | 100.00 |
| `subfactor_scores` (P1) | 36.94 | 45.28 |
| `category_scores` (C1) | 48.86 | 50.94 |

One `UPDATE`. Two levels moved. Zero recalculation logic written by hand.

## 🗺️ Roadmap

- [ ] Level 4 — Optimization Suggestions table (`Est. Score Gain` live-linked to sub-factor weight)
- [ ] Reference table — Official PageSpeed scores vs. this model's scores, with a `difference` view
- [ ] Export to a small dashboard (Python/Streamlit or similar) reading straight from the views

## 🛠️ Tech

- MySQL 8.0+ (needs `GENERATED COLUMNS` support)
- No ORM, no app layer — pure SQL

---

<div align="center">
<sub>Built as a hands-on exercise in translating a real spreadsheet's live-calculation model into proper relational SQL.</sub>
</div>


