#create schema 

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



#dataset


USE store_db;
 
INSERT INTO Supplier (SID, Name, Email, Phone) VALUES
(1,  'Apex Electronics',      'sales@apexelectronics.com', '616-555-0101'),
(2,  'Summit Audio',          'orders@summitaudio.com',    '616-555-0102'),
(3,  'Lakeshore Kitchenware', 'info@lakeshorekitchen.com', '616-555-0103'),
(4,  'Pioneer Home Goods',    'sales@pioneerhome.com',     '616-555-0104'),
(5,  'Northwind Appliances',  'contact@northwindapp.com',  '616-555-0105'),
(6,  'Bluebird Office Supply','orders@bluebirdoffice.com', '616-555-0106'),
(7,  'Ironwood Furniture',    'sales@ironwoodfurn.com',    '616-555-0107'),
(8,  'Harbor Sports',         'info@harborsports.com',     '616-555-0108'),
(9,  'Crescent Fitness',      'orders@crescentfit.com',    '616-555-0109'),
(10, 'Redwood Toys',          'sales@redwoodtoys.com',     '616-555-0110');

INSERT INTO Warehouse (WID, Name, Address, City, Capacity) VALUES
(1, 'Grand Rapids Hub', '100 Industrial Dr', 'Grand Rapids', 50000),
(2, 'Holland Depot',    '220 Harbor Ave',    'Holland',      30000),
(3, 'Muskegon Annex',   '75 Lakeshore Rd',   'Muskegon',     25000),
(4, 'Lansing Depot',    '88 Capitol Blvd',   'Lansing',      35000),
(5, 'Kalamazoo Center', '410 Portage St',    'Kalamazoo',    40000);

INSERT INTO Product (PID, Name, Category, Price, SID) VALUES
(1,  'Wireless Mouse',              'Electronics', 24.99,  1),
(2,  'USB-C Charger',               'Electronics', 19.99,  1),
(3,  'Bluetooth Speaker',           'Electronics', 49.99,  2),
(4,  'Noise Cancelling Headphones', 'Electronics', 129.99, 2),
(5,  'Mechanical Keyboard',         'Electronics', 79.99,  3),
(6,  'Non-Stick Frying Pan',        'Kitchen',     29.99,  3),
(7,  'Chef Knife',                  'Kitchen',     39.99,  4),
(8,  'Coffee Maker',                'Kitchen',     59.99,  4),
(9,  'Blender',                     'Kitchen',     44.99,  5),
(10, 'Cutting Board',               'Kitchen',     15.99,  5),
(11, 'Desk Lamp',                   'Office',      22.50,  6),
(12, 'Stapler',                     'Office',      8.99,   6),
(13, 'Notebook 5-Pack',             'Office',      11.49,  7),
(14, 'Ergonomic Chair',             'Office',      189.00, 7),
(15, 'Whiteboard',                  'Office',      34.99,  8),
(16, 'Yoga Mat',                    'Sports',      21.99,  8),
(17, 'Dumbbell Set',                'Sports',      74.99,  9),
(18, 'Water Bottle',                'Sports',      12.99,  9),
(19, 'Running Shoes',               'Sports',      89.95,  10),
(20, 'Jump Rope',                   'Sports',      9.99,   10),
(21, 'Throw Blanket',               'Home',        27.99,  1),
(22, 'Scented Candle',              'Home',        14.99,  2),
(23, 'Wall Clock',                  'Home',        31.50,  3),
(24, 'Picture Frame',               'Home',        16.99,  4),
(25, 'Storage Bins',                'Home',        25.99,  5),
(26, 'Building Blocks Set',         'Toys',        39.99,  6),
(27, 'Puzzle 1000 Piece',           'Toys',        17.99,  7),
(28, 'Board Game',                  'Toys',        29.99,  8),
(29, 'Remote Control Car',          'Toys',        42.99,  9),
(30, 'Plush Bear',                  'Toys',        13.99,  10);

