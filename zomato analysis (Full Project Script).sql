select* from zomato_analysis.zomato_table;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `approx_cost(for two people)` TO approx_cost;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `listed_in(type)` TO listed_in_type;

ALTER TABLE zomato_analysis.zomato_table
RENAME COLUMN `listed_in(city)` TO listed_in_city;

-- Star Schema Creation
-- Dimension Table creation

CREATE TABLE restaurant_dim (
    restaurant_key INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_name VARCHAR(255),
    online_order VARCHAR(10),
    book_table VARCHAR(10)
);
-- Location Dimension
CREATE TABLE location_dim (
    location_key INT PRIMARY KEY AUTO_INCREMENT,
    location_name VARCHAR(100),
    city VARCHAR(100)
);
-- Cuisine Dimension
CREATE TABLE cuisine_dim (
    cuisine_key INT PRIMARY KEY AUTO_INCREMENT,
    cuisine_type VARCHAR(255)
);
-- Category Dimension
CREATE TABLE category_dim (
    category_key INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_type VARCHAR(100)
);
-- Fact Table
CREATE TABLE restaurant_fact (
    fact_key INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_key INT,
    location_key INT,
    cuisine_key INT,
    category_key INT,
    rating DECIMAL(2,1),
    votes INT,
    approx_cost INT,

    FOREIGN KEY (restaurant_key) REFERENCES restaurant_dim(restaurant_key),
    FOREIGN KEY (location_key) REFERENCES location_dim(location_key),
    FOREIGN KEY (cuisine_key) REFERENCES cuisine_dim(cuisine_key),
    FOREIGN KEY (category_key) REFERENCES category_dim(category_key)
);

-- ================================
-- Insert Restaurant Dimension
-- ================================
INSERT INTO restaurant_dim (restaurant_name, online_order, book_table)
SELECT DISTINCT name, online_order, book_table
FROM zomato_analysis.zomato_table;

-- ================================
-- Insert Location Dimension
-- ================================
INSERT INTO location_dim (location_name, city)
SELECT DISTINCT location, 'Bangalore'
FROM zomato_analysis.zomato_table;

-- ================================
-- Insert Cuisine Dimension
-- ================================
INSERT INTO cuisine_dim (cuisine_type)
SELECT DISTINCT cuisines
FROM zomato_analysis.zomato_table;

-- ================================
-- Insert Category Dimension
-- ================================
INSERT INTO category_dim (restaurant_type)
SELECT DISTINCT `listed_in(type)`
FROM zomato_analysis.zomato_table;

-- ================================
-- Insert Fact Table
-- ================================
INSERT INTO restaurant_fact
(restaurant_key, location_key, cuisine_key, category_key, rating, votes, approx_cost)

SELECT 
r.restaurant_key,
l.location_key,
c.cuisine_key,
cat.category_key,
z.rate,
z.votes,
z.approx_cost

FROM zomato_analysis.zomato_table z

JOIN restaurant_dim r
ON z.name = r.restaurant_name

JOIN location_dim l
ON z.location = l.location_name

JOIN cuisine_dim c
ON z.cuisines = c.cuisine_type

JOIN category_dim cat
ON z.listed_in_type = cat.restaurant_type;
-- ================================
-- 6️⃣ Check Data
-- ================================
SELECT * FROM restaurant_dim LIMIT 10;
SELECT * FROM location_dim;
SELECT * FROM cuisine_dim LIMIT 10;
SELECT * FROM category_dim LIMIT 10;
SELECT * FROM restaurant_fact LIMIT 10;

-- 1. Top 3 restaurants in each location (RANK)
SELECT *
FROM (
SELECT l.location_name,
       r.restaurant_name,
       f.rating,
       RANK() OVER(PARTITION BY l.location_name ORDER BY f.rating DESC) AS rnk
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
JOIN location_dim l ON f.location_key = l.location_key
) t
WHERE rnk <= 3;


-- 2. Ranking restaurants using DENSE_RANK
SELECT r.restaurant_name,
       f.rating,
       DENSE_RANK() OVER(ORDER BY f.rating DESC) AS ranking
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key;


-- 3. Restaurants with rating above overall average
SELECT r.restaurant_name, f.rating
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
WHERE f.rating > (SELECT AVG(rating) FROM restaurant_fact);


-- 4. Highest rated cuisine
SELECT c.cuisine_type, AVG(f.rating) AS avg_rating
FROM restaurant_fact f
JOIN cuisine_dim c ON f.cuisine_key = c.cuisine_key
GROUP BY c.cuisine_type
ORDER BY avg_rating DESC
LIMIT 1;


-- 5. Location with most restaurants
SELECT l.location_name, COUNT(*) AS restaurant_count
FROM restaurant_fact f
JOIN location_dim l ON f.location_key = l.location_key
GROUP BY l.location_name
ORDER BY restaurant_count DESC;


