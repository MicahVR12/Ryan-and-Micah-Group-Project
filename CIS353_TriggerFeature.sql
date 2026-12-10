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