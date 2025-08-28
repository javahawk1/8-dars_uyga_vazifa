
CREATE DATABASE dars_6;

USE dars_6;

CREATE TABLE user (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT false,
    role ENUM('admin', 'moderator', 'user') DEFAULT 'user',
    address VARCHAR(100)
);

CREATE TABLE district (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50)
);

CREATE TABLE shop (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    owner_id BIGINT NOT NULL,
    phone_number VARCHAR(50),
    district_id BIGINT NOT NULL,
    address VARCHAR(100) NOT NULL,
    location VARCHAR(255),
    FOREIGN KEY (owner_id) REFERENCES user(id),
    FOREIGN KEY (district_id) REFERENCES district(id)
);

CREATE TABLE tool (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    tool_price DECIMAL(10, 2)
);

CREATE TABLE shop_tool (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    shop_id BIGINT NOT NULL,
    tool_id BIGINT NOT NULL,
    rent_price DECIMAL(10, 2),
    FOREIGN KEY (shop_id) REFERENCES shop(id),
    FOREIGN KEY (tool_id) REFERENCES tool(id)
);

CREATE TABLE client_order (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    client_id BIGINT NOT NULL,
    shop_tool_id BIGINT NOT NULL,
    order_date DATE NOT NULL,
    period BIGINT NOT NULL,
    total_price DECIMAL(10, 2),
    FOREIGN KEY (client_id) REFERENCES user(id),
    FOREIGN KEY (shop_tool_id) REFERENCES shop_tool(id)
);

CREATE TABLE admin (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    is_active BOOLEAN DEFAULT true,
    is_creator BOOLEAN DEFAULT false
);

-- Triger qoshish
DELIMITER $$

CREATE TRIGGER calculate_total_price_before_insert
BEFORE INSERT ON client_order
FOR EACH ROW
BEGIN
    DECLARE tool_rent_price DECIMAL(10, 2);
    
    SELECT rent_price INTO tool_rent_price 
    FROM shop_tool 
    WHERE id = NEW.shop_tool_id;
    
    IF tool_rent_price IS NOT NULL THEN
        SET NEW.total_price = NEW.period * tool_rent_price;
    ELSE
        SET NEW.total_price = 0;
    END IF;
END$$

DELIMITER ;


-- TEST QILISH
INSERT INTO user (name, phone_number, email, password, is_active) 
VALUES ('John Doe', '+998901234567', 'john@example.com', 'hashed_password', true);

INSERT INTO district (name) VALUES ('Yunusobod');

INSERT INTO shop (name, owner_id, phone_number, district_id, address)
VALUES ('Super Tool Shop', 1, '+998901234568', 1, 'Yunusobod 5-kvartal');

INSERT INTO tool (name, brand, description, tool_price)
VALUES ('Bolg\'a', 'Stanley', 'Professional bolg\'a', 150000);

INSERT INTO shop_tool (shop_id, tool_id, rent_price)
VALUES (1, 1, 25000);

INSERT INTO client_order (client_id, shop_tool_id, order_date, period)
VALUES (1, 1, '2024-01-15', 3);

SELECT * FROM client_order;

