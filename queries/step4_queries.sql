-- # of people who were exposed given they were treated.
SELECT SUM(exposure) AS n_exposed
FROM criteo_analysis
WHERE treatment = 1;

-- Naive Compairson Data
SELECT treatment,
       exposure,
       COUNT(*) AS n,
       SUM(conversion) AS n_conv
FROM criteo_analysis
GROUP BY treatment, exposure
ORDER BY exposure, treatment;
