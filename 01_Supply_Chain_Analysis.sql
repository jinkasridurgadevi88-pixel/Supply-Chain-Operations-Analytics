SHOW DATABASES;
CREATE DATABASE supply_chain_analytics;

SELECT DATABASE();

USE supply_chain_analytics;
SHOW TABLES;


DESCRIBE supply_chain_data_new;
ALTER TABLE supply_chain_data_new
MODIFY COLUMN `Sales per customer` DOUBLE;
DESCRIBE supply_chain_data_new;
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Supply_Chain_Cleaned.csv'
INTO TABLE supply_chain_data_new
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM supply_chain_data_new;

SELECT * FROM supply_chain_data_new
LIMIT 10;
-- 1. Overall Supply Chain Summary
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    COUNT(DISTINCT `Order Item Id`) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(AVG(Sales), 2) AS Average_Sales
FROM supply_chain_data_new;

-- 2. Order Status Distribution

SELECT
    `Order Status`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders
FROM supply_chain_data_new
GROUP BY `Order Status`
ORDER BY Total_Orders DESC;

-- 3. Sales Performance by Market

SELECT
    Market,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY Market
ORDER BY Total_Sales DESC;

-- 4. Sales Performance by Product Category

SELECT
    `Category Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    SUM(`Order Item Quantity`) AS Total_Quantity_Sold
FROM supply_chain_data_new
GROUP BY `Category Name`
ORDER BY Total_Sales DESC
LIMIT 10;

-- 5. Delivery Status Analysis

SELECT
    `Delivery Status`,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM supply_chain_data_new), 2
    ) AS Percentage
FROM supply_chain_data_new
GROUP BY `Delivery Status`
ORDER BY Total_Records DESC;

-- 6. Shipping Mode Performance Analysis

SELECT
    `Shipping Mode`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    SUM(`Order Item Quantity`) AS Total_Quantity,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(AVG(`Days for shipping (real)`), 2) AS Avg_Actual_Shipping_Days,
    ROUND(AVG(`Days for shipment (scheduled)`), 2) AS Avg_Scheduled_Shipping_Days
FROM supply_chain_data_new
GROUP BY `Shipping Mode`;

-- 7. Customer Segment Performance Analysis

SELECT
    `Customer Segment`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(AVG(Sales), 2) AS Average_Sales
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Total_Sales DESC;


-- 8. Regional Sales Performance Analysis

SELECT
    `Order Region`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Order Region`
ORDER BY Total_Sales DESC;

DESCRIBE supply_chain_data_new;

-- 9. Monthly Sales Trend Analysis

SELECT
    `Order Year`,
    `Order Month`,
    `Order Month Name`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY
    `Order Year`,
    `Order Month`,
    `Order Month Name`
ORDER BY
    `Order Year`,
    `Order Month`;
    
-- 10. Yearly Sales Performance Analysis

SELECT
    `Order Year`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(AVG(Sales), 2) AS Average_Sales
FROM supply_chain_data_new
GROUP BY `Order Year`
ORDER BY `Order Year`;

-- 11. Top 10 Product Performance Analysis

SELECT
    `Product Name`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    SUM(`Order Item Quantity`) AS Total_Quantity_Sold,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Product Name`
ORDER BY Total_Sales DESC
LIMIT 10;

-- 12. Top 10 Most Profitable Products

SELECT
    `Product Name`,
    SUM(`Order Item Quantity`) AS Total_Quantity_Sold,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Product Name`
ORDER BY Total_Profit DESC
LIMIT 10;

-- 13. Monthly Order Volume Analysis

