--top rated seller

SELECT u.user_id, p.name,
       AVG(rr.rating_value) AS avg_rating
FROM Users u
JOIN Profile p ON u.user_id = p.user_id
JOIN Review r ON u.user_id = r.reviewee_id
JOIN Review_Rating rr ON r.review_id = rr.review_id
GROUP BY u.user_id, p.name
ORDER BY avg_rating DESC;


--most popular gig
SELECT g.gig_id, g.title,
       COUNT(o.order_id) AS total_orders
FROM Gig g
JOIN Gig_Tier gt ON g.gig_id = gt.gig_id
JOIN Orders o ON gt.tier_id = o.tier_id
GROUP BY g.gig_id, g.title
ORDER BY total_orders DESC;

--seller earnings
SELECT u.user_id, p.name,
       SUM(pay.amount - pay.platform_fee) AS earnings
FROM Users u
JOIN Profile p ON u.user_id = p.user_id
JOIN Orders o ON u.user_id = o.seller_id
JOIN Payment pay ON o.order_id = pay.order_id
WHERE pay.status = 'Completed'
GROUP BY u.user_id, p.name;


-- avg reviewrating for each seller
SELECT u.user_id, p.name,
       AVG(rr.rating_value) AS avg_rating
FROM Users u
JOIN Profile p ON u.user_id = p.user_id
JOIN Review r ON u.user_id = r.reviewee_id
JOIN Review_Rating rr ON r.review_id = rr.review_id
GROUP BY u.user_id, p.name
ORDER BY avg_rating DESC;


-- active order for each seller
SELECT seller_id,
       COUNT(*) AS active_orders
FROM Orders
WHERE status = 'Active'
GROUP BY seller_id;