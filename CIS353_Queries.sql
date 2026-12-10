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
