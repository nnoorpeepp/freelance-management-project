-- /
-- DROP TABLES
-- /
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

-- /
-- TABLES
-- /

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

-- /
-- INDEXES
-- /

CREATE INDEX idx_users_email ON Users(email);
CREATE INDEX idx_orders_seller ON Orders(seller_id);
CREATE INDEX idx_payment_order ON Payment(order_id);

-- /
-- FUNCTIONS
-- /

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


-- TRIGGERS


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


-- PROCEDURES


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

-- /
-- VIEWS
-- /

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



-- /
-- USERS
-- /

INSERT INTO Users VALUES
(1,'alice@example.com','pass',NOW()),
(2,'bob@example.com','pass',NOW()),
(3,'charlie@example.com','pass',NOW()),
(4,'david@example.com','pass',NOW()),
(5,'emma@example.com','pass',NOW()),
(6,'frank@example.com','pass',NOW()),
(7,'grace@example.com','pass',NOW()),
(8,'henry@example.com','pass',NOW()),
(9,'isabella@example.com','pass',NOW()),
(10,'jack@example.com','pass',NOW()),
(11,'karen@example.com','pass',NOW()),
(12,'leo@example.com','pass',NOW()),
(13,'mia@example.com','pass',NOW()),
(14,'noah@example.com','pass',NOW()),
(15,'olivia@example.com','pass',NOW()),
(16,'paul@example.com','pass',NOW()),
(17,'quinn@example.com','pass',NOW()),
(18,'ryan@example.com','pass',NOW()),
(19,'sophia@example.com','pass',NOW()),
(20,'tom@example.com','pass',NOW());

-- /
-- PROFILe
-- /

