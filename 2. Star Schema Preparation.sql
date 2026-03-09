-- ================================
-- 2. STAR SCHEMA CREATION
-- ================================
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