INSERT INTO Stocks (PID, WID, Quantity)
SELECT p.PID, w.WID, FLOOR(RAND() * 300)
FROM Product p
CROSS JOIN Warehouse w
WHERE (p.PID + w.WID) % 2 = 0;

INSERT INTO Employee (EID, Name, Phone, HireDate, WID) VALUES
(1,  'Sarah Johnson', '616-556-0001', '2016-03-14', 1),
(2,  'Michael Chen',  '616-556-0002', '2017-06-01', 2),
(3,  'Priya Patel',   '616-556-0003', '2015-09-21', 3),
(4,  'David Garcia',  '616-556-0004', '2018-01-08', 4),
(5,  'Emily Brown',   '616-556-0005', '2019-04-15', 5),
(6,  'James Smith',   '616-556-0006', '2020-02-10', 1),
(7,  'Maria Lopez',   '616-556-0007', '2020-07-19', 2),
(8,  'Wei Zhang',     '616-556-0008', '2021-01-25', 3),
(9,  'Aisha Khan',    '616-556-0009', '2021-05-03', 4),
(10, 'Noah Davis',    '616-556-0010', '2021-09-12', 5),
(11, 'Olivia Wilson', '616-556-0011', '2022-03-07', 1),
(12, 'Liam Moore',    '616-556-0012', '2022-08-29', 2),
(13, 'Sofia Taylor',  '616-556-0013', '2023-01-16', 3),
(14, 'Carlos Rivera', '616-556-0014', '2023-06-05', 4),
(15, 'Emma Anderson', '616-556-0015', '2024-02-19', 5);

INSERT INTO Manager (EID, Department) VALUES
(1, 'Shipping'),
(2, 'Receiving'),
(3, 'Inventory'),
(4, 'Customer Service'),
(5, 'Shipping');

INSERT INTO Worker (EID, Position, ManagerID) VALUES
(6,  'Picker',            1),
(7,  'Packer',            2),
(8,  'Forklift Operator', 3),
(9,  'Shipping Clerk',    4),
(10, 'Picker',            5),
(11, 'Packer',            1),
(12, 'Shipping Clerk',    2),
(13, 'Picker',            3),
(14, 'Forklift Operator', 4),
(15, 'Packer',            5);

