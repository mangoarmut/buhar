-- 00-initial-setup.sql

-- 1. Create Roles
CREATE ROLE anon NOLOGIN NOINHERIT;
CREATE ROLE authenticated NOLOGIN NOINHERIT;
CREATE ROLE service_role NOLOGIN NOINHERIT BYPASSRLS;

CREATE ROLE supabase_admin LOGIN PASSWORD 'internal_service_password_123' SUPERUSER CREATEDB CREATEROLE REPLICATION;
CREATE ROLE supabase_auth_admin LOGIN PASSWORD 'internal_service_password_123' NOINHERIT CREATEDB CREATEROLE REPLICATION;
CREATE ROLE supabase_storage_admin LOGIN PASSWORD 'internal_service_password_123' NOINHERIT CREATEDB CREATEROLE REPLICATION;
CREATE ROLE dashboard_user LOGIN PASSWORD 'internal_service_password_123' CREATEDB CREATEROLE REPLICATION;

CREATE ROLE authenticator NOINHERIT LOGIN PASSWORD 'internal_service_password_123';
GRANT anon TO authenticator;
GRANT authenticated TO authenticator;
GRANT service_role TO authenticator;
GRANT supabase_admin TO authenticator;

-- 2. Create Search Paths/Schemas
ALTER USER supabase_admin SET search_path TO public, auth, storage;
ALTER USER supabase_auth_admin SET search_path TO public, auth;
ALTER USER supabase_storage_admin SET search_path TO public, storage;

-- 3. Grants
GRANT USAGE ON SCHEMA public TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO postgres, anon, authenticated, service_role;

-- 4. Extensions (Commonly used by Supabase)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "pgjwt";

-- 5. Replication Slots (Optional but good for Realtime)
-- SELECT pg_create_logical_replication_slot('supabase_realtime_rls', 'pgoutput');
