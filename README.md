# Zomato Business Insights
## Project Overview

This project demonstrates how to build a **Data Warehouse using SQL** and perform **business analysis on restaurant data**.
The dataset is based on **Zomato Bangalore restaurant data**, and the goal of this project is to transform raw data into a **structured Star Schema model** and extract meaningful insights using advanced SQL queries.

This project showcases key **Data Analyst skills**, including:

* Data Cleaning
* Data Modeling (Star Schema)
* Fact and Dimension Table Design
* SQL Joins
* Window Functions
* CTE (Common Table Expressions)
* Business Insight Generation

---

## Dataset Source

Dataset used in this project:

Zomato Bangalore Restaurants Dataset
Source: Kaggle

https://www.kaggle.com/datasets/himanshupoddar/zomato-bangalore-restaurants

Note: The dataset is not uploaded to this repository because it exceeds GitHub file size limits.

---

## Project Workflow

The project follows a structured **Data Warehouse pipeline**:

1. Data Cleaning
2. Schema Creation
3. Dimension Table Population
4. Fact Table Population
5. Data Validation
6. Business Analysis Queries

---

## Data Warehouse Architecture

This project uses a **Star Schema Data Model**.

Fact Table:

* restaurant_fact

Dimension Tables:

* restaurant_dim
* location_dim
* cuisine_dim
* category_dim

This structure helps in **efficient analytical queries and reporting**.

---

## Database Schema

### Restaurant Dimension

Stores restaurant level information.

Columns:

* restaurant_key
* restaurant_name
* online_order
* book_table

---

### Location Dimension

Stores location details.

Columns:

* location_key
* location_name
* city

---

### Cuisine Dimension

Stores cuisine categories.

Columns:

* cuisine_key
* cuisine_type

---

### Category Dimension

Stores restaurant category types.

Columns:

* category_key
* restaurant_type

---

### Fact Table

Stores transactional analytical data.

Columns:

* fact_key
* restaurant_key
* location_key
* cuisine_key
* category_key
* rating
* votes
* approx_cost

---

## SQL Skills Demonstrated

This project demonstrates the following SQL concepts:

* Data Cleaning using ALTER TABLE
* Star Schema Design
* Fact & Dimension Table Modeling
* SQL Joins
* Aggregations (SUM, AVG, COUNT)
* CASE Statements
* Window Functions
* Ranking Functions
* CTE (Common Table Expressions)

Window functions used:

* RANK()
* DENSE_RANK()
* ROW_NUMBER()
* NTILE()
* SUM() OVER()

---

## Business Analysis Queries

The project includes **20 analytical SQL queries** to extract insights from the dataset.

Example insights include:

* Top restaurants by rating
* Most popular cuisines
* Restaurant rankings by location
* Average cost by location
* Most expensive restaurants
* Restaurant vote distribution
* Cuisine popularity based on votes
* Rating category analysis
* Location-wise restaurant performance
* Top cuisine in each location

These queries simulate **real-world Data Analyst interview questions** used by companies like Swiggy, Zomato, Amazon, and Flipkart.

---

## Project Structure

Repository structure:

01_data_cleaning.sql
02_schema_creation.sql
03_dimension_inserts.sql
04_fact_insert.sql
05_validation.sql
06_business_analysis.sql
README.md

---

## Example Analytical Query

Example: Top 3 Restaurants in Each Location

```sql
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
```

---

## Key Insights Generated

Some of the business insights extracted from this dataset include:

* Locations with the highest number of restaurants
* Cuisines with the best average ratings
* Restaurants with the highest votes
* Cost distribution of restaurants
* Location-wise restaurant ranking
* Popular cuisines based on customer votes

These insights can help **food delivery platforms and restaurant owners** understand customer behavior and optimize their business strategy.

---

## Tools Used

SQL Database: MySQL
Query Tool: MySQL Workbench
Version Control: Git
Repository Hosting: GitHub

---

## Learning Outcomes

Through this project, the following skills were developed:

* SQL Data Cleaning
* Data Warehouse Modeling
* Star Schema Implementation
* Analytical Query Writing
* Business Insight Extraction
* GitHub Project Management

---

## Author

Alwin Santhosh J

Aspiring Data Analyst focused on SQL, Data Analytics, and Business Intelligence.

GitHub:
https://github.com/AlwinSanthosh03

---

## Future Improvements

Possible improvements to this project include:

* Building a Power BI dashboard
* Creating interactive visualizations
* Adding more advanced SQL analytics
* Implementing ETL pipelines
* Performing deeper customer behavior analysis

---

## Conclusion

This project demonstrates how raw restaurant data can be transformed into a **structured data warehouse** and analyzed using **advanced SQL techniques** to generate meaningful business insights.

It reflects practical **Data Analyst and Data Engineering skills** that are used in real-world analytics projects.
