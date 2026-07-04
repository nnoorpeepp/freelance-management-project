-- =========================
-- USERS
-- =========================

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

-- =========================
-- PROFILE (UPDATED IMAGES)
-- =========================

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

-- =========================
-- SKILLS
-- =========================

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

-- =========================
-- USER_SKILL
-- =========================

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

-- =========================
-- CATEGORY
-- =========================

INSERT INTO Category VALUES
(1,'Graphics'),
(2,'Programming'),
(3,'Writing'),
(4,'Marketing');

-- =========================
-- TAG
-- =========================

INSERT INTO Tag VALUES
(1,'Fast'),
(2,'Professional'),
(3,'Responsive'),
(4,'SEO'),
(5,'Creative');

-- =========================
-- GIG
-- =========================

INSERT INTO Gig VALUES
(1,1,1,'Logo Design','Creative logo design',NOW()),
(2,2,2,'Web Development','Modern web apps',NOW()),
(3,3,3,'Blog Writing','SEO blogs',NOW()),
(4,5,1,'UI Design','Modern UI',NOW()),
(5,10,4,'SEO Service','Rank higher',NOW());

-- =========================
-- GIG_TAG
-- =========================

INSERT INTO Gig_Tag VALUES
(1,5),(1,2),
(2,3),(2,1),
(3,4),
(4,5),
(5,4),(5,2);

-- =========================
-- GIG_TIER
-- =========================

INSERT INTO Gig_Tier VALUES
(1,1,'Basic',50,2,1),
(2,1,'Premium',100,3,3),
(3,2,'Basic',200,5,2),
(4,3,'Basic',30,2,1),
(5,4,'Basic',80,3,1),
(6,5,'Basic',120,4,2);

-- =========================
-- GIG_IMAGE (UPDATED)
-- =========================

INSERT INTO Gig_Image VALUES
(1,1,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(2,2,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(3,3,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- =========================
-- ORDERS
-- =========================

INSERT INTO Orders VALUES
(1,3,1,1,'Completed',NOW(),NOW()),
(2,4,2,3,'Active',NOW(),NOW()),
(3,5,3,4,'Completed',NOW(),NOW()),
(4,6,5,5,'Completed',NOW(),NOW());

-- =========================
-- PAYMENT
-- =========================

INSERT INTO Payment VALUES
(1,1,50,5,'Completed',NOW()),
(2,2,200,20,'Completed',NOW()),
(3,3,30,3,'Completed',NOW()),
(4,4,80,8,'Completed',NOW());

-- =========================
-- REVIEW
-- =========================

INSERT INTO Review VALUES
(1,1,3,1,'Great work!',NOW()),
(2,3,5,3,'Excellent!',NOW());

-- =========================
-- REVIEW_RATING
-- =========================

INSERT INTO Review_Rating VALUES
(1,'Quality',5),
(1,'Speed',4),
(2,'Quality',5),
(2,'Communication',5);

-- =========================
-- POSTS
-- =========================

INSERT INTO Post VALUES
(1,1,'Check my new design!',NOW()),
(2,2,'Built a new app!',NOW());

-- =========================
-- POST_IMAGE (UPDATED)
-- =========================

INSERT INTO Post_Image VALUES
(1,1,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(2,2,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');


-- =========================
-- USERS (21–30)
-- =========================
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

-- =========================
-- PROFILE
-- =========================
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

-- =========================
-- NEW SKILLS (11–15)
-- =========================
INSERT INTO Skill VALUES
(11,'Docker'),
(12,'Kubernetes'),
(13,'NextJS'),
(14,'Video Editing'),
(15,'UI Animation');

-- =========================
-- USER_SKILL
-- =========================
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

-- =========================
-- NEW TAGS (6–8)
-- =========================
INSERT INTO Tag VALUES
(6,'Modern'),
(7,'High Quality'),
(8,'Quick Delivery');

-- =========================
-- GIGS (6–10)
-- =========================
INSERT INTO Gig VALUES
(6,21,1,'App UI Design','Mobile UI design',NOW()),
(7,22,2,'API Development','Secure REST APIs',NOW()),
(8,23,3,'Article Writing','Long-form content',NOW()),
(9,25,2,'Full Stack App','End-to-end apps',NOW()),
(10,26,4,'SEO Optimization','Improve rankings',NOW());

-- =========================
-- GIG_TAG
-- =========================
INSERT INTO Gig_Tag VALUES
(6,6),(6,2),
(7,7),(7,3),
(8,4),
(9,6),(9,3),
(10,8),(10,4);

-- =========================
-- GIG_TIER (7–12)
-- =========================
INSERT INTO Gig_Tier VALUES
(7,6,'Basic',70,2,1),
(8,7,'Basic',150,4,2),
(9,8,'Basic',40,2,1),
(10,9,'Basic',250,5,3),
(11,10,'Basic',100,3,2),
(12,10,'Premium',200,5,3);

-- =========================
-- GIG_IMAGE
-- =========================
INSERT INTO Gig_Image VALUES
(4,6,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(5,7,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(6,8,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(7,9,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(8,10,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');

-- =========================
-- ORDERS (5–8)
-- =========================
INSERT INTO Orders VALUES
(5,2,21,7,'Completed',NOW(),NOW()),
(6,3,22,8,'Active',NOW(),NOW()),
(7,4,23,9,'Completed',NOW(),NOW()),
(8,5,25,10,'Completed',NOW(),NOW());

-- =========================
-- PAYMENT
-- =========================
INSERT INTO Payment VALUES
(5,5,70,7,'Completed',NOW()),
(6,6,150,15,'Completed',NOW()),
(7,7,40,4,'Completed',NOW()),
(8,8,250,25,'Completed',NOW());

-- =========================
-- REVIEWS (3–4)
-- =========================
INSERT INTO Review VALUES
(3,5,2,21,'Nice UI!',NOW()),
(4,7,4,23,'Great writing!',NOW());

-- =========================
-- REVIEW_RATING
-- =========================
INSERT INTO Review_Rating VALUES
(3,'Quality',5),
(3,'Speed',4),
(4,'Quality',5),
(4,'Communication',4);

-- =========================
-- POSTS
-- =========================
INSERT INTO Post VALUES
(3,21,'Just launched a UI project!',NOW()),
(4,22,'API completed!',NOW());

-- =========================
-- POST_IMAGE
-- =========================
INSERT INTO Post_Image VALUES
(3,3,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg'),
(4,4,'https://images.pexels.com/photos/31284696/pexels-photo-31284696.jpeg');