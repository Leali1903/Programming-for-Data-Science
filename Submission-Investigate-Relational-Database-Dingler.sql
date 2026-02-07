-- QUESTION SET #1
/* Create a query that lists each movie, the film category it is classified in, 
and the number of times it has been rented out. FIRST 10 ENTRIES USED FOR SLIDE 1*/

SSELECT f.title AS movie, 
    c.name AS category, 
    count(r.rental_id) AS movie_rental
FROM film f
JOIN film_category fc
    ON fc.film_id = f.film_id
JOIN inventory i
    ON i.film_id = f.film_id
FULL OUTER JOIN rental r
    ON r.inventory_id = i.inventory_id
JOIN category c
    ON fc.category_id = c.category_id
WHERE c.name = 'Animation' 
    OR c.name = 'Children' 
    OR c.name = 'Classics' 
    OR c.name = 'Comedy' 
    OR c.name = 'Family' 
    OR c.name = 'Music'
GROUP BY f.title, 
    c.name
ORDER BY 3 DESC;


-- QUESTIONS #2 
/* Q1: Write a query that returns the store ID for the store, the year and month and the number of rental orders each store 
has fulfilled for that month. Your table should include a column for each of the following: year, month, store ID and 
count of rental orders fulfilled during that month.*/ 

SELECT 
    EXTRACT(YEAR FROM r.rental_date) AS rental_year,
    EXTRACT(MONTH FROM r.rental_date) AS rental_month,
    s.store_id,
    COUNT(r.rental_id) AS monthly_rentals
FROM store s
JOIN staff st 
    ON s.store_id = st.store_id
JOIN rental r 
    ON r.staff_id = st.staff_id
GROUP BY 
    EXTRACT(YEAR FROM r.rental_date),
    EXTRACT(MONTH FROM r.rental_date),
    s.store_id
ORDER BY 
    rental_year,
    rental_month,
    s.store_id;


/* Q2:  Can you write a query to capture the customer name, month and year of payment, and total payment amount for each month 
by these top 10 paying customers? USED FOR SLIDE 3*/ 

SELECT date_trunc('month', p.payment_date) AS date_month, 
    concat(c.first_name, ' ', c.last_name) AS customer, 
    COUNT(p.payment_id) AS payments_per_month, 
    SUM(p.amount) AS paid_per_month
FROM payment p
JOIN customer c
ON c.customer_id = p.customer_id
WHERE c.customer_id in 
    (SELECT customer_id
        FROM payment
        GROUP BY customer_id
        ORDER BY  SUM(amount) DESC
        LIMIT 10)
GROUP BY date_trunc('month', p.payment_date), 
    c.customer_id
ORDER BY 2, 1;

/* Finally, for each of these top 10 paying customers, find out the difference across their monthly payments during 2007. 
Please go ahead and write a query to compare the payment amounts in each successive month. USED FOR SLIDE 4*/ 

-- for Ana Bradley
SELECT date_trunc('month', p.payment_date) AS date_month, 
    concat(c.first_name, ' ', c.last_name) AS customer, 
    COUNT(p.payment_id) AS payments_per_month, 
    SUM(p.amount) AS paid_per_month, 
    SUM(p.amount)-LAG(SUM(p.amount)) 
        OVER (ORDER BY c.customer_id, date_trunc('month', p.payment_date)) 
        AS lag_difference
FROM payment p
JOIN customer c
    ON c.customer_id = p.customer_id
WHERE c.customer_id in 
    (SELECT customer_id
        FROM payment
        GROUP BY customer_id
        ORDER BY  SUM(amount) DESC
        LIMIT 10) 
    AND c.last_name = 'Bradley'
GROUP BY date_trunc('month', p.payment_date), 
    c.customer_id
ORDER BY 2, 1;

