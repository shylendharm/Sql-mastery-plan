-- ====================================================================
-- SQL MASTERY PRACTICE DATABASE SETUP SCRIPT
-- Dialect: MySQL (Compatible with MySQL Workbench 8.0+)
-- Database: sql_mastery_practice
-- ====================================================================

CREATE DATABASE IF NOT EXISTS sql_mastery_practice;
USE sql_mastery_practice;

-- ====================================================================
-- DAY 1: ADVANCED WINDOW FUNCTIONS
-- ====================================================================

-- 1.1 StockPrices (for LAG() and price delta)
DROP TABLE IF EXISTS StockPrices;
CREATE TABLE StockPrices (
    trade_date  DATE NOT NULL,
    ticker      VARCHAR(10) NOT NULL,
    close_price DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (ticker, trade_date)
);

INSERT INTO StockPrices (trade_date, ticker, close_price) VALUES
('2024-01-01', 'AAPL', 185.00),
('2024-01-02', 'AAPL', 187.50),
('2024-01-03', 'AAPL', 184.00),
('2024-01-04', 'AAPL', 189.20),
('2024-01-05', 'AAPL', 191.00),
('2024-01-01', 'MSFT', 370.00),
('2024-01-02', 'MSFT', 372.50),
('2024-01-03', 'MSFT', 371.00),
('2024-01-04', 'MSFT', 376.80),
('2024-01-05', 'MSFT', 380.00);

-- 1.2 UserLogins (for consecutive login streak detection)
DROP TABLE IF EXISTS UserLogins;
CREATE TABLE UserLogins (
    login_id   INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    login_date DATE NOT NULL
);

INSERT INTO UserLogins (user_id, login_date) VALUES
-- User 101: 4 consecutive days (should match)
(101, '2024-03-01'),
(101, '2024-03-02'),
(101, '2024-03-03'),
(101, '2024-03-04'),
-- User 102: Only 2 consecutive days (should NOT match)
(102, '2024-03-01'),
(102, '2024-03-02'),
(102, '2024-03-05'),
-- User 103: 3 consecutive days with gap afterwards (should match)
(103, '2024-03-10'),
(103, '2024-03-11'),
(103, '2024-03-12'),
(103, '2024-03-20');

-- 1.3 DailyRevenue (for Running Totals & 7-Day Moving Average)
DROP TABLE IF EXISTS DailyRevenue;
CREATE TABLE DailyRevenue (
    sale_date DATE PRIMARY KEY,
    revenue   DECIMAL(10, 2) NOT NULL
);

INSERT INTO DailyRevenue (sale_date, revenue) VALUES
('2024-02-01', 1200.00),
('2024-02-02', 1500.00),
('2024-02-03', 900.00),
('2024-02-04', 2100.00),
('2024-02-05', 1800.00),
('2024-02-06', 1300.00),
('2024-02-07', 2500.00),
('2024-02-08', 2200.00),
('2024-02-09', 1900.00),
('2024-02-10', 3100.00);


-- ====================================================================
-- DAY 2: SUBQUERIES, SET OPS & APPLY/LATERAL
-- ====================================================================

-- 2.1 Departments & Employees (for Top 2 earners per department)
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;

CREATE TABLE Departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE Employees (
    emp_id   INT PRIMARY KEY,
    name     VARCHAR(50) NOT NULL,
    dept_id  INT NOT NULL,
    salary   DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

INSERT INTO Departments (dept_id, dept_name) VALUES
(1, 'Engineering'),
(2, 'Sales'),
(3, 'Marketing');

INSERT INTO Employees (emp_id, name, dept_id, salary) VALUES
(1, 'Alice',   1, 120000.00),
(2, 'Bob',     1, 110000.00),
(3, 'Charlie', 1, 95000.00),
(4, 'David',   1, 85000.00),
(5, 'Emma',    2, 90000.00),
(6, 'Frank',   2, 88000.00),
(7, 'Grace',   2, 70000.00),
(8, 'Hannah',  3, 95000.00),
(9, 'Ian',     3, 92000.00);

-- 2.2 Customers & Orders (for NOT EXISTS)
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    city        VARCHAR(50) NOT NULL
);

CREATE TABLE Orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NULL,
    order_date  DATE NOT NULL,
    amount      DECIMAL(10, 2) NOT NULL
);

INSERT INTO Customers (customer_id, name, city) VALUES
(1, 'John Doe',     'New York'),
(2, 'Jane Smith',   'Chicago'),
(3, 'Ghost Buyer',  'Dallas'),    -- Has no orders
(4, 'Quiet Client', 'Austin');    -- Has no orders

INSERT INTO Orders (order_id, customer_id, order_date, amount) VALUES
(1001, 1, '2024-01-10', 250.00),
(1002, 1, '2024-01-15', 180.00),
(1003, 2, '2024-02-01', 520.00);

-- 2.3 AnnualSales (for EXCEPT - 2023 vs 2024)
DROP TABLE IF EXISTS AnnualSales;
CREATE TABLE AnnualSales (
    customer_id   INT NOT NULL,
    purchase_year INT NOT NULL,
    amount        DECIMAL(10, 2) NOT NULL
);

INSERT INTO AnnualSales (customer_id, purchase_year, amount) VALUES
(10, 2023, 500.00),
(10, 2024, 700.00),
(20, 2023, 300.00), -- Bought in 2023, NOT in 2024 (should be returned)
(30, 2023, 850.00), -- Bought in 2023, NOT in 2024 (should be returned)
(40, 2024, 600.00); -- Only bought in 2024


-- ====================================================================
-- DAY 3: DATE ARITHMETIC, STRINGS & CONDITIONAL AGGREGATION
-- ====================================================================

