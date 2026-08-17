DROP DATABASE IF EXISTS elearning_db;
CREATE DATABASE elearning_db;
USE elearning_db;

-- 1. Database Setup & Tables Creation
CREATE TABLE learners (
    learner_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL
);

CREATE TABLE purchases (
    purchase_id INT AUTO_INCREMENT PRIMARY KEY,
    learner_id INT,
    course_id INT,
    quantity INT NOT NULL,
    purchase_date DATE NOT NULL,
    FOREIGN KEY (learner_id) REFERENCES learners(learner_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE
);

-- Data Insertion
INSERT INTO learners (full_name, country) VALUES
('Anand Kumar', 'India'),
('Sarah Jenkins', 'USA'),
('Priya Sharma', 'India'),
('John Doe', 'UK'),
('Michael Brown', 'USA');

INSERT INTO courses (course_name, category, unit_price) VALUES
('Python for Beginners', 'Beginner', 5000.00),
('SQL Data Analytics', 'Data Science', 8000.00),
('Advanced Power BI', 'Data Science', 12000.00),
('Web Development BootCamp', 'Development', 10000.00),
('Cloud Computing Basics', 'Cloud', 6000.00);

INSERT INTO purchases (learner_id, course_id, quantity, purchase_date) VALUES
(1, 1, 2, '2026-01-15'),
(1, 2, 1, '2026-02-10'),
(2, 3, 1, '2026-02-12'),
(3, 2, 2, '2026-03-01'),
(3, 4, 1, '2026-03-05'),
(4, 1, 1, '2026-03-20'),
(2, 2, 1, '2026-04-02');

-- 2. Data Exploration Using Joins
SELECT l.full_name AS learner_name, c.course_name, c.category, p.quantity, FORMAT(p.quantity * c.unit_price, 2) AS total_amount, p.purchase_date
FROM purchases p
JOIN learners l ON p.learner_id = l.learner_id
JOIN courses c ON p.course_id = c.course_id
ORDER BY (p.quantity * c.unit_price) DESC;

-- 3. Core Analytical Queries (Q1–Q5)
-- Q1: Total spending per learner with country
SELECT l.full_name, l.country, COALESCE(SUM(p.quantity * c.unit_price), 0) AS total_spending
FROM learners l
LEFT JOIN purchases p ON l.learner_id = p.learner_id
LEFT JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country;

-- Q2: Top 3 most purchased courses
SELECT c.course_name, SUM(p.quantity) AS total_quantity_sold
FROM courses c JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name ORDER BY total_quantity_sold DESC LIMIT 3;

-- Q3: Category performance
SELECT c.category, SUM(p.quantity * c.unit_price) AS total_revenue, COUNT(DISTINCT p.learner_id) AS unique_learners
FROM courses c JOIN purchases p ON c.course_id = p.course_id GROUP BY c.category;

-- Q4: Learners with >1 category
SELECT l.full_name FROM learners l
JOIN purchases p ON l.learner_id = p.learner_id
JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name HAVING COUNT(DISTINCT c.category) > 1;

-- Q5: Courses never purchased
SELECT c.course_name FROM courses c
LEFT JOIN purchases p ON c.course_id = p.course_id WHERE p.purchase_id IS NULL;

-- 4. Subqueries (Q6–Q8)
-- Q6: Above average spending
SELECT full_name FROM learners WHERE learner_id IN (
    SELECT learner_id FROM purchases p JOIN courses c ON p.course_id = c.course_id 
    GROUP BY learner_id HAVING SUM(p.quantity * c.unit_price) > (
        SELECT AVG(user_total) FROM (
            SELECT SUM(p2.quantity * c2.unit_price) AS user_total FROM purchases p2 JOIN courses c2 ON p2.course_id = c2.course_id GROUP BY p2.learner_id
        ) AS avg_tab
    )
);

-- Q7: Higher price than Beginner
SELECT course_name, unit_price FROM courses 
WHERE unit_price > ANY (SELECT unit_price FROM courses WHERE category = 'Beginner');

-- Q8: Spent more than country average
SELECT DISTINCT l1.full_name, l1.country FROM learners l1
JOIN purchases p1 ON l1.learner_id = p1.learner_id JOIN courses c1 ON p1.course_id = c1.course_id
GROUP BY l1.learner_id, l1.full_name, l1.country
HAVING SUM(p1.quantity * c1.unit_price) > (
    SELECT AVG(country_total) FROM (
        SELECT l2.learner_id, SUM(p2.quantity * c2.unit_price) AS country_total
        FROM learners l2 JOIN purchases p2 ON l2.learner_id = p2.learner_id JOIN courses c2 ON p2.course_id = c2.course_id
        WHERE l2.country = l1.country GROUP BY l2.learner_id
    ) AS inner_c
);

-- 5. CTE, CASE, View & NULL Handling (Q9–Q12)
-- Q9: CTE
WITH LearnerSpending AS (
    SELECT l.learner_id, l.full_name, SUM(p.quantity * c.unit_price) AS total_spending
    FROM learners l JOIN purchases p ON l.learner_id = p.learner_id JOIN courses c ON p.course_id = c.course_id
    GROUP BY l.learner_id, l.full_name
)
SELECT full_name, total_spending FROM LearnerSpending WHERE total_spending > 10000;

-- Q10: CASE logic
SELECT l.full_name, COALESCE(SUM(p.quantity * c.unit_price), 0) AS total_spending,
    CASE 
        WHEN SUM(p.quantity * c.unit_price) > 15000 THEN 'High Value'
        WHEN SUM(p.quantity * c.unit_price) BETWEEN 8000 AND 15000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS learner_category
FROM learners l LEFT JOIN purchases p ON l.learner_id = p.learner_id LEFT JOIN courses c ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name;

-- Q11: COALESCE
SELECT c.course_name, COALESCE(SUM(p.quantity), 0) AS total_units_sold
FROM courses c LEFT JOIN purchases p ON c.course_id = p.course_id GROUP BY c.course_id, c.course_name;

-- Q12: View
CREATE VIEW category_performance_view AS
SELECT c.category, SUM(p.quantity * c.unit_price) AS total_revenue, COUNT(p.purchase_id) AS number_of_purchases, AVG(p.quantity * c.unit_price) AS avg_revenue_per_purchase
FROM courses c LEFT JOIN purchases p ON c.course_id = p.course_id GROUP BY c.category;

SELECT * FROM category_performance_view;