INSERT INTO Customer (CID, Name, Email, Phone, Address) VALUES
(1,  'Jessica Miller',  'jessica.miller@example.com',  '616-557-0001', '12 Maple St, Allendale, MI'),
(2,  'Ethan Wilson',    'ethan.wilson@example.com',    '616-557-0002', '45 Oak Ave, Grand Rapids, MI'),
(3,  'Ava Thompson',    'ava.thompson@example.com',    '616-557-0003', '78 Cedar Ln, Holland, MI'),
(4,  'Mason Clark',     'mason.clark@example.com',     '616-557-0004', '9 Lake Dr, Muskegon, MI'),
(5,  'Mia Lewis',       'mia.lewis@example.com',       '616-557-0005', '230 Pine St, Lansing, MI'),
(6,  'Lucas Walker',    'lucas.walker@example.com',    '616-557-0006', '51 Main St, Kalamazoo, MI'),
(7,  'Zoe Hall',        'zoe.hall@example.com',        '616-557-0007', '88 Elm St, Allendale, MI'),
(8,  'Jack Young',      'jack.young@example.com',      '616-557-0008', '14 Birch Rd, Grand Rapids, MI'),
(9,  'Nora King',       'nora.king@example.com',       '616-557-0009', '302 Walnut Ave, Holland, MI'),
(10, 'Ryan Wright',     'ryan.wright@example.com',     '616-557-0010', '67 Spruce St, Muskegon, MI'),
(11, 'Chloe Scott',     'chloe.scott@example.com',     '616-557-0011', '19 Willow Ct, Lansing, MI'),
(12, 'Owen Green',      'owen.green@example.com',      '616-557-0012', '420 Aspen Way, Kalamazoo, MI'),
(13, 'Lily Adams',      'lily.adams@example.com',      '616-557-0013', '5 Hickory Ln, Allendale, MI'),
(14, 'Henry Baker',     'henry.baker@example.com',     '616-557-0014', '73 Poplar St, Grand Rapids, MI'),
(15, 'Grace Nelson',    'grace.nelson@example.com',    '616-557-0015', '110 Cherry Dr, Holland, MI'),
(16, 'Daniel Carter',   'daniel.carter@example.com',   '616-557-0016', '26 Sycamore Ave, Muskegon, MI'),
(17, 'Hannah Mitchell', 'hannah.mitchell@example.com', '616-557-0017', '381 Chestnut St, Lansing, MI'),
(18, 'Samuel Perez',    'samuel.perez@example.com',    '616-557-0018', '92 Magnolia Rd, Kalamazoo, MI'),
(19, 'Ella Roberts',    'ella.roberts@example.com',    '616-557-0019', '57 Dogwood Ln, Allendale, MI'),
(20, 'Aiden Turner',    'aiden.turner@example.com',    '616-557-0020', '204 Laurel St, Grand Rapids, MI'),
(21, 'Isabella Reed',      'isabella.reed@example.com',      '616-557-0021', '33 Fir St, Holland, MI'),
(22, 'Logan Cooper',       'logan.cooper@example.com',       '616-557-0022', '148 Beech Ave, Muskegon, MI'),
(23, 'Sophia Bailey',      'sophia.bailey@example.com',      '616-557-0023', '61 Juniper Rd, Lansing, MI'),
(24, 'Elijah Rivera',      'elijah.rivera@example.com',      '616-557-0024', '275 Alder St, Kalamazoo, MI'),
(25, 'Amelia Brooks',      'amelia.brooks@example.com',      '616-557-0025', '17 Redwood Dr, Allendale, MI'),
(26, 'Benjamin Kelly',     'benjamin.kelly@example.com',     '616-557-0026', '90 Hemlock Ln, Grand Rapids, MI'),
(27, 'Harper Sanders',     'harper.sanders@example.com',     '616-557-0027', '412 Linden Ave, Holland, MI'),
(28, 'Alexander Price',    'alexander.price@example.com',    '616-557-0028', '28 Sequoia Ct, Muskegon, MI'),
(29, 'Evelyn Bennett',     'evelyn.bennett@example.com',     '616-557-0029', '155 Cypress St, Lansing, MI'),
(30, 'William Wood',       'william.wood@example.com',       '616-557-0030', '72 Mulberry Rd, Kalamazoo, MI'),
(31, 'Abigail Barnes',     'abigail.barnes@example.com',     '616-557-0031', '8 Sunset Blvd, Allendale, MI'),
(32, 'James Ross',         'james.ross@example.com',         '616-557-0032', '319 River Rd, Grand Rapids, MI'),
(33, 'Emily Henderson',    'emily.henderson@example.com',    '616-557-0033', '46 Prairie St, Holland, MI'),
(34, 'Matthew Coleman',    'matthew.coleman@example.com',    '616-557-0034', '201 Harbor Ln, Muskegon, MI'),
(35, 'Madison Jenkins',    'madison.jenkins@example.com',    '616-557-0035', '84 Meadow Dr, Lansing, MI'),
(36, 'Joseph Perry',       'joseph.perry@example.com',       '616-557-0036', '137 Orchard Ave, Kalamazoo, MI'),
(37, 'Scarlett Powell',    'scarlett.powell@example.com',    '616-557-0037', '25 Campus Dr, Allendale, MI'),
(38, 'David Long',         'david.long@example.com',         '616-557-0038', '360 Fulton St, Grand Rapids, MI'),
(39, 'Victoria Patterson', 'victoria.patterson@example.com', '616-557-0039', '99 Washington Ave, Holland, MI'),
(40, 'Andrew Hughes',      'andrew.hughes@example.com',      '616-557-0040', '54 Webster St, Muskegon, MI'),
(41, 'Aria Flores',        'aria.flores@example.com',        '616-557-0041', '222 Michigan Ave, Lansing, MI'),
(42, 'Joshua Washington',  'joshua.washington@example.com',  '616-557-0042', '13 Burdick St, Kalamazoo, MI'),
(43, 'Layla Butler',       'layla.butler@example.com',       '616-557-0043', '67 Lake Michigan Dr, Allendale, MI'),
(44, 'Christopher Simmons','christopher.simmons@example.com','616-557-0044', '480 Division Ave, Grand Rapids, MI'),
(45, 'Penelope Foster',    'penelope.foster@example.com',    '616-557-0045', '35 Eighth St, Holland, MI'),
(46, 'Nathan Gonzales',    'nathan.gonzales@example.com',    '616-557-0046', '116 Western Ave, Muskegon, MI'),
(47, 'Riley Bryant',       'riley.bryant@example.com',       '616-557-0047', '73 Saginaw St, Lansing, MI'),
(48, 'Caleb Alexander',    'caleb.alexander@example.com',    '616-557-0048', '291 Stadium Dr, Kalamazoo, MI'),
(49, 'Stella Russell',     'stella.russell@example.com',     '616-557-0049', '48 Pierce St, Allendale, MI'),
(50, 'Isaac Griffin',      'isaac.griffin@example.com',      '616-557-0050', '104 Monroe Ave, Grand Rapids, MI');

