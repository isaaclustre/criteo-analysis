-- Lift proportion test data
SELECT treatment,
       COUNT(*) AS n,
       SUM(conversion) AS n_conversions,
       SUM(conversion)::numeric / COUNT(*) AS conversion_rate,
       SUM(visit) AS n_visits,
       SUM(visit)::numeric / COUNT(*) AS visit_rate
FROM criteo_analysis
GROUP BY treatment
ORDER BY treatment;