SELECT
    `Order Month Name`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Order Month`, `Order Month Name`
ORDER BY `Order Month`;

-- 14. Delivery Delay Analysis by Shipping Mode

SELECT
    `Shipping Mode`,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN `Days for shipping (real)` >
                 `Days for shipment (scheduled)`
            THEN 1
            ELSE 0
        END
    ) AS Delayed_Records,
    ROUND(
        SUM(
            CASE
                WHEN `Days for shipping (real)` >
                     `Days for shipment (scheduled)`
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Delay_Percentage
FROM supply_chain_data_new
GROUP BY `Shipping Mode`
ORDER BY Delay_Percentage DESC;

-- 15. Late Delivery Analysis by Market

SELECT
    Market,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN `Delivery Status` = 'Late delivery'
            THEN 1
            ELSE 0
        END
    ) AS Late_Delivery_Records,
    ROUND(
        SUM(
            CASE
                WHEN `Delivery Status` = 'Late delivery'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM supply_chain_data_new
GROUP BY Market
ORDER BY Late_Delivery_Percentage DESC;

-- 16. Profit Margin Analysis by Market

SELECT
    Market,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(
        SUM(`Order Profit Per Order`) * 100.0 / SUM(Sales), 2
    ) AS Profit_Margin_Percentage
FROM supply_chain_data_new
GROUP BY Market
ORDER BY Profit_Margin_Percentage DESC;

-- 17. Order Status Analysis by Customer Segment

SELECT
    `Customer Segment`,
    `Order Status`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders
FROM supply_chain_data_new
GROUP BY
    `Customer Segment`,
    `Order Status`
ORDER BY
    `Customer Segment`,
    Total_Orders DESC;
    
-- 18. Average Delivery Time by Market

SELECT
    Market,
    ROUND(AVG(`Days for shipping (real)`), 2)
        AS Avg_Actual_Shipping_Days,
    ROUND(AVG(`Days for shipment (scheduled)`), 2)
        AS Avg_Scheduled_Shipping_Days,
    ROUND(
        AVG(`Days for shipping (real)`) -
        AVG(`Days for shipment (scheduled)`), 2
    ) AS Average_Delay_Days
FROM supply_chain_data_new
GROUP BY Market
ORDER BY Average_Delay_Days DESC;

-- 19. Sales Performance by Department

SELECT
    `Department Name`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Department Name`
ORDER BY Total_Sales DESC;

-- 20. Order Quantity Analysis by Customer Segment

SELECT
    `Customer Segment`,
    SUM(`Order Item Quantity`) AS Total_Quantity_Sold,
    ROUND(AVG(`Order Item Quantity`), 2) AS Avg_Item_Quantity,
    COUNT(DISTINCT `Order Id`) AS Total_Orders
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Total_Quantity_Sold DESC;

-- 21. Order Cancellation Analysis by Customer Segment

SELECT
    `Customer Segment`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    COUNT(DISTINCT
        CASE
            WHEN `Order Status` = 'CANCELED'
            THEN `Order Id`
        END
    ) AS Cancelled_Orders,
    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN `Order Status` = 'CANCELED'
                THEN `Order Id`
            END
        ) * 100.0 /
        COUNT(DISTINCT `Order Id`), 2
    ) AS Cancellation_Percentage
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Cancellation_Percentage DESC;

-- 22. Profitability Analysis by Customer Segment

SELECT
    `Customer Segment`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(
        SUM(`Order Profit Per Order`) * 100.0 / SUM(Sales), 2
    ) AS Profit_Margin_Percentage
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Profit_Margin_Percentage DESC;

-- 23. Monthly Delivery Status Analysis

