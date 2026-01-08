BEGIN;

--
-- ACTION DROP TABLE
--
DROP TABLE "orders" CASCADE;

--
-- ACTION DROP TABLE
--
DROP TABLE "order_items" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shop_order_items" (
    "id" bigserial PRIMARY KEY,
    "orderId" bigint NOT NULL,
    "productId" bigint NOT NULL,
    "productVariantId" bigint NOT NULL,
    "productName" text NOT NULL,
    "variantName" text,
    "quantity" bigint NOT NULL DEFAULT 1,
    "unitPrice" double precision NOT NULL,
    "totalPrice" double precision NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "_shopOrdersItemsShopOrdersId" bigint
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shop_orders" (
    "id" bigserial PRIMARY KEY,
    "orderNumber" text NOT NULL,
    "customerName" text NOT NULL,
    "customerEmail" text NOT NULL,
    "customerPhone" text NOT NULL,
    "shippingAddress" text NOT NULL,
    "paymentMethod" text NOT NULL DEFAULT 'transfer'::text,
    "subtotal" double precision NOT NULL,
    "shippingCost" double precision NOT NULL DEFAULT 0,
    "doorFee" double precision NOT NULL DEFAULT 0,
    "discountAmount" double precision NOT NULL DEFAULT 0,
    "couponCode" text,
    "total" double precision NOT NULL,
    "status" text NOT NULL DEFAULT 'pending'::text,
    "notes" text,
    "userId" bigint,
    "storeId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "order_number_idx" ON "shop_orders" USING btree ("orderNumber");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "shop_order_items"
    ADD CONSTRAINT "shop_order_items_fk_0"
    FOREIGN KEY("orderId")
    REFERENCES "shop_orders"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "shop_order_items"
    ADD CONSTRAINT "shop_order_items_fk_1"
    FOREIGN KEY("productId")
    REFERENCES "products"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "shop_order_items"
    ADD CONSTRAINT "shop_order_items_fk_2"
    FOREIGN KEY("productVariantId")
    REFERENCES "product_variants"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "shop_order_items"
    ADD CONSTRAINT "shop_order_items_fk_3"
    FOREIGN KEY("_shopOrdersItemsShopOrdersId")
    REFERENCES "shop_orders"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "shop_orders"
    ADD CONSTRAINT "shop_orders_fk_0"
    FOREIGN KEY("storeId")
    REFERENCES "stores"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR buhar_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('buhar_server', '20260108145712096', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260108145712096', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20251208110333922-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110333922-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20251208110420531-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110420531-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20251208110412389-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110412389-v3-0-0', "timestamp" = now();


COMMIT;
