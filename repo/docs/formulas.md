# Formula Reference — Spreadsheet → SQL

Every calculation in the original spreadsheet, and exactly where it lives in this database.

## Level 3 — Factor Score

**Spreadsheet:**
```
=IF(Type="Scaled", 100*(Poor-Value)/(Poor-Good),
 IF(Type="Boolean", IF(Value="Yes",100,0),
 IF(Type="BooleanInverse", IF(Value="No",100,0), "")))
```

**SQL:** `factors.score` — a `GENERATED COLUMN` in `04_factors.sql`.

Handles all 4 factor types used in the sheet:
| Type | Meaning | Score logic |
|---|---|---|
| `Scaled` | Numeric metric with a Good/Poor range (e.g. load time in ms) | Straight-line interpolation between Good (=100) and Poor (=0) |
| `Boolean` | A "should be Yes" check (e.g. HTTPS Enabled) | `Yes` → 100, else 0 |
| `BooleanInverse` | A "should be No" check (e.g. Duplicate Title) | `No` → 100, else 0 |
| `Reference` | Informational only, not scored | `NULL` |

## Level 3 — Flag

**Spreadsheet:** `=IF(Score="", "", IF(Score<70,"⚠ Fix","OK"))`

**SQL:** `factors.flag` — also a `GENERATED COLUMN`, same threshold (70).

## Level 2 — Sub-Factor Score

**Spreadsheet:** `=AVERAGEIF($B$33:$B$178, subfactor_id, $I$33:$I$178)`

**SQL:** the `subfactor_scores` view — averages every `factors.score` row where `subfactor_id` matches, live.

## Level 1 — Category Score

**Spreadsheet:** `=SUMPRODUCT(sub-factor weights, sub-factor scores)`

**SQL:** the `category_scores` view — weighted sum, normalized by total weight.

## Level 1 — Status

**Spreadsheet:**
```
=IF(Score>=90,"Excellent",
 IF(Score>=70,"Good",
 IF(Score>=50,"Needs Improvement","Poor")))
```

**SQL:** `status` column inside `category_scores`, same thresholds.

## Overall Website Score

**Spreadsheet:** `=SUMPRODUCT(category weights, category scores)`

**SQL:** the `overall_score` view.

---

### Why Generated Columns for Level 3, but Views for Levels 1–2?

A **Generated Column** can only look at *other columns in the same row* — perfect for a factor's own `value`/`good`/`poor`, useless for averaging across many rows.

A **View** re-runs a full query (including `JOIN`/`GROUP BY`/`AVG`) every time you select from it — exactly what's needed once the calculation spans multiple rows or tables, like averaging all factors under one sub-factor.