INSERT INTO Orders (OID, CID, EID, OrderDate, Status) VALUES
(1,  1,  6,  '2026-01-05', 'Delivered'),
(2,  2,  7,  '2026-01-12', 'Delivered'),
(3,  3,  8,  '2026-01-20', 'Delivered'),
(4,  4,  9,  '2026-02-03', 'Delivered'),
(5,  5,  10, '2026-02-14', 'Returned'),
(6,  6,  11, '2026-02-27', 'Delivered'),
(7,  7,  12, '2026-03-09', 'Delivered'),
(8,  8,  13, '2026-03-18', 'Cancelled'),
(9,  9,  14, '2026-04-02', 'Delivered'),
(10, 10, 15, '2026-04-15', 'Delivered'),
(11, 11, 6,  '2026-05-06', 'Delivered'),
(12, 12, 7,  '2026-05-22', 'Delivered'),
(13, 13, 8,  '2026-06-10', 'Delivered'),
(14, 14, 9,  '2026-06-28', 'Returned'),
(15, 15, 10, '2026-07-14', 'Delivered'),
(16, 16, 11, '2026-08-01', 'Delivered'),
(17, 17, 12, '2026-09-09', 'Shipped'),
(18, 18, 13, '2026-10-20', 'Shipped'),
(19, 19, 14, '2026-11-18', 'Pending'),
(20, 20, 15, '2026-12-01', 'Pending'),
(21, 21, 6,  '2026-01-08', 'Delivered'),
(22, 22, 7,  '2026-01-30', 'Delivered'),
(23, 23, 8,  '2026-02-09', 'Delivered'),
(24, 24, 9,  '2026-02-22', 'Returned'),
(25, 25, 10, '2026-03-03', 'Delivered'),
(26, 26, 11, '2026-03-25', 'Delivered'),
(27, 27, 12, '2026-04-08', 'Delivered'),
(28, 28, 13, '2026-04-27', 'Cancelled'),
(29, 29, 14, '2026-05-13', 'Delivered'),
(30, 30, 15, '2026-05-30', 'Delivered'),
(31, 31, 6,  '2026-06-04', 'Delivered'),
(32, 32, 7,  '2026-06-19', 'Delivered'),
(33, 33, 8,  '2026-07-02', 'Delivered'),
(34, 34, 9,  '2026-07-21', 'Returned'),
(35, 35, 10, '2026-08-11', 'Delivered'),
(36, 36, 11, '2026-08-25', 'Delivered'),
(37, 37, 12, '2026-09-02', 'Delivered'),
(38, 38, 13, '2026-09-17', 'Delivered'),
(39, 39, 14, '2026-10-05', 'Delivered'),
(40, 40, 15, '2026-10-14', 'Cancelled'),
(41, 41, 6,  '2026-10-29', 'Delivered'),
(42, 42, 7,  '2026-11-04', 'Delivered'),
(43, 43, 8,  '2026-11-12', 'Delivered'),
(44, 44, 9,  '2026-11-20', 'Shipped'),
(45, 45, 10, '2026-11-25', 'Shipped'),
(46, 46, 11, '2026-11-28', 'Shipped'),
(47, 47, 12, '2026-12-02', 'Pending'),
(48, 48, 13, '2026-12-04', 'Pending'),
(49, 49, 14, '2026-12-05', 'Pending'),
(50, 50, 15, '2026-12-07', 'Pending');

