-- Make sure that the binary columns only contain 1s and 0s. (returns nothing)
SELECT * FROM criteo_raw
WHERE treatment NOT IN (0, 1) OR
      exposure NOT IN (0, 1) OR
      visit NOT IN (0, 1) OR
      conversion NOT IN (0, 1);

-- Make sure that if conversion = 1, then visit = 1. (returns 0)
SELECT COUNT(*) AS conversion_without_visit
FROM criteo_raw
WHERE conversion = 1 and visit = 0;

-- Make sure there are no null values. (returns 0)
SELECT COUNT(*) FROM criteo_raw
WHERE f1 IS NULL OR f2 IS NULL OR f3 IS NULL OR
      f4 IS NULL OR f5 IS NULL OR f6 IS NULL OR
      f7 IS NULL OR f8 IS NULL OR f9 IS NULL OR
      f10 IS NULL OR f11 IS NULL OR f0 IS NULL OR
      conversion IS NULL OR exposure IS NULL OR
      treatment IS NULL OR visit IS NULL;