SELECT
    `Order Month Name`,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN `Delivery Status` = 'Late delivery'
            THEN 1
            ELSE 0
        END
    ) AS Late_Delivery_Records,
    ROUND(
        SUM(
            CASE
                WHEN `Delivery Status` = 'Late delivery'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM supply_chain_data_new
GROUP BY `Order Month`, `Order Month Name`
ORDER BY `Order Month`;

-- 24. Order Status Analysis by Shipping Mode

SELECT
    `Shipping Mode`,
    `Order Status`,
    COUNT(*) AS Total_Records
FROM supply_chain_data_new
GROUP BY
    `Shipping Mode`,
    `Order Status`
ORDER BY
    `Shipping Mode`,
    Total_Records DESC;
    
-- 25. Order Cancellation Analysis by Shipping Mode

SELECT
    `Shipping Mode`,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN `Order Status` = 'CANCELED'
            THEN 1
            ELSE 0
        END
    ) AS Canceled_Records,
    ROUND(
        SUM(
            CASE
                WHEN `Order Status` = 'CANCELED'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Percentage
FROM supply_chain_data_new
GROUP BY `Shipping Mode`
ORDER BY Cancellation_Percentage DESC;

-- 26. Average Order Value by Customer Segment

SELECT
    `Customer Segment`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(
        SUM(Sales) / COUNT(DISTINCT `Order Id`), 2
    ) AS Average_Order_Value
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Average_Order_Value DESC;

-- 27. Average Discount Analysis by Customer Segment

SELECT
    `Customer Segment`,
    ROUND(AVG(`Order Item Discount`), 2) AS Average_Discount,
    ROUND(AVG(`Order Item Discount Rate`) * 100, 2)
        AS Average_Discount_Rate_Percentage,
    ROUND(SUM(`Order Item Discount`), 2) AS Total_Discount
FROM supply_chain_data_new
GROUP BY `Customer Segment`
ORDER BY Average_Discount DESC;

-- 29. Average Order Quantity by Shipping Mode

SELECT
    `Shipping Mode`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    SUM(`Order Item Quantity`) AS Total_Quantity,
    ROUND(AVG(`Order Item Quantity`), 2) AS Average_Quantity_Per_Record
FROM supply_chain_data_new
GROUP BY `Shipping Mode`
ORDER BY Average_Quantity_Per_Record DESC;

-- 30. Order Quantity Distribution

SELECT
    `Order Item Quantity`,
    COUNT(*) AS Total_Records,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM supply_chain_data_new),
        2
    ) AS Percentage
FROM supply_chain_data_new
GROUP BY `Order Item Quantity`
ORDER BY `Order Item Quantity`;

-- 31. Yearly Sales Performance by Customer Segment

SELECT
    `Order Year`,
    `Customer Segment`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Order Year`, `Customer Segment`
ORDER BY `Order Year`, Total_Sales DESC;

-- 32. Profit Margin Analysis by Product Category

SELECT
    `Category Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(
        SUM(`Order Profit Per Order`) * 100.0 / SUM(Sales), 2
    ) AS Profit_Margin_Percentage
FROM supply_chain_data_new
GROUP BY `Category Name`
ORDER BY Profit_Margin_Percentage DESC;

-- 33. Top 10 Products by Order Quantity

SELECT
    `Product Name`,
    SUM(`Order Item Quantity`) AS Total_Quantity_Sold,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales
FROM supply_chain_data_new
GROUP BY `Product Name`
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- 34. Order Status Percentage Distribution

SELECT
    `Order Status`,
    COUNT(*) AS Total_Records,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM supply_chain_data_new), 2
    ) AS Percentage
FROM supply_chain_data_new
GROUP BY `Order Status`
ORDER BY Percentage DESC;

-- 35. Monthly Profit Trend

SELECT
    `Order Year`,
    `Order Month`,
    `Order Month Name`,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY
    `Order Year`,
    `Order Month`,
    `Order Month Name`
ORDER BY
    `Order Year`,
    `Order Month`;
    
-- 36. Top 10 Countries by Sales

SELECT
    `Order Country`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Order Country`
ORDER BY Total_Sales DESC
LIMIT 10;

-- 37. Profit Margin Analysis by Country

SELECT
    `Order Country`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit,
    ROUND(
        SUM(`Order Profit Per Order`) * 100.0 / SUM(Sales), 2
    ) AS Profit_Margin_Percentage
FROM supply_chain_data_new
GROUP BY `Order Country`
HAVING SUM(Sales) > 0
ORDER BY Profit_Margin_Percentage DESC
LIMIT 10;

-- 38. Sales Performance by Order State

SELECT
    `Order State`,
    COUNT(DISTINCT `Order Id`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(`Order Profit Per Order`), 2) AS Total_Profit
FROM supply_chain_data_new
GROUP BY `Order State`
ORDER BY Total_Sales DESC
LIMIT 10;

