
DROP DATABASE IF EXISTS store_db;
CREATE DATABASE store_db;
USE store_db;

-- Suppliers who provide products
CREATE TABLE Supplier (
    SID INT PRIMARY KEY,
    Name VARCHAR(80) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL
);

-- Warehouses that store inventory and employ staff
CREATE TABLE Warehouse (
    WID INT PRIMARY KEY,
    Name VARCHAR(80) NOT NULL,
    Address VARCHAR(120) NOT NULL,
    City VARCHAR(60) NOT NULL,
    Capacity INT NOT NULL,
    CHECK (Capacity > 0)
);

-- Products supplied by a single supplier
CREATE TABLE Product (
    PID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Price DECIMAL(10, 2) NOT NULL,
    SID INT NOT NULL,
    CHECK (Price >= 0),
    FOREIGN KEY (SID) REFERENCES Supplier(SID)
);

-- Product inventory stored in each warehouse (M:N)
CREATE TABLE Stocks (
    PID INT NOT NULL,
    WID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 0,
    PRIMARY KEY (PID, WID),
    CHECK (Quantity >= 0),
    FOREIGN KEY (PID) REFERENCES Product(PID) ON DELETE CASCADE,
    FOREIGN KEY (WID) REFERENCES Warehouse(WID) ON DELETE CASCADE
);

-- Employee supertype
CREATE TABLE Employee (
    EID INT PRIMARY KEY,
    Name VARCHAR(80) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    HireDate DATE NOT NULL,
    WID INT NOT NULL,
    FOREIGN KEY (WID) REFERENCES Warehouse(WID)
);

-- Manager subtype
CREATE TABLE Manager (
    EID INT PRIMARY KEY,
    Department VARCHAR(50) NOT NULL,
    FOREIGN KEY (EID) REFERENCES Employee(EID) ON DELETE CASCADE
);

-- Worker subtype
CREATE TABLE Worker (
    EID INT PRIMARY KEY,
    Position VARCHAR(50) NOT NULL,
    ManagerID INT,
    FOREIGN KEY (EID) REFERENCES Employee(EID) ON DELETE CASCADE,
    FOREIGN KEY (ManagerID) REFERENCES Manager(EID) ON DELETE SET NULL
);

-- Customers who place orders and write reviews
CREATE TABLE Customer (
    CID INT PRIMARY KEY,
    Name VARCHAR(80) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL,
    Address VARCHAR(150) NOT NULL
);

-- Customer orders (order totals are calculated from Order_Item)
CREATE TABLE Orders (
    OID INT PRIMARY KEY,
    CID INT NOT NULL,
    EID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CHECK (Status IN ('Pending', 'Shipped', 'Delivered', 'Cancelled', 'Returned')),
    FOREIGN KEY (CID) REFERENCES Customer(CID),
    FOREIGN KEY (EID) REFERENCES Employee(EID)
);

-- Line items for each order (M:N between Orders and Product)
CREATE TABLE Order_Item (
    OID INT NOT NULL,
    PID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (OID, PID),
    CHECK (Quantity > 0),
    CHECK (UnitPrice >= 0),
    FOREIGN KEY (OID) REFERENCES Orders(OID) ON DELETE CASCADE,
    FOREIGN KEY (PID) REFERENCES Product(PID)
);

-- Completed order records (1:1 with Orders)
CREATE TABLE Order_History (
    OHID INT PRIMARY KEY,
    OID INT NOT NULL UNIQUE,
    CompletedDate DATE NOT NULL,
    RefundAmount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    CHECK (RefundAmount >= 0),
    FOREIGN KEY (OID) REFERENCES Orders(OID) ON DELETE CASCADE
);

-- Product reviews (one review per customer per product)
CREATE TABLE Review (
    RID INT PRIMARY KEY,
    CID INT NOT NULL,
    PID INT NOT NULL,
    Rating INT NOT NULL,
    Comment VARCHAR(255),
    ReviewDate DATE NOT NULL,
    UNIQUE (CID, PID),
    CHECK (Rating BETWEEN 1 AND 5),
    FOREIGN KEY (CID) REFERENCES Customer(CID) ON DELETE CASCADE,
    FOREIGN KEY (PID) REFERENCES Product(PID) ON DELETE CASCADE
);