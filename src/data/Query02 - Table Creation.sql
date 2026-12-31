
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
    "review_id" TEXT PRIMARY KEY
    -- , "product_id" INT REFERENCES "products"("product_id")
    , "product_id" INT
    , "product_category" VARCHAR(50)
    , "product_name" VARCHAR(100)
    , "rating" INT
    , "review_text" TEXT
    , "review_date" DATE
    , "is_labelled" BOOLEAN
    , "labelled_by" VARCHAR(50)
    , "issue_type_manual" VARCHAR(50)
    , "would_recommend_manual" VARCHAR(30)
    , "mentions_customer_service_manual" VARCHAR(10)
    , "issue_type" VARCHAR(50)
    , "would_recommend" VARCHAR(30)
    , "mentions_customer_service" VARCHAR(10)
    , "ingested_at" TIMESTAMP
    , "uuid" UUID
);

CREATE TABLE IF NOT EXISTS llm_runs (
    run_id            TEXT PRIMARY KEY,   -- e.g. 'few_shot_v2_2026-12-30'
    model_id          TEXT NOT NULL,      -- llm_model_id, exact version
    prompt_version    TEXT NOT NULL,      -- e.g. 'few_shot_v2'
    prompt_hash       TEXT NOT NULL,      -- SHA-256 of the prompt template
    temperature       NUMERIC,
    max_tokens        INT,
    git_commit        TEXT,
    input_usd_per_m   NUMERIC,            -- price at the time of the run
    output_usd_per_m  NUMERIC,
    started_at        TIMESTAMPTZ DEFAULT now(),
    finished_at       TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS llm_calls (
    run_id         TEXT REFERENCES llm_runs,
    review_id      TEXT REFERENCES product_reviews,
    attempt        INT,                   -- 1, then 2+ for retries or repairs
    called_at      TIMESTAMPTZ DEFAULT now(),  -- llm_extraction_date
    status         TEXT CHECK (status IN ('ok','invalid_json','invalid_value','api_error')),
    raw_response   TEXT,
    error_message  TEXT,
    input_tokens   INT,
    output_tokens  INT,
    latency_ms     INT,
    PRIMARY KEY (run_id, review_id, attempt)
);

-- Alter Table 
-- ALTER TABLE "order_items" DROP CONSTRAINT "order_items_order_id_fkey";
-- ALTER TABLE "order_items" DROP CONSTRAINT "order_items_product_id_fkey";
-- ALTER TABLE dcs_wayfair.product_reviews RENAME COLUMN is_assessed TO is_labelled;
-- ALTER TABLE dcs_wayfair.product_reviews RENAME COLUMN assessed_by TO labelled_by;
-- ALTER TABLE dcs_wayfair.product_reviews ADD COLUMN issue_type_manual VARCHAR(50);
-- ALTER TABLE dcs_wayfair.product_reviews ADD COLUMN would_recommend_manual VARCHAR(30);
-- ALTER TABLE dcs_wayfair.product_reviews ADD COLUMN mentions_customer_service_manual BOOLEAN;
-- ALTER TABLE dcs_wayfair.product_reviews ALTER COLUMN mentions_customer_service_manual TYPE VARCHAR(10);
-- ALTER TABLE dcs_wayfair.product_reviews ALTER COLUMN mentions_customer_service TYPE VARCHAR(10);

-- Drop Table
-- DROP TABLE IF EXISTS dcs_wayfair.product_reviews;