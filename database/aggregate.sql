-- =========================
-- DROP TABLES
-- =========================
DROP TABLE IF EXISTS Post_Image CASCADE;
DROP TABLE IF EXISTS Post CASCADE;
DROP TABLE IF EXISTS Review_Rating CASCADE;
DROP TABLE IF EXISTS Review CASCADE;
DROP TABLE IF EXISTS Payment CASCADE;
DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS Gig_Image CASCADE;
DROP TABLE IF EXISTS Gig_Tier CASCADE;
DROP TABLE IF EXISTS Gig_Tag CASCADE;
DROP TABLE IF EXISTS Tag CASCADE;
DROP TABLE IF EXISTS Gig CASCADE;
DROP TABLE IF EXISTS Category CASCADE;
DROP TABLE IF EXISTS User_Skill CASCADE;
DROP TABLE IF EXISTS Skill CASCADE;
DROP TABLE IF EXISTS Profile CASCADE;
DROP TABLE IF EXISTS Users CASCADE;
DROP FUNCTION IF EXISTS get_seller_rating(INT) CASCADE;
DROP FUNCTION IF EXISTS get_total_earnings(INT) CASCADE;

DROP PROCEDURE IF EXISTS place_order(INT, INT) CASCADE;
DROP PROCEDURE IF EXISTS create_gig(INT, INT, TEXT, TEXT) CASCADE;
DROP PROCEDURE IF EXISTS analyze_sellers() CASCADE;

-- =========================
-- TABLES
-- =========================

