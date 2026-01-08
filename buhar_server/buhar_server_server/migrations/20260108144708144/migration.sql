BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "profiles" (
    "id" bigserial PRIMARY KEY,
    "userInfoId" bigint NOT NULL,
    "firstName" text,
    "lastName" text,
    "phone" text,
    "address" text,
    "city" text,
    "postalCode" text,
    "country" text,
    "storeId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "userInfoId_unq_idx" ON "profiles" USING btree ("userInfoId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "stores" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "domain" text NOT NULL,
    "logoUrl" text,
    "themeConfig" text,
    "isActive" boolean NOT NULL DEFAULT true,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "domain_unq_idx" ON "stores" USING btree ("domain");


--
-- MIGRATION VERSION FOR buhar_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('buhar_server', '20260108144708144', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260108144708144', "timestamp" = now();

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