INSERT INTO Profile VALUES
(1,'Alice','Designer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(2,'Bob','Developer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(3,'Charlie','Writer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(4,'David','Backend Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(5,'Emma','UI Designer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(6,'Frank','DevOps','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(7,'Grace','Logo Designer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(8,'Henry','Frontend Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(9,'Isabella','Content Creator','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(10,'Jack','SEO Expert','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(11,'Karen','Illustrator','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(12,'Leo','AI Developer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(13,'Mia','Copywriter','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(14,'Noah','Full Stack Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(15,'Olivia','Brand Designer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(16,'Paul','Tester','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(17,'Quinn','Marketing','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(18,'Ryan','Cloud Engineer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(19,'Sophia','Content Strategist','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(20,'Tom','Backend Engineer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- /
-- SKILLS
-- /

INSERT INTO Skill VALUES
(1,'Photoshop'),
(2,'Illustrator'),
(3,'Python'),
(4,'React'),
(5,'SEO'),
(6,'AWS'),
(7,'NodeJS'),
(8,'Figma'),
(9,'Writing'),
(10,'Marketing');

-- /
-- USER_SKILL
-- /

INSERT INTO User_Skill VALUES
(1,1),(1,2),
(2,3),(2,4),
(3,9),
(4,3),(4,7),
(5,8),
(6,6),
(7,1),
(8,4),
(9,9),
(10,5),
(11,2),
(12,3),
(13,9),
(14,3),(14,4),
(15,8),
(16,3),
(17,10),
(18,6),
(19,9),
(20,3);

-- /
-- CATEGORY
-- /

INSERT INTO Category VALUES
(1,'Graphics'),
(2,'Programming'),
(3,'Writing'),
(4,'Marketing');

-- /
-- TAG
-- /

INSERT INTO Tag VALUES
(1,'Fast'),
(2,'Professional'),
(3,'Responsive'),
(4,'SEO'),
(5,'Creative');

-- /
-- GIG
-- /

INSERT INTO Gig VALUES
(1,1,1,'Logo Design','Creative logo design',NOW()),
(2,2,2,'Web Development','Modern web apps',NOW()),
(3,3,3,'Blog Writing','SEO blogs',NOW()),
(4,5,1,'UI Design','Modern UI',NOW()),
(5,10,4,'SEO Service','Rank higher',NOW());

-- /
-- GIG_TAG
-- /

INSERT INTO Gig_Tag VALUES
(1,5),(1,2),
(2,3),(2,1),
(3,4),
(4,5),
(5,4),(5,2);

-- /
-- GIG_TIER
-- /

INSERT INTO Gig_Tier VALUES
(1,1,'Basic',50,2,1),
(2,1,'Premium',100,3,3),
(3,2,'Basic',200,5,2),
(4,3,'Basic',30,2,1),
(5,4,'Basic',80,3,1),
(6,5,'Basic',120,4,2);

-- /
-- GIG_IMAGE (UPDATED)
-- /

INSERT INTO Gig_Image VALUES
(1,1,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(2,2,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(3,3,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- /
-- ORDERS
-- /

INSERT INTO Orders VALUES
(1,3,1,1,'Completed',NOW(),NOW()),
(2,4,2,3,'Active',NOW(),NOW()),
(3,5,3,4,'Completed',NOW(),NOW()),
(4,6,5,5,'Completed',NOW(),NOW());




-- /
-- REVIEW
-- /

INSERT INTO Review VALUES
(1,1,3,1,'Great work!',NOW()),
(2,3,5,3,'Excellent!',NOW());

-- /
-- REVIEW_RATING
-- /

INSERT INTO Review_Rating VALUES
(1,'Quality',5),
(1,'Speed',4),
(2,'Quality',5),
(2,'Communication',5);

-- /
-- POSTS
-- /

INSERT INTO Post VALUES
(1,1,'Check my new design!',NOW()),
(2,2,'Built a new app!',NOW());

-- /
-- POST_IMAGE (UPDATED)
-- /

INSERT INTO Post_Image VALUES
(1,1,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(2,2,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');


-- /
-- USERS (21–30)
-- /
INSERT INTO Users VALUES
(21,'user21@example.com','pass',NOW()),
(22,'user22@example.com','pass',NOW()),
(23,'user23@example.com','pass',NOW()),
(24,'user24@example.com','pass',NOW()),
(25,'user25@example.com','pass',NOW()),
(26,'user26@example.com','pass',NOW()),
(27,'user27@example.com','pass',NOW()),
(28,'user28@example.com','pass',NOW()),
(29,'user29@example.com','pass',NOW()),
(30,'user30@example.com','pass',NOW());

-- /
-- PROFILE
-- /
INSERT INTO Profile VALUES
(21,'Ava','UI/UX Expert','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(22,'Ethan','Backend Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(23,'Liam','Content Writer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(24,'Zoe','Brand Designer','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(25,'Lucas','Full Stack','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(26,'Mason','SEO Expert','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(27,'Ella','Illustrator','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(28,'James','React Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(29,'Aria','Copywriter','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(30,'Logan','Cloud Dev','https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- /
-- NEW SKILLS (11–15)
-- /
INSERT INTO Skill VALUES
(11,'Docker'),
(12,'Kubernetes'),
(13,'NextJS'),
(14,'Video Editing'),
(15,'UI Animation');

-- /
-- USER_SKILL
-- /
INSERT INTO User_Skill VALUES
(21,8),(21,15),
(22,3),(22,11),
(23,9),
(24,2),
(25,3),(25,13),
(26,5),
(27,1),
(28,4),(28,13),
(29,9),
(30,6),(30,12);

-- /
-- NEW TAGS (6–8)
-- /
INSERT INTO Tag VALUES
(6,'Modern'),
(7,'High Quality'),
(8,'Quick Delivery');

-- /
-- GIGS (6–10)
-- /
INSERT INTO Gig VALUES
(6,21,1,'App UI Design','Mobile UI design',NOW()),
(7,22,2,'API Development','Secure REST APIs',NOW()),
(8,23,3,'Article Writing','Long-form content',NOW()),
(9,25,2,'Full Stack App','End-to-end apps',NOW()),
(10,26,4,'SEO Optimization','Improve rankings',NOW());

-- /
-- GIG_TAG
-- /
INSERT INTO Gig_Tag VALUES
(6,6),(6,2),
(7,7),(7,3),
(8,4),
(9,6),(9,3),
(10,8),(10,4);

-- /
-- GIG_TIER (7–12)
-- /
INSERT INTO Gig_Tier VALUES
(7,6,'Basic',70,2,1),
(8,7,'Basic',150,4,2),
(9,8,'Basic',40,2,1),
(10,9,'Basic',250,5,3),
(11,10,'Basic',100,3,2),
(12,10,'Premium',200,5,3);

-- /
-- GIG_IMAGE
-- /
INSERT INTO Gig_Image VALUES
(4,6,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(5,7,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(6,8,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(7,9,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(8,10,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- /
-- ORDERS (5–8)
-- /
INSERT INTO Orders VALUES
(5,2,21,7,'Completed',NOW(),NOW()),
(6,3,22,8,'Active',NOW(),NOW()),
(7,4,23,9,'Completed',NOW(),NOW()),
(8,5,25,10,'Completed',NOW(),NOW());

-- /
-- PAYMENT
-- /

UPDATE Payment SET status='Completed' WHERE order_id=1;
UPDATE Payment SET status='Completed' WHERE order_id=2;
UPDATE Payment SET status='Completed' WHERE order_id=4;
UPDATE Payment SET status='Completed' WHERE order_id=6;

-- /
-- REVIEWS (3–4)
-- /
INSERT INTO Review VALUES
(3,5,2,21,'Nice UI!',NOW()),
(4,7,4,23,'Great writing!',NOW());

-- /
-- REVIEW_RATING
-- /
INSERT INTO Review_Rating VALUES
(3,'Quality',5),
(3,'Speed',4),
(4,'Quality',5),
(4,'Communication',4);

-- /
-- POSTS
-- /
INSERT INTO Post VALUES
(3,21,'Just launched a UI project!',NOW()),
(4,22,'API completed!',NOW());

-- /
-- POST_IMAGE
-- /
INSERT INTO Post_Image VALUES
(3,3,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(4,4,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');