INSERT INTO Order_Item (OID, PID, Quantity, UnitPrice) VALUES
(1,  1,  2, 24.99),
(1,  2,  1, 19.99),
(2,  4,  1, 129.99),
(3,  6,  1, 29.99),
(3,  7,  1, 39.99),
(4,  8,  1, 59.99),
(5,  5,  1, 79.99),
(6,  16, 1, 21.99),
(6,  18, 2, 12.99),
(7,  26, 1, 39.99),
(7,  27, 2, 17.99),
(8,  14, 1, 189.00),
(9,  9,  1, 44.99),
(9,  10, 1, 15.99),
(10, 19, 1, 89.95),
(11, 3,  1, 49.99),
(11, 22, 2, 14.99),
(12, 11, 1, 22.50),
(12, 13, 3, 11.49),
(13, 21, 1, 27.99),
(14, 17, 1, 74.99),
(15, 28, 1, 29.99),
(15, 30, 2, 13.99),
(16, 12, 2, 8.99),
(16, 15, 1, 34.99),
(17, 23, 1, 31.50),
(17, 24, 1, 16.99),
(18, 20, 3, 9.99),
(19, 25, 2, 25.99),
(20, 29, 1, 42.99),
(21, 2,  1, 19.99),
(21, 12, 2, 8.99),
(22, 5,  1, 79.99),
(23, 10, 2, 15.99),
(23, 7,  1, 39.99),
(24, 3,  1, 49.99),
(25, 17, 1, 74.99),
(25, 18, 1, 12.99),
(26, 25, 1, 25.99),
(26, 24, 2, 16.99),
(27, 1,  1, 24.99),
(28, 4,  1, 129.99),
(29, 11, 1, 22.50),
(29, 15, 1, 34.99),
(30, 20, 2, 9.99),
(30, 16, 1, 21.99),
(31, 9,  1, 44.99),
(32, 26, 1, 39.99),
(32, 30, 1, 13.99),
(33, 19, 1, 89.95),
(34, 8,  1, 59.99),
(35, 22, 3, 14.99),
(36, 6,  1, 29.99),
(36, 10, 1, 15.99),
(37, 14, 1, 189.00),
(38, 23, 1, 31.50),
(38, 21, 1, 27.99),
(39, 2,  2, 19.99),
(40, 29, 1, 42.99),
(41, 27, 1, 17.99),
(41, 28, 1, 29.99),
(42, 13, 2, 11.49),
(42, 12, 1, 8.99),
(43, 3,  1, 49.99),
(43, 1,  1, 24.99),
(44, 7,  1, 39.99),
(45, 16, 2, 21.99),
(46, 18, 1, 12.99),
(46, 20, 1, 9.99),
(47, 5,  1, 79.99),
(48, 25, 1, 25.99),
(49, 4,  1, 129.99),
(50, 17, 1, 74.99);

