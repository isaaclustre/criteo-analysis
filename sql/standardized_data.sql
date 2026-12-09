-- View of the standardized features.
CREATE MATERIALIZED VIEW standardized_features AS
WITH aggregates AS (
    SELECT
        AVG(f0) AS avg_f0, stddev(f0) AS std_f0,
        AVG(f1) AS avg_f1, stddev(f1) AS std_f1,
        AVG(f2) AS avg_f2, stddev(f2) AS std_f2,
        AVG(f3) AS avg_f3, stddev(f3) AS std_f3,
        AVG(f4) AS avg_f4, stddev(f4) AS std_f4,
        AVG(f5) AS avg_f5, stddev(f5) AS std_f5,
        AVG(f6) AS avg_f6, stddev(f6) AS std_f6,
        AVG(f7) AS avg_f7, stddev(f7) AS std_f7,
        AVG(f8) AS avg_f8, stddev(f8) AS std_f8,
        AVG(f9) AS avg_f9, stddev(f9) AS std_f9,
        AVG(f10) AS avg_f10, stddev(f10) AS std_f10,
        AVG(f11) AS avg_f11, stddev(f11) AS std_f11
    FROM criteo_analysis
)
SELECT c.id,
       (c.f0 - a.avg_f0) / NULLIF(a.std_f0, 0) AS zf0,
       (c.f1 - a.avg_f1) / NULLIF(a.std_f1, 0) AS zf1,
       (c.f2 - a.avg_f2) / NULLIF(a.std_f2, 0) AS zf2,
       (c.f3 - a.avg_f3) / NULLIF(a.std_f3, 0) AS zf3,
       (c.f4 - a.avg_f4) / NULLIF(a.std_f4, 0) AS zf4,
       (c.f5 - a.avg_f5) / NULLIF(a.std_f5, 0) AS zf5,
       (c.f6 - a.avg_f6) / NULLIF(a.std_f6, 0) AS zf6,
       (c.f7 - a.avg_f7) / NULLIF(a.std_f7, 0) AS zf7,
       (c.f8 - a.avg_f8) / NULLIF(a.std_f8, 0) AS zf8,
       (c.f9 - a.avg_f9) / NULLIF(a.std_f9, 0) AS zf9,
       (c.f10 - a.avg_f10) / NULLIF(a.std_f10, 0) AS zf10,
       (c.f11 - a.avg_f11) / NULLIF(a.std_f11, 0) AS zf11,
       c.treatment, c.exposure, c.visit, c.conversion, c.discovery
FROM criteo_analysis AS c
CROSS JOIN aggregates as a;


-- Average and Standard Deviations of the standardized features.
CREATE TABLE step1_group_stats AS
SELECT treatment,
       COUNT(*) as n,
       AVG(zf0) AS avg_zf0, STDDEV(zf0) AS std_zf0,
       AVG(zf1) AS avg_zf1, STDDEV(zf1) AS std_zf1,
       AVG(zf2) AS avg_zf2, STDDEV(zf2) AS std_zf2,
       AVG(zf3) AS avg_zf3, STDDEV(zf3) AS std_zf3,
       AVG(zf4) AS avg_zf4, STDDEV(zf4) AS std_zf4,
       AVG(zf5) AS avg_zf5, STDDEV(zf5) AS std_zf5,
       AVG(zf6) AS avg_zf6, STDDEV(zf6) AS std_zf6,
       AVG(zf7) AS avg_zf7, STDDEV(zf7) AS std_zf7,
       AVG(zf8) AS avg_zf8, STDDEV(zf8) AS std_zf8,
       AVG(zf9) AS avg_zf9, STDDEV(zf9) AS std_zf9,
       AVG(zf10) AS avg_zf10, STDDEV(zf10) AS std_zf10,
       AVG(zf11) AS avg_zf11, STDDEV(zf11) AS std_zf11
FROM standardized_features
GROUP BY treatment
ORDER BY treatment;

