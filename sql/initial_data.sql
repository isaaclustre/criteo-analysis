-- Initialize Table
CREATE TABLE criteo_raw (
    f0 real, f1 real, f2 real, f3 real, f4 real, f5 real,
    f6 real, f7 real, f8 real, f9 real, f10 real, f11 real,
    treatment smallint,
    conversion smallint,
    visit smallint,
    exposure smallint
);

SELECT setseed(0.1234);

-- create table for analysis, and create the discovery & confirmation halves.
CREATE TABLE criteo_analysis AS
SELECT row_number() OVER () AS id,
       f0, f1, f2, f3, f4, f5,
       f6, f7, f8, f9, f10, f11,
       treatment, exposure,
       visit, conversion,
       (random() < 0.5) AS discovery
FROM criteo_raw;

ALTER TABLE criteo_analysis ADD PRIMARY KEY (id);


