CREATE OR REPLACE FUNCTION vervykishko_food.get_statistic()
RETURNS TABLE (
    restaurant_name varchar,
    best_product_name varchar,
    total_amount numeric,
    avg_amount numeric,
    best_user varchar
)
LANGUAGE plpgsql
STABLE
AS $$
BEGIN
    RETURN QUERY
    WITH delivered AS (
        SELECT o.order_id, o.restaurant_id, o.client_id, o.total_amount
        FROM vervykishko_food."order" o
        WHERE o.status = 'доставлен'
    ),
    restaurant_stats AS (
        SELECT d.restaurant_id,
               sum(d.total_amount) AS total_amount,
               avg(d.total_amount) AS avg_amount
        FROM delivered d
        GROUP BY d.restaurant_id
    ),
    product_sales AS (
        SELECT d.restaurant_id,
               p.product_id,
               p.product_name,
               sum(os.quantity) AS quantity
        FROM delivered d
        JOIN vervykishko_food.order_structure os ON os.order_id = d.order_id
        JOIN vervykishko_food.product p ON p.product_id = os.product_id
        GROUP BY d.restaurant_id, p.product_id, p.product_name
    ),
    best_product AS (
        SELECT ps.restaurant_id,
               (array_agg(ps.product_name ORDER BY ps.quantity DESC, ps.product_id))[1] AS product_name
        FROM product_sales ps
        GROUP BY ps.restaurant_id
    ),
    client_purchases AS (
        SELECT d.restaurant_id,
               c.client_id,
               c.login,
               count(*) AS orders_count
        FROM delivered d
        JOIN vervykishko_food.client c ON c.client_id = d.client_id
        GROUP BY d.restaurant_id, c.client_id, c.login
    ),
    best_client AS (
        SELECT cp.restaurant_id,
               (array_agg(cp.login ORDER BY cp.orders_count DESC, cp.client_id))[1] AS login
        FROM client_purchases cp
        GROUP BY cp.restaurant_id
    )
    SELECT r.restaurant_name,
           bp.product_name,
           rs.total_amount,
           rs.avg_amount,
           bc.login
    FROM vervykishko_food.restaurant r
    JOIN restaurant_stats rs ON rs.restaurant_id = r.restaurant_id
    LEFT JOIN best_product bp ON bp.restaurant_id = r.restaurant_id
    LEFT JOIN best_client bc ON bc.restaurant_id = r.restaurant_id;
END;
$$;
