|--Q1. Holiday catalog shortlist (6 marks)

--1 and 2.
select product_name,model_year,list_price 
from production.products
where model_year between 2017 and 2018 and list_price between 500 and 2000
and product_name not like '%Frame%'
order by list_price desc
offset 20 rows  fetch 11 only

--3.
--order by gathers the new entries up into the fetching criteria so old new or random
--rows are not fetch when pagination via offset only rows respected by order of which
--they're added in db so query caller gets more meaningfull results. when using order by
--with pagination



--Q2. Unshipped orders and NULL logic (6 marks)
--order_status codes: 1 = Pending, 2 = Processing, 3 = Rejected, 4 = Completed.

--1.
select order_id, order_date, required_date, order_status,shipped_date
from sales.orders 
where shipped_date is null and 
order_status = 1 or order_status = 3
order by order_date asc

--2.
--its basically returing order statuses right. but catching stores apart from given constraint which
--is "1". because of order of execution matters we can rewrite the query via "in" which first simplifies
-- duplicacy of writting or statements multiple time over same properties secondly it solves
--order of execution issue and this time we get all stores with id "1" while respecting our
--order statuses which can be either "processing" or "pending"
SELECT order_id, store_id, order_status
FROM sales.orders as o
WHERE o.order_status in (1,2) AND o.store_id = 1;

--3.


--Q3. Order details and missing stock (8 marks)

--1.
select o.order_id, o.order_date,c.first_name + ' ' + c.last_name as customer_name,
s.store_name,st.first_name + ' ' + st.last_name as staff_name
from sales.customers as c
inner join sales.orders as o
on c.customer_id = o.customer_id
inner join sales.stores as s
on o.store_id = s.store_id
inner join sales.staffs as st
on o.staff_id = st.staff_id
order by o.order_date asc
--03218208355
--2.
select p.product_id, p.product_name, b.brand_name
from  production.products as p
inner join production.brands as b
on p.brand_id = b.brand_id
inner join production.stocks as s
on p.product_id = s.product_id
left join sales.stores as st
on st.store_id = s.store_id

--3.

--Section B: Intermediate (40 marks)
--Q4. Brand portfolio summary (10 marks)

For each brand, return brand_name, the number of products as product_count, the average list price as avg_price (rounded to 2 decimals), and the most expensive price as max_price. (4)

--1.
select count(p.product_id) as product_count, b.brand_name,
avg (oi.list_price ) as avg_price 
,max(oi.list_price) as max_price --Decimals(1,2) 
from  production.products as p
inner join production.brands as b
on p.brand_id = b.brand_id
inner join sales.order_items as oi
on p.product_id = oi.order_id
group by p.product_id,b.brand_name

--2.
select top 10 b.brand_name, avg (oi.list_price) as avg_price 
from  production.products as p
inner join production.brands as b
on p.brand_id = b.brand_id
inner join sales.order_items as oi
on p.product_id = oi.order_id
group by b.brand_name
having avg (oi.list_price) > 1000
order by avg_price desc

--3.


--Q5. Store revenue by year (10 marks)

--1.
with net_rev as (
select st.store_name,  year(o.order_date)  as order_year
,count(o.order_id as order_count, ( oi.list_price * oi.quantity + (1-oi.discount))  as net_revenue 
from sales.order_items as oi

inner join sales.orders as o
on oi.store_id = o.store_id

inner join sales.stores as st
on o.order_id = oi.order_id

order by st.store_name
),

select * from net_rev

--2.
select count(oi.order_id) as order_items from sales.order_items as oi

--3.
select count(st.store_id) , count(years(o.order_date))
from sales.order_items as oi

inner join sales.orders as o
on oi.store_id = o.store_id

inner join sales.stores as st
on o.order_id = oi.order_id

where (select ( oi.list_price * oi.quantity + (1-oi.discount))  as net_revenue  
from sales.order_items as oi) > 200000
order by st.store_name


--4


--Q6. Subqueries (10 marks)

select p.product_name, c.category_name, oi.list_price 
from production.products as p
where (select avg(oi.list_price) from sales.order_items as oi 
inner join 

--Q7. Reusable view and CTE analysis (10 marks)
create view sales.vw_order_line_revenue

select order_id, order_date, order_status, store_id, staff_id, product_id, 
quantity, (list_price * quantity * (1-discount)) as line_revenue
from sales.orders as o
inner join sales.order_items as oi
on oi.order_id = o.order_id
inner join production.products as p
on p.product_id = oi.product_id
inner join sales.staff_id as st
on st.staff_id = o.staff_id
inner join sales.stores as s
on s.store_id = o.store_id