INSERT INTO Order_History (OHID, OID, CompletedDate, RefundAmount) VALUES
(1,  1,  '2026-01-10', 0),
(2,  2,  '2026-01-17', 0),
(3,  3,  '2026-01-25', 0),
(4,  4,  '2026-02-08', 0),
(5,  5,  '2026-02-20', 79.99),
(6,  6,  '2026-03-04', 0),
(7,  7,  '2026-03-14', 0),
(8,  8,  '2026-03-20', 189.00),
(9,  9,  '2026-04-07', 0),
(10, 10, '2026-04-20', 0),
(11, 11, '2026-05-11', 0),
(12, 12, '2026-05-27', 0),
(13, 13, '2026-06-15', 0),
(14, 14, '2026-07-05', 74.99),
(15, 15, '2026-07-19', 0),
(16, 16, '2026-08-06', 0),
(21, 21, '2026-01-13', 0),
(22, 22, '2026-02-04', 0),
(23, 23, '2026-02-14', 0),
(24, 24, '2026-02-27', 49.99),
(25, 25, '2026-03-08', 0),
(26, 26, '2026-03-30', 0),
(27, 27, '2026-04-13', 0),
(28, 28, '2026-05-02', 129.99),
(29, 29, '2026-05-18', 0),
(30, 30, '2026-06-04', 0),
(31, 31, '2026-06-09', 0),
(32, 32, '2026-06-24', 0),
(33, 33, '2026-07-07', 0),
(34, 34, '2026-07-26', 59.99),
(35, 35, '2026-08-16', 0),
(36, 36, '2026-08-30', 0),
(37, 37, '2026-09-07', 0),
(38, 38, '2026-09-22', 0),
(39, 39, '2026-10-10', 0),
(40, 40, '2026-10-19', 42.99),
(41, 41, '2026-11-03', 0),
(42, 42, '2026-11-09', 0),
(43, 43, '2026-11-17', 0);

INSERT INTO Review (RID, CID, PID, Rating, Comment, ReviewDate) VALUES
(1,  1,  1,  5, 'Works great and the battery lasts forever', '2026-01-20'),
(2,  2,  4,  5, 'Amazing sound quality',                     '2026-01-28'),
(3,  3,  6,  4, 'Heats evenly and is easy to clean',         '2026-02-05'),
(4,  4,  8,  3, 'Works fine but a little loud',              '2026-02-20'),
(5,  6,  16, 4, 'Good grip and thick enough',                '2026-03-15'),
(6,  9,  9,  5, 'Blends smoothies perfectly',                '2026-04-20'),
(7,  10, 19, 3, 'Fits a bit small',                          '2026-05-02'),
(8,  11, 22, 2, 'The scent was too weak',                    '2026-05-25'),
(9,  13, 21, 5, 'Very soft and warm',                        '2026-06-25'),
(10, 15, 28, 4, 'Fun for the whole family',                  '2026-08-01'),
(11, 21, 2,  4, 'Charges fast and the cable is sturdy',      '2026-01-22'),
(12, 22, 5,  5, 'Great typing feel',                         '2026-02-12'),
(13, 23, 7,  5, 'Very sharp and well balanced',              '2026-02-24'),
(14, 25, 17, 4, 'Solid weights and a comfortable handle',    '2026-03-18'),
(15, 26, 24, 3, 'Look nice but feel a little flimsy',        '2026-04-05'),
(16, 29, 15, 4, 'Big enough for the whole office',           '2026-05-28'),
(17, 30, 16, 5, 'Great grip',                                '2026-06-12'),
(18, 31, 9,  2, 'Motor stopped working after a month',       '2026-06-20'),
(19, 32, 26, 5, 'My kids loved it',                          '2026-07-01'),
(20, 33, 19, 4, 'Comfortable for long runs',                 '2026-07-18'),
(21, 35, 22, 3, 'Pleasant smell but burns fast',             '2026-08-25'),
(22, 37, 14, 5, 'Best chair I have owned',                   '2026-09-18'),
(23, 38, 23, 4, 'Looks great on the wall',                   '2026-10-02'),
(24, 41, 27, 5, 'Fun puzzle, pieces fit well',               '2026-11-12'),
(25, 42, 13, 4, 'Good paper quality',                        '2026-11-18');

