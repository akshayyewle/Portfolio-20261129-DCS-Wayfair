
-- Set Schema
SET search_path TO "dcs_wayfair";

CREATE TABLE IF NOT EXISTS "customers"
(
    "customer_id" SERIAL PRIMARY KEY
    , "signup_date" DATE
    , "state" VARCHAR(2)
    , "acquisition_channel" VARCHAR(50)
    , "ingested_at" TIMESTAMP
    , "uuid" UUID

);

CREATE TABLE IF NOT EXISTS "products"
(
    "product_id" SERIAL NOT NULL PRIMARY KEY
    , "product_name" VARCHAR(100) NOT NULL
    , "category" VARCHAR(50)
    , "list_price" NUMERIC NOT NULL
    , "unit_cost" NUMERIC NOT NULL
    , "ingested_at" TIMESTAMP
    , "uuid" UUID
);

CREATE TABLE IF NOT EXISTS "orders"
(
    "order_id" SERIAL NOT NULL PRIMARY KEY
    , "customer_id" INT NOT NULL
    , "order_date" DATE NOT NULL
    , "status" VARCHAR(20)
    , "payment_method" VARCHAR(20)
    , "discount_code" VARCHAR(20)
    , "shipping_fee" NUMERIC
    , "ingested_at" TIMESTAMP
    , "uuid" UUID
);

CREATE TABLE IF NOT EXISTS "order_items"
(
    -- "order_id" INT NOT NULL REFERENCES "orders"("order_id")
    -- , "product_id" INT NOT NULL REFERENCES "products"("product_id")
     "order_id" INT NOT NULL
    , "product_id" INT NOT NULL
    , "quantity" INT NOT NULL
    , "unit_price" NUMERIC
    , "discount_amount" NUMERIC
    , "ingested_at" TIMESTAMP
    , "uuid" UUID
);

CREATE TABLE IF NOT EXISTS "product_reviews"
(
    "review_id" SERIAL PRIMARY KEY
    -- , "product_id" INT REFERENCES "products"("product_id")
    , "product_id" INT
    , "product_category" VARCHAR(50)
    , "product_name" VARCHAR(100)
    , "rating" INT
    , "review_text" TEXT
    , "review_date" DATE
    , "issue_type" VARCHAR(50)
    , "would_recommend" VARCHAR(30)
    , "mentions_customer_service" BOOLEAN
    , "ingested_at" TIMESTAMP
    , "uuid" UUID
);

-- Alter Table 
-- ALTER TABLE "order_items" DROP CONSTRAINT "order_items_order_id_fkey";
-- ALTER TABLE "order_items" DROP CONSTRAINT "order_items_product_id_fkey";