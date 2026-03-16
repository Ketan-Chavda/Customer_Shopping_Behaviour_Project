CREATE DATABASE shopping_project;
USE shopping_project;

SELECT * FROM customer_behavior LIMIT 10;

-- Revenue by Category & Gender
SELECT 
    category, 
    gender, 
    SUM(`Purchase Amount (USD)`) AS total_sales,
    COUNT(*) AS total_transactions
FROM customer_behavior
GROUP BY category, gender
ORDER BY total_sales DESC;
-- The above code tells who is spending the most and on what.

-- The "Loyalty" Check
SELECT 
    `Subscription Status`, 
    ROUND(AVG(`Purchase Amount (USD)`), 2) AS avg_spent,
    COUNT(*) AS customer_count
FROM customer_behavior
GROUP BY `Subscription Status`;
-- The above code tell Do people with subscriptions actually spend more on average than those without?

-- High-Value Locations
SELECT 
    location, 
    SUM(`Purchase Amount (USD)`) AS state_revenue
FROM customer_behavior
GROUP BY location
ORDER BY state_revenue DESC
LIMIT 5;
-- The above code tell Which states are your gold mines?

-- Q1. Total revenue by gender
SELECT 
    gender, 
    SUM(purchase_amount_usd) AS total_revenue 
FROM customer_behavior 
GROUP BY gender;

-- Q2. Discount users spending more than average
SELECT 
    customer_id, 
    purchase_amount_usd, 
    discount_applied 
FROM customer_behavior 
WHERE discount_applied = 'Yes' 
  AND purchase_amount_usd > (SELECT AVG(purchase_amount_usd) FROM customer_behavior);

-- Q3. Top 5 products with highest average review rating
SELECT 
    item_purchased, 
    AVG(review_rating) AS avg_rating 
FROM customer_behavior 
GROUP BY item_purchased 
ORDER BY avg_rating DESC 
LIMIT 5;

-- Q4. Average Purchase Amounts: Standard vs. Express Shipping
SELECT 
    shipping_type, 
    AVG(purchase_amount_usd) AS avg_purchase 
FROM customer_behavior 
WHERE shipping_type IN ('Standard', 'Express') 
GROUP BY shipping_type;

-- Q5. Subscriber vs. Non-Subscriber spending
SELECT 
    subscription_status, 
    AVG(purchase_amount_usd) AS avg_spend, 
    SUM(purchase_amount_usd) AS total_revenue 
FROM customer_behavior 
GROUP BY subscription_status;

-- Q6. Top 5 products with highest % of discounted purchases
SELECT 
    item_purchased, 
    COUNT(CASE WHEN discount_applied = 'Yes' THEN 1 END) * 100.0 / COUNT(*) AS discount_percentage 
FROM customer_behavior 
GROUP BY item_purchased 
ORDER BY discount_percentage DESC 
LIMIT 5;

-- Q7. Customer Segmentation (New, Returning, Loyal)
SELECT 
    CASE 
        WHEN previous_purchases < 5 THEN 'New'
        WHEN previous_purchases BETWEEN 5 AND 15 THEN 'Returning'
        ELSE 'Loyal'
    END AS customer_segment,
    COUNT(*) AS segment_count
FROM customer_behavior
GROUP BY customer_segment;

-- Q8. Top 3 most purchased products within each category (Window Function)
WITH RankedProducts AS (
    SELECT 
        category, 
        item_purchased, 
        COUNT(*) AS purchase_count,
        DENSE_RANK() OVER(PARTITION BY category ORDER BY COUNT(*) DESC) as rnk
    FROM customer_behavior
    GROUP BY category, item_purchased
)
SELECT category, item_purchased, purchase_count
FROM RankedProducts
WHERE rnk <= 3;

-- Q9. Repeat buyers (>5 purchases) vs. Subscription Likelihood
SELECT 
    CASE WHEN previous_purchases > 5 THEN 'Repeat Buyer' ELSE 'Occasional' END AS buyer_type,
    subscription_status,
    COUNT(*) as count
FROM customer_behavior
GROUP BY buyer_type, subscription_status;

-- Q10. Revenue contribution by Age Group
-- Note: Assuming you didn't create the age_group column in SQL yet
SELECT 
    CASE 
        WHEN age < 25 THEN 'Under 25'
        WHEN age BETWEEN 25 AND 45 THEN '25-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+' 
    END AS age_segment,
    SUM(purchase_amount_usd) AS revenue
FROM customer_behavior
GROUP BY age_segment
ORDER BY revenue DESC;