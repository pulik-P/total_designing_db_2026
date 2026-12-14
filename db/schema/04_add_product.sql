CREATE OR REPLACE PROCEDURE vervykishko_food.add_product(
    p_restaurant_id uuid,
    p_product_category_id uuid,
    p_name varchar,
    p_price numeric,
    p_rating numeric,
    p_status vervykishko_food.product_status,
    p_description text,
    p_photo_url text DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_constraint text;
BEGIN
    INSERT INTO vervykishko_food.product (
        product_name, product_category_id, price, restaurant_id,
        photo_url, rating, status, description
    )
    VALUES (
        p_name, p_product_category_id, p_price, p_restaurant_id,
        p_photo_url, p_rating, p_status, p_description
    );
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE EXCEPTION 'Блюдо не добавлено: ресторан или категория не найдены'
            USING ERRCODE = '23503',
                  HINT = 'Выберите существующие ресторан и категорию из справочников.';
    WHEN check_violation THEN
        GET STACKED DIAGNOSTICS v_constraint = CONSTRAINT_NAME;
        IF v_constraint = 'product_price_range' THEN
            RAISE EXCEPTION 'Блюдо не добавлено: цена должна быть от 0 до 100000'
                USING ERRCODE = '23514';
        ELSIF v_constraint = 'product_name_not_empty' THEN
            RAISE EXCEPTION 'Блюдо не добавлено: название не может быть пустым'
                USING ERRCODE = '23514';
        ELSIF v_constraint = 'product_description_not_empty' THEN
            RAISE EXCEPTION 'Блюдо не добавлено: описание не может быть пустым'
                USING ERRCODE = '23514';
        ELSE
            RAISE EXCEPTION 'Блюдо не добавлено: нарушены ограничения данных'
                USING ERRCODE = '23514';
        END IF;
    WHEN not_null_violation THEN
        RAISE EXCEPTION 'Блюдо не добавлено: не заполнены обязательные поля'
            USING ERRCODE = '23502';
END;
$$;