CREATE TABLE Users (
    user_id INT PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE Profile (
    user_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    bio TEXT,
    profile_image_url VARCHAR(255) DEFAULT 'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg',
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Skill (
    skill_id INT PRIMARY KEY,
    skill_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE User_Skill (
    user_id INT,
    skill_id INT,
    PRIMARY KEY (user_id, skill_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Gig (
    gig_id INT PRIMARY KEY,
    seller_id INT,
    category_id INT,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL,
    FOREIGN KEY (seller_id) REFERENCES Users(user_id),
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Tag (
    tag_id INT PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Gig_Tag (
    gig_id INT,
    tag_id INT,
    PRIMARY KEY (gig_id, tag_id),
    FOREIGN KEY (gig_id) REFERENCES Gig(gig_id),
    FOREIGN KEY (tag_id) REFERENCES Tag(tag_id)
);

CREATE TABLE Gig_Tier (
    tier_id INT PRIMARY KEY,
    gig_id INT,
    name VARCHAR(20) CHECK (name IN ('Basic','Standard','Premium')),
    price DECIMAL(10,2) NOT NULL,
    delivery_days INT NOT NULL,
    revision_limit INT NOT NULL,
    FOREIGN KEY (gig_id) REFERENCES Gig(gig_id)
);

CREATE TABLE Gig_Image (
    image_id INT PRIMARY KEY,
    gig_id INT,
    image_url VARCHAR(255) NOT NULL,
    FOREIGN KEY (gig_id) REFERENCES Gig(gig_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    buyer_id INT,
    seller_id INT,
    tier_id INT,
    status VARCHAR(20) CHECK (status IN ('Pending','Active','Delivered','Completed','Cancelled')),
    order_date TIMESTAMP NOT NULL,
    deadline TIMESTAMP,
    FOREIGN KEY (buyer_id) REFERENCES Users(user_id),
    FOREIGN KEY (seller_id) REFERENCES Users(user_id),
    FOREIGN KEY (tier_id) REFERENCES Gig_Tier(tier_id)
);

CREATE TABLE Payment (
    payment_id INT PRIMARY KEY,
    order_id INT UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    platform_fee DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) CHECK (status IN ('Pending','Completed','Failed')),
    payment_date TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

CREATE TABLE Review (
    review_id INT PRIMARY KEY,
    order_id INT UNIQUE,
    reviewer_id INT,
    reviewee_id INT,
    comment TEXT,
    created_at TIMESTAMP NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (reviewer_id) REFERENCES Users(user_id),
    FOREIGN KEY (reviewee_id) REFERENCES Users(user_id)
);

CREATE TABLE Review_Rating (
    review_id INT,
    category VARCHAR(50),
    rating_value INT CHECK (rating_value BETWEEN 1 AND 5),
    PRIMARY KEY (review_id, category),
    FOREIGN KEY (review_id) REFERENCES Review(review_id)
);

CREATE TABLE Post (
    post_id INT PRIMARY KEY,
    user_id INT,
    content_text TEXT,
    created_at TIMESTAMP NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Post_Image (
    image_id INT PRIMARY KEY,
    post_id INT,
    image_url VARCHAR(255) NOT NULL,
    FOREIGN KEY (post_id) REFERENCES Post(post_id)
);

-- =========================
-- INDEXES
-- =========================

CREATE INDEX idx_users_email ON Users(email);
CREATE INDEX idx_orders_seller ON Orders(seller_id);
CREATE INDEX idx_payment_order ON Payment(order_id);

-- =========================
-- FUNCTIONS
-- =========================

CREATE OR REPLACE FUNCTION get_seller_rating(p_seller_id INT)
RETURNS DECIMAL AS $$
DECLARE avg_rating DECIMAL;
BEGIN
    SELECT AVG(r.rating_value)
    INTO avg_rating
    FROM Review_Rating r
    JOIN Review rv ON r.review_id = rv.review_id
    WHERE rv.reviewee_id = p_seller_id;

    RETURN COALESCE(avg_rating,0);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_total_earnings(p_user INT)
RETURNS DECIMAL AS $$
DECLARE total DECIMAL;
BEGIN
    SELECT COALESCE(SUM(amount - platform_fee),0)
    INTO total
    FROM Payment p
    JOIN Orders o ON p.order_id = o.order_id
    WHERE o.seller_id = p_user;

    RETURN total;
END;
$$ LANGUAGE plpgsql;

-- =========================
-- TRIGGERS
-- =========================

-- Payment check
CREATE OR REPLACE FUNCTION check_payment_before_activation()
RETURNS TRIGGER AS $$
DECLARE v_status VARCHAR(20);
BEGIN
    IF NEW.status = 'Active' THEN
        SELECT status INTO v_status FROM Payment WHERE order_id = NEW.order_id;
        IF v_status IS NULL OR v_status != 'Completed' THEN
            RAISE EXCEPTION 'Payment required';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_payment_check
BEFORE UPDATE ON Orders
FOR EACH ROW
EXECUTE FUNCTION check_payment_before_activation();

-- Auto payment creation
CREATE OR REPLACE FUNCTION auto_create_payment()
RETURNS TRIGGER AS $$
DECLARE v_price DECIMAL;
BEGIN
    SELECT price INTO v_price FROM Gig_Tier WHERE tier_id = NEW.tier_id;

    INSERT INTO Payment VALUES (
        NEW.order_id,
        NEW.order_id,
        v_price,
        v_price * 0.1,
        'Pending',
        NOW()
    );

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auto_payment
AFTER INSERT ON Orders
FOR EACH ROW
EXECUTE FUNCTION auto_create_payment();

-- Review validation
CREATE OR REPLACE FUNCTION validate_review()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.reviewer_id = NEW.reviewee_id THEN
        RAISE EXCEPTION 'Cannot review yourself';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_review_validation
BEFORE INSERT ON Review
FOR EACH ROW
EXECUTE FUNCTION validate_review();

-- =========================
-- PROCEDURES
-- =========================

-- Place order
CREATE OR REPLACE PROCEDURE place_order(p_buyer_id INT, p_tier_id INT)
LANGUAGE plpgsql
AS $$
DECLARE v_seller_id INT;
DECLARE v_price DECIMAL;
DECLARE v_order_id INT;
BEGIN
    SELECT g.seller_id, gt.price INTO v_seller_id, v_price
    FROM Gig_Tier gt
    JOIN Gig g ON gt.gig_id = g.gig_id
    WHERE gt.tier_id = p_tier_id;

    SELECT COALESCE(MAX(order_id),0)+1 INTO v_order_id FROM Orders;

    INSERT INTO Orders VALUES (
        v_order_id,
        p_buyer_id,
        v_seller_id,
        p_tier_id,
        'Pending',
        NOW(),
        NOW() + INTERVAL '3 days'
    );
END;
$$;

-- Create gig
CREATE OR REPLACE PROCEDURE create_gig(
    p_seller_id INT,
    p_category_id INT,
    p_title TEXT,
    p_description TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE v_gig_id INT;
BEGIN
    SELECT COALESCE(MAX(gig_id),0)+1 INTO v_gig_id FROM Gig;

    INSERT INTO Gig VALUES (
        v_gig_id,
        p_seller_id,
        p_category_id,
        p_title,
        p_description,
        NOW()
    );

    INSERT INTO Gig_Tier VALUES (
        v_gig_id,
        v_gig_id,
        'Basic',
        50,
        3,
        1
    );
END;
$$;

-- Cursor-based analysis
CREATE OR REPLACE PROCEDURE analyze_sellers()
LANGUAGE plpgsql
AS $$
DECLARE rec RECORD;
DECLARE total_orders INT;
BEGIN
    FOR rec IN SELECT user_id FROM Users LOOP
        SELECT COUNT(*) INTO total_orders FROM Orders WHERE seller_id = rec.user_id;

        IF total_orders > 2 THEN
            RAISE NOTICE 'Top seller: % (% orders)', rec.user_id, total_orders;
        END IF;
    END LOOP;
END;
$$;

-- =========================
-- VIEWS
-- =========================

CREATE VIEW Seller_Dashboard AS
SELECT 
    u.user_id,
    p.name,
    COUNT(o.order_id) AS total_orders,
    SUM(pay.amount - pay.platform_fee) AS earnings
FROM Users u
JOIN Profile p ON u.user_id = p.user_id
LEFT JOIN Orders o ON u.user_id = o.seller_id
LEFT JOIN Payment pay ON o.order_id = pay.order_id
GROUP BY u.user_id, p.name;

CREATE VIEW Gig_Overview AS
SELECT 
    g.gig_id,
    g.title,
    c.name AS category,
    u.user_id AS seller_id,
    p.name AS seller_name,
    COUNT(o.order_id) AS total_orders
FROM Gig g
JOIN Category c ON g.category_id = c.category_id
JOIN Users u ON g.seller_id = u.user_id
JOIN Profile p ON u.user_id = p.user_id
LEFT JOIN Gig_Tier gt ON g.gig_id = gt.gig_id
LEFT JOIN Orders o ON gt.tier_id = o.tier_id
GROUP BY g.gig_id, g.title, c.name, u.user_id, p.name;