-- 3.1 Users & UserActivity (for 30-Day Churn Rate)
DROP TABLE IF EXISTS UserActivity;
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id     INT PRIMARY KEY,
    signup_date DATE NOT NULL
);

CREATE TABLE UserActivity (
    user_id          INT PRIMARY KEY,
    last_active_date DATE NOT NULL
);

INSERT INTO Users (user_id, signup_date) VALUES
(1, '2024-01-01'),
(2, '2024-01-05'),
(3, '2024-01-10'),
(4, '2024-01-15'),
(5, '2024-01-20');

INSERT INTO UserActivity (user_id, last_active_date) VALUES
(1, '2024-02-15'), -- 45 days (churned > 30)
(2, '2024-01-10'), -- 5 days  (not churned <= 30)
(3, '2024-03-01'), -- 51 days (churned > 30)
(4, '2024-01-25'), -- 10 days (not churned <= 30)
(5, '2024-03-10'); -- 50 days (churned > 30)

-- 3.2 DailyOrders (for GROUP_CONCAT / Product Concatenation)
DROP TABLE IF EXISTS DailyOrders;
CREATE TABLE DailyOrders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    order_date   DATE NOT NULL,
    product_name VARCHAR(50) NOT NULL
);

INSERT INTO DailyOrders (order_date, product_name) VALUES
('2024-04-01', 'Headphones'),
('2024-04-01', 'Keyboard'),
('2024-04-01', 'Mouse'),
('2024-04-02', 'Monitor'),
('2024-04-02', 'Laptop Stand'),
('2024-04-03', 'Webcam'),
('2024-04-03', 'MousePad'),
('2024-04-03', 'Headphones');

-- 3.3 Transactions (for LAST_DAY() Month-End aggregation)
DROP TABLE IF EXISTS Transactions;
CREATE TABLE Transactions (
    txn_id   INT PRIMARY KEY,
    txn_date DATE NOT NULL,
    amount   DECIMAL(10, 2) NOT NULL
);

INSERT INTO Transactions (txn_id, txn_date, amount) VALUES
(1, '2024-01-05', 100.00),
(2, '2024-01-28', 250.00),
(3, '2024-02-04', 300.00),
(4, '2024-02-19', 150.00),
(5, '2024-03-12', 400.00),
(6, '2024-03-31', 500.00);


-- ====================================================================
-- DAY 4: PIVOTING ALTERNATIVES & ROLLUP
-- ====================================================================

-- 4.1 QuarterlySales (for Cross-Tab / Pivoting with CASE)
DROP TABLE IF EXISTS QuarterlySales;
CREATE TABLE QuarterlySales (
    department   VARCHAR(50) NOT NULL,
    quarter_name VARCHAR(2) NOT NULL,
    revenue      DECIMAL(10, 2) NOT NULL
);

INSERT INTO QuarterlySales (department, quarter_name, revenue) VALUES
('Electronics', 'Q1', 45000.00),
('Electronics', 'Q2', 52000.00),
('Electronics', 'Q3', 61000.00),
('Electronics', 'Q4', 78000.00),
('Apparel',     'Q1', 25000.00),
('Apparel',     'Q2', 31000.00),
('Apparel',     'Q3', 29000.00),
('Apparel',     'Q4', 42000.00);

-- 4.2 RegionalSales (for GROUP BY ... WITH ROLLUP)
DROP TABLE IF EXISTS RegionalSales;
CREATE TABLE RegionalSales (
    region  VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL,
    sales   DECIMAL(10, 2) NOT NULL
);

INSERT INTO RegionalSales (region, country, sales) VALUES
('North America', 'USA',    150000.00),
('North America', 'Canada',  50000.00),
('Europe',        'UK',      80000.00),
('Europe',        'Germany', 95000.00),
('Asia',          'Japan',  110000.00),
('Asia',          'India',   75000.00);

-- 4.3 Inventory & DailyStockShipment (for ON DUPLICATE KEY UPDATE / Upsert)
DROP TABLE IF EXISTS DailyStockShipment;
DROP TABLE IF EXISTS Inventory;

CREATE TABLE Inventory (
    item_id   INT PRIMARY KEY,
    item_name VARCHAR(50) NOT NULL,
    stock_qty INT NOT NULL
);

CREATE TABLE DailyStockShipment (
    item_id   INT PRIMARY KEY,
    item_name VARCHAR(50) NOT NULL,
    added_qty INT NOT NULL
);

INSERT INTO Inventory (item_id, item_name, stock_qty) VALUES
(101, 'Mechanical Keyboard', 25),
(102, 'Gaming Mouse',        40),
(103, 'USB-C Cable',        100);

INSERT INTO DailyStockShipment (item_id, item_name, added_qty) VALUES
(101, 'Mechanical Keyboard', 15),  -- Match: update stock_qty (25 + 15 = 40)
(102, 'Gaming Mouse',        10),  -- Match: update stock_qty (40 + 10 = 50)
(104, 'Desk Mat',            30);  -- No match: insert new record


-- ====================================================================
-- DAY 7: BANK ACCOUNTS (FOR TRANSACTIONS & PROCEDURES)
-- ====================================================================

DROP TABLE IF EXISTS BankAccounts;
CREATE TABLE BankAccounts (
    account_id INT PRIMARY KEY,
    owner_name VARCHAR(50) NOT NULL,
    balance    DECIMAL(12, 2) NOT NULL,
    CONSTRAINT chk_balance_non_negative CHECK (balance >= 0)
);

INSERT INTO BankAccounts (account_id, owner_name, balance) VALUES
(1001, 'Alice Walker', 5000.00),
(1002, 'Bob Vance',     1200.00),
(1003, 'Charlie Green',  150.00);

SELECT 'Database sql_mastery_practice initialized successfully for MySQL!' AS Status;
