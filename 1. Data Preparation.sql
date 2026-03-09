-- ================================
-- 1. DATA CLEANING
-- ================================

SELECT * FROM zomato_analysis.zomato_table;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `approx_cost(for two people)` TO approx_cost;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `listed_in(type)` TO listed_in_type;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `listed_in(city)` TO listed_in_city;