-- 6. Cost category using CASE
SELECT r.restaurant_name,
       f.approx_cost,
       CASE
           WHEN f.approx_cost < 500 THEN 'Low Cost'
           WHEN f.approx_cost BETWEEN 500 AND 1000 THEN 'Medium Cost'
           ELSE 'High Cost'
       END AS cost_category
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key;


-- 7. Restaurant count per cost category
SELECT 
CASE
    WHEN approx_cost < 500 THEN 'Low Cost'
    WHEN approx_cost BETWEEN 500 AND 1000 THEN 'Medium Cost'
    ELSE 'High Cost'
END AS cost_category,
COUNT(*) AS total_restaurants
FROM restaurant_fact
GROUP BY cost_category;


-- 8. Top 5 restaurants by votes
SELECT r.restaurant_name, f.votes
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
ORDER BY f.votes DESC
LIMIT 5;


-- 9. Highest rated restaurant per cuisine
SELECT *
FROM (
SELECT c.cuisine_type,
       r.restaurant_name,
       f.rating,
       ROW_NUMBER() OVER(PARTITION BY c.cuisine_type ORDER BY f.rating DESC) AS rn
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
JOIN cuisine_dim c ON f.cuisine_key = c.cuisine_key
) t
WHERE rn = 1;


-- 10. Average cost per location
SELECT l.location_name, AVG(f.approx_cost) AS avg_cost
FROM restaurant_fact f
JOIN location_dim l ON f.location_key = l.location_key
GROUP BY l.location_name
ORDER BY avg_cost DESC;


-- 11. CTE for highest average rated cuisine
WITH cuisine_avg AS (
SELECT c.cuisine_type, AVG(f.rating) AS avg_rating
FROM restaurant_fact f
JOIN cuisine_dim c ON f.cuisine_key = c.cuisine_key
GROUP BY c.cuisine_type
)
SELECT *
FROM cuisine_avg
ORDER BY avg_rating DESC
LIMIT 1;


-- 12. Rating difference from overall average
SELECT r.restaurant_name,
       f.rating,
       f.rating - AVG(f.rating) OVER() AS rating_difference
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key;


-- 13. Cumulative votes by location
SELECT l.location_name,
       r.restaurant_name,
       f.votes,
       SUM(f.votes) OVER(PARTITION BY l.location_key ORDER BY f.votes DESC) AS cumulative_votes
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
JOIN location_dim l ON f.location_key = l.location_key;


-- 14. Rating category using CASE
SELECT r.restaurant_name,
       f.rating,
       CASE
           WHEN f.rating >= 4.5 THEN 'Excellent'
           WHEN f.rating >= 4.0 THEN 'Good'
           WHEN f.rating >= 3.5 THEN 'Average'
           ELSE 'Poor'
       END AS rating_category
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key;


-- 15. Rating distribution per location
SELECT l.location_name,
       CASE
           WHEN f.rating >= 4.5 THEN 'Excellent'
           WHEN f.rating >= 4.0 THEN 'Good'
           ELSE 'Others'
       END AS rating_category,
       COUNT(*) AS total
FROM restaurant_fact f
JOIN location_dim l ON f.location_key = l.location_key
GROUP BY l.location_name, rating_category;


-- 16. Most expensive restaurant per location
SELECT *
FROM (
SELECT l.location_name,
       r.restaurant_name,
       f.approx_cost,
       RANK() OVER(PARTITION BY l.location_name ORDER BY f.approx_cost DESC) AS rnk
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key
JOIN location_dim l ON f.location_key = l.location_key
) t
WHERE rnk = 1;


-- 17. Most popular cuisine based on votes
SELECT c.cuisine_type, SUM(f.votes) AS total_votes
FROM restaurant_fact f
JOIN cuisine_dim c ON f.cuisine_key = c.cuisine_key
GROUP BY c.cuisine_type
ORDER BY total_votes DESC;


-- 18. Ranking locations by average rating
SELECT l.location_name,
       AVG(f.rating) AS avg_rating,
       RANK() OVER(ORDER BY AVG(f.rating) DESC) AS location_rank
FROM restaurant_fact f
JOIN location_dim l ON f.location_key = l.location_key
GROUP BY l.location_name;


-- 19. Restaurant vote percentile using NTILE
SELECT r.restaurant_name,
       f.votes,
       NTILE(4) OVER(ORDER BY f.votes DESC) AS vote_percentile
FROM restaurant_fact f
JOIN restaurant_dim r ON f.restaurant_key = r.restaurant_key;


-- 20. Top rated cuisine in each location (CTE)
WITH cuisine_rating AS (
SELECT l.location_name,
       c.cuisine_type,
       AVG(f.rating) AS avg_rating
FROM restaurant_fact f
JOIN location_dim l ON f.location_key = l.location_key
JOIN cuisine_dim c ON f.cuisine_key = c.cuisine_key
GROUP BY l.location_name, c.cuisine_type
)
SELECT *
FROM (
SELECT *,
RANK() OVER(PARTITION BY location_name ORDER BY avg_rating DESC) AS rnk
FROM cuisine_rating
) t
WHERE rnk = 1;