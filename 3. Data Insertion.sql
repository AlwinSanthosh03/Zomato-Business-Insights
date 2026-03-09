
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
