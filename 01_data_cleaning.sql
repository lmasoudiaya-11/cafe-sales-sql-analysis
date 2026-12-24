
SELECT * 
FROM dirty_cafe_sales;

CREATE TABLE dirty_cafe_sales1
LIKE dirty_cafe_sales ;

INSERT INTO dirty_cafe_sales1
SELECT *
FROM dirty_cafe_sales;

SELECT *
FROM dirty_cafe_sales1;

WITH find_duplicates AS
(SELECT * , 
ROW_NUMBER() OVER  (PARTITION BY `Transaction ID` , Item , Quantity , `Price Per Unit` , `Total Spent` , `Payment Method` , Location , `Transaction Date` ) AS `row_number`
FROM dirty_cafe_sales1)
SELECT *
FROM find_duplicates 
WHERE `row_number` > 1;

SELECT DISTINCT Item 
FROM dirty_cafe_sales1;

UPDATE dirty_cafe_sales1
SET Item = NULL
WHERE Item = '' OR Item = 'UNKNOWN' OR Item = 'ERROR';

SELECT DISTINCT `Payment Method`
FROM dirty_cafe_sales1;

UPDATE dirty_cafe_sales1
SET `Payment Method` = NULL
WHERE `Payment Method` = '' OR `Payment Method` = 'UNKNOWN' OR `Payment Method` = 'ERROR';

SELECT DISTINCT Location
FROM dirty_cafe_sales1;

UPDATE dirty_cafe_sales1
SET Location = NULL
WHERE Location = '' OR Location = 'UNKNOWN' OR Location = 'ERROR';

SELECT DISTINCT Quantity
FROM dirty_cafe_sales1;

SELECT DISTINCT `Price Per Unit`
FROM dirty_cafe_sales1;

SELECT DISTINCT `Total Spent`
FROM dirty_cafe_sales1
ORDER BY 1 ;

UPDATE dirty_cafe_sales1
SET `Total Spent` = NULL
WHERE `Total Spent` = '' OR `Total Spent` = 'UNKNOWN' OR `Total Spent` = 'ERROR';

SELECT DISTINCT `Transaction Date`
FROM dirty_cafe_sales1
ORDER BY 1 ;

UPDATE dirty_cafe_sales1
SET `Transaction Date` = NULL
WHERE `Transaction Date` = '' OR `Transaction Date` = 'UNKNOWN' OR `Transaction Date` = 'ERROR';

SELECT *
FROM dirty_cafe_sales1
WHERE  `Total Spent` IS NULL;

UPDATE dirty_cafe_sales1
SET `Total Spent` = Quantity * `Price Per Unit`
WHERE `Total Spent` IS NULL;

SELECT *
FROM dirty_cafe_sales1;

SELECT Item , `Price Per Unit`
FROM dirty_cafe_sales1
GROUP BY Item , `Price Per Unit`
ORDER BY 2 ;

UPDATE dirty_cafe_sales1 T1
JOIN dirty_cafe_sales1 T2
ON T1.`Price Per Unit` = T2.`Price Per Unit`
SET T1.Item = T2.Item
WHERE T2.`Price Per Unit` = 1 AND (T1.Item IS NULL AND T2.Item IS NOT NULL);

UPDATE dirty_cafe_sales1 T1
JOIN dirty_cafe_sales1 T2
ON T1.`Price Per Unit` = T2.`Price Per Unit`
SET T1.Item = T2.Item
WHERE T2.`Price Per Unit` = 1.5 AND (T1.Item IS NULL AND T2.Item IS NOT NULL);

UPDATE dirty_cafe_sales1 T1
JOIN dirty_cafe_sales1 T2
ON T1.`Price Per Unit` = T2.`Price Per Unit`
SET T1.Item = T2.Item
WHERE T2.`Price Per Unit` = 2 AND (T1.Item IS NULL AND T2.Item IS NOT NULL);

UPDATE dirty_cafe_sales1 T1
JOIN dirty_cafe_sales1 T2
ON T1.`Price Per Unit` = T2.`Price Per Unit`
SET T1.Item = T2.Item
WHERE T2.`Price Per Unit` = 5 AND (T1.Item IS NULL AND T2.Item IS NOT NULL);

SELECT T2.Item , 
T1.Item
FROM dirty_cafe_sales1 T1
JOIN dirty_cafe_sales1 T2
ON T1.`Price Per Unit` = T2.`Price Per Unit`
WHERE (T1.Item IS NULL AND T2.Item IS NOT NULL);

SELECT *
FROM dirty_cafe_sales1
WHERE Item IS NULL;

UPDATE dirty_cafe_sales1
SET `Transaction Date` = STR_TO_DATE(`Transaction Date`,'%Y-%m-%d')
WHERE `Transaction Date` IS NOT NULL
;

ALTER TABLE dirty_cafe_sales1
  MODIFY COLUMN `Price Per Unit` DECIMAL(10,2),
  MODIFY COLUMN `Total Spent` DECIMAL(10,2),
  MODIFY COLUMN`Transaction Date` DATE;