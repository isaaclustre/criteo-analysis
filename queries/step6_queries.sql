SELECT
    zf0, zf1, zf2, zf3, zf4, zf5,
    zf6, zf7, zf8, zf9, zf10, zf11,
    treatment, conversion
FROM standardized_features
WHERE discovery IS TRUE;


SELECT
    zf0, zf1, zf2, zf3, zf4, zf5,
    zf6, zf7, zf8, zf9, zf10, zf11,
    treatment, conversion
FROM standardized_features
WHERE discovery IS FALSE;