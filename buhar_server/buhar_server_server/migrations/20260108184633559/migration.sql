BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "stores" ADD COLUMN "commissionRate" double precision NOT NULL DEFAULT 0;
ALTER TABLE "stores" ADD COLUMN "commissionType" text NOT NULL DEFAULT 'percentage'::text;
ALTER TABLE "stores" ADD COLUMN "minOrderAmount" double precision NOT NULL DEFAULT 0;
ALTER TABLE "stores" ADD COLUMN "maintenanceMode" boolean NOT NULL DEFAULT false;
ALTER TABLE "stores" ADD COLUMN "isSuspended" boolean NOT NULL DEFAULT false;

--
-- MIGRATION VERSION FOR buhar_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('buhar_server', '20260108184633559', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260108184633559', "timestamp" = now();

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
-- MIGRATION VERSION FOR serverpod_auth
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth', '20250825102351908-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20250825102351908-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20251208110412389-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110412389-v3-0-0', "timestamp" = now();


COMMIT;
