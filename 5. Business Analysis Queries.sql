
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