SELECT 'Supplier' AS table_name, COUNT(*) AS row_count FROM Supplier
UNION ALL SELECT 'Warehouse',     COUNT(*) FROM Warehouse
UNION ALL SELECT 'Product',       COUNT(*) FROM Product
UNION ALL SELECT 'Stocks',        COUNT(*) FROM Stocks
UNION ALL SELECT 'Employee',      COUNT(*) FROM Employee
UNION ALL SELECT 'Manager',       COUNT(*) FROM Manager
UNION ALL SELECT 'Worker',        COUNT(*) FROM Worker
UNION ALL SELECT 'Customer',      COUNT(*) FROM Customer
UNION ALL SELECT 'Orders',        COUNT(*) FROM Orders
UNION ALL SELECT 'Order_Item',    COUNT(*) FROM Order_Item
UNION ALL SELECT 'Order_History', COUNT(*) FROM Order_History
UNION ALL SELECT 'Review',        COUNT(*) FROM Review;




#triggerfeature


USE store_db;

DROP TRIGGER IF EXISTS check_review_purchase;

DELIMITER $$

CREATE TRIGGER check_review_purchase
BEFORE INSERT ON Review
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1
                   FROM Orders o
                   JOIN Order_Item oi ON oi.OID = o.OID
                   WHERE o.CID = NEW.CID
                     AND oi.PID = NEW.PID
                     AND o.Status = 'Delivered') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer can only review a product from a delivered order';
    END IF;
END$$

DELIMITER ;

SHOW TRIGGERS;

DELETE FROM Review WHERE RID = 100;
SELECT * FROM Review WHERE RID = 100;

INSERT INTO Review (RID, CID, PID, Rating, Comment, ReviewDate)
VALUES (100, 1, 30, 5, 'Test review', '2026-12-01');

INSERT INTO Review (RID, CID, PID, Rating, Comment, ReviewDate)
VALUES (100, 7, 26, 4, 'Great set', '2026-03-20');



#queries
USE store_db;

-- 1. Order total: How much each customer has spent in total (excluding cancelled orders)
SELECT
    c.CID,
    c.Name AS CustomerName,
    COUNT(DISTINCT o.OID) AS OrderCount,
    ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS TotalSpent
FROM Customer c
INNER JOIN Orders o
    ON c.CID = o.CID
INNER JOIN Order_Item oi
    ON o.OID = oi.OID
WHERE o.Status <> 'Cancelled'
GROUP BY c.CID, c.Name
ORDER BY TotalSpent DESC;

-- 2. Workers & Managers: Which warehouse workers report to which managers, and at which warehouse do they work?
SELECT
    e_worker.EID AS WorkerID,
    e_worker.Name AS WorkerName,
    w.Position,
    e_mgr.EID AS ManagerID,
    e_mgr.Name AS ManagerName,
    m.Department,
    wh.WID AS WarehouseID,
    wh.Name AS WarehouseName,
    wh.City AS WarehouseCity
FROM Worker w
INNER JOIN Employee e_worker
    ON w.EID = e_worker.EID
LEFT JOIN Manager m
    ON w.ManagerID = m.EID
LEFT JOIN Employee e_mgr
    ON m.EID = e_mgr.EID
INNER JOIN Warehouse wh
    ON e_worker.WID = wh.WID
ORDER BY wh.Name, m.Department, e_worker.Name;

-- 3. Warehouse Inventory Value: What is the total retail value of stock currently held in each warehouse?
SELECT
    w.WID,
    w.Name AS WarehouseName,
    w.City,
    SUM(s.Quantity) AS TotalUnits,
    ROUND(SUM(s.Quantity * p.Price), 2) AS InventoryRetailValue
FROM Warehouse w
INNER JOIN Stocks s
    ON w.WID = s.WID
INNER JOIN Product p
    ON s.PID = p.PID
GROUP BY w.WID, w.Name, w.City
ORDER BY InventoryRetailValue DESC;



#index -- order total 


USE store_db;


EXPLAIN
SELECT
    c.CID,
    c.Name AS CustomerName,
    COUNT(DISTINCT o.OID) AS OrderCount,
    ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS TotalSpent
FROM Customer c
INNER JOIN Orders o
    ON c.CID = o.CID
INNER JOIN Order_Item oi
    ON o.OID = oi.OID
WHERE o.Status <> 'Cancelled'
GROUP BY c.CID, c.Name
ORDER BY TotalSpent DESC;


CREATE INDEX idx_orders_status_cid_oid
    ON Orders (Status, CID, OID);