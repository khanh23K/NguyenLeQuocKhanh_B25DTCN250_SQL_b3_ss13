USE ss13;
CREATE TABLE Medicines (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0
);

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(10,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Medicines(medicine_name, price, stock)
VALUES
('Paracetamol', 10000, 100),
('Amoxicillin', 20000, 50);

-- Tạo Trigger
DELIMITER //

CREATE TRIGGER trg_log_price_changes
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    IF OLD.price <> NEW.price THEN
        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TĂNG GIÁ',
                NEW.price - OLD.price
            );

        -- Giảm giá
        ELSE

            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference_amount
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIẢM GIÁ',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = 15000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

SELECT * FROM Price_Changes_Log;

SELECT * FROM Medicines;