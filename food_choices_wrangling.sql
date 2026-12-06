-- PostgreSQL portfolio demo using fictional survey responses.
BEGIN;

-- Reset only this demo's temporary tables so the script can be rerun.
DROP TABLE IF EXISTS pg_temp.food_choices_portfolio_clean;
DROP TABLE IF EXISTS pg_temp.food_choices_portfolio_raw;

CREATE TEMP TABLE food_choices_portfolio_raw (
    response_id integer PRIMARY KEY,
    gpa text,
    weight text,
    favorite_cuisine text
);

INSERT INTO food_choices_portfolio_raw VALUES
    (1, '3.42', '152 lbs', 'Italian Food '),
    (2, 'N/A', '176', ' ITALIAN'),
    (3, 'withheld', 'not reported', 'Italian'),
    (4, '2.85', '139', 'Italian / Greek'),
    (5, '3.96', 'about 180', 'Greek'),
    (6, NULL, '165', 'Mexican'),
    (7, '3.17', '148', 'Italian food'),
    (8, '3.61', '171', 'Japanese');

CREATE TEMP TABLE food_choices_portfolio_clean AS
SELECT * FROM food_choices_portfolio_raw;

-- Profile the source and preview the rules by response ID.
SELECT
    response_id,
    gpa,
    quote_nullable(weight) AS raw_weight,
    quote_nullable(favorite_cuisine) AS raw_cuisine
FROM food_choices_portfolio_raw
WHERE gpa IS NULL
   OR LOWER(TRIM(gpa)) IN ('n/a', 'withheld')
   OR TRIM(weight) ~* '^[0-9]+[[:space:]]+lbs$'
   OR LOWER(TRIM(favorite_cuisine)) IN ('italian', 'italian food')
ORDER BY response_id;

-- Treat explicit GPA placeholders as missing and convert valid text to numeric.
UPDATE food_choices_portfolio_clean
SET gpa = NULL
WHERE LOWER(TRIM(gpa)) IN ('n/a', 'withheld');

ALTER TABLE food_choices_portfolio_clean
ALTER COLUMN gpa TYPE numeric USING TRIM(gpa)::numeric;

-- Remove the redundant unit suffix from definite weights in pounds.
UPDATE food_choices_portfolio_clean
SET weight = REGEXP_REPLACE(TRIM(weight), '[[:space:]]+lbs$', '', 'i')
WHERE TRIM(weight) ~* '^[0-9]+[[:space:]]+lbs$';

-- Standardize one cuisine category using exact normalized matches.
UPDATE food_choices_portfolio_clean
SET favorite_cuisine = 'italian'
WHERE LOWER(TRIM(favorite_cuisine)) IN ('italian', 'italian food')
  AND favorite_cuisine <> 'italian';

COMMIT;

-- Compare modified rows using NULL-safe comparisons.
SELECT
    raw.response_id,
    raw.gpa AS gpa_before,
    clean.gpa AS gpa_after,
    raw.weight AS weight_before,
    clean.weight AS weight_after,
    raw.favorite_cuisine AS cuisine_before,
    clean.favorite_cuisine AS cuisine_after
FROM food_choices_portfolio_raw AS raw
JOIN food_choices_portfolio_clean AS clean USING (response_id)
WHERE raw.gpa IS DISTINCT FROM clean.gpa::text
   OR raw.weight IS DISTINCT FROM clean.weight
   OR raw.favorite_cuisine IS DISTINCT FROM clean.favorite_cuisine
ORDER BY raw.response_id;

-- Check row counts, missing GPAs, the numeric average, and the canonical label.
SELECT
    (SELECT COUNT(*) FROM food_choices_portfolio_raw) AS source_rows,
    COUNT(*) AS cleaned_rows,
    COUNT(*) FILTER (WHERE gpa IS NULL) AS missing_gpas,
    ROUND(AVG(gpa), 2) AS mean_gpa,
    COUNT(*) FILTER (WHERE favorite_cuisine = 'italian') AS italian_responses
FROM food_choices_portfolio_clean;
