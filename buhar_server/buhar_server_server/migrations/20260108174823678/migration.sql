BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "brands" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "slug" text NOT NULL,
    "description" text,
    "logoUrl" text,
    "isActive" boolean NOT NULL DEFAULT true,
    "sortOrder" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "brand_slug_idx" ON "brands" USING btree ("slug");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "product_variants" ADD COLUMN "_productsVariantsProductsId" bigint;
--
-- ACTION DROP TABLE
--
DROP TABLE "products" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "products" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "slug" text NOT NULL,
    "sku" text NOT NULL,
    "description" text,
    "shortDescription" text,
    "price" double precision NOT NULL,
    "comparePrice" double precision,
    "costPrice" double precision,
    "stockQuantity" bigint NOT NULL DEFAULT 0,
    "stockStatus" text NOT NULL DEFAULT 'inStock'::text,
    "lowStockThreshold" bigint NOT NULL DEFAULT 5,
    "categoryId" bigint NOT NULL,
    "brandId" bigint NOT NULL,
    "imageUrl" text,
    "galleryUrls" json,
    "weight" double precision,
    "dimensions" text,
    "isActive" boolean NOT NULL DEFAULT true,
    "isFeatured" boolean NOT NULL DEFAULT false,
    "metaTitle" text,
    "metaDescription" text,
    "seoTitle" text,
    "seoDescription" text,
    "storeId" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deletedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "product_slug_idx" ON "products" USING btree ("slug");
CREATE UNIQUE INDEX "product_sku_idx" ON "products" USING btree ("sku");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "product_variants"
    ADD CONSTRAINT "product_variants_fk_1"
    FOREIGN KEY("_productsVariantsProductsId")
    REFERENCES "products"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "products"
    ADD CONSTRAINT "products_fk_0"
    FOREIGN KEY("categoryId")
    REFERENCES "categories"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "products"
    ADD CONSTRAINT "products_fk_1"
    FOREIGN KEY("brandId")
    REFERENCES "brands"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "products"
    ADD CONSTRAINT "products_fk_2"
    FOREIGN KEY("storeId")
    REFERENCES "stores"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR buhar_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('buhar_server', '20260108174823678', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260108174823678', "timestamp" = now();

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
