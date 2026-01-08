-- =========================================================================
-- FULL STORAGE SCHEMA INIT (FIX FOR 500 ERROR)
-- Run this in Supabase Studio SQL Editor
-- =========================================================================

-- 1. Ensure extensions exist
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE SCHEMA IF NOT EXISTS storage;

-- 2. Create Helper Functions (CRITICAL for Storage API)
CREATE OR REPLACE FUNCTION storage.foldername(name text)
 RETURNS text[]
 LANGUAGE plpgsql
AS $function$
DECLARE
  _parts text[];
BEGIN
  select string_to_array(name, '/') into _parts;
  return _parts[1:array_length(_parts,1)-1];
END
$function$;

CREATE OR REPLACE FUNCTION storage.filename(name text)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
  _parts text[];
BEGIN
  select string_to_array(name, '/') into _parts;
  return _parts[array_length(_parts,1)];
END
$function$;

CREATE OR REPLACE FUNCTION storage.extension(name text)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
DECLARE
  _parts text[];
BEGIN
  select string_to_array(name, '.') into _parts;
  return _parts[array_length(_parts,1)];
END
$function$;

CREATE OR REPLACE FUNCTION storage.search(
    prefix text,
    bucketname text,
    limits int DEFAULT 100,
    levels int DEFAULT 1,
    offsets int DEFAULT 0,
    search text DEFAULT '',
    sortcolumn text DEFAULT 'name',
    sortorder text DEFAULT 'asc'
)
 RETURNS TABLE (
    name text,
    id uuid,
    updated_at timestamptz,
    created_at timestamptz,
    last_accessed_at timestamptz,
    metadata jsonb
 )
 LANGUAGE plpgsql
AS $function$
DECLARE
  _bucket_id text;
BEGIN
  -- Get the bucket_id
  select id into _bucket_id from storage.buckets where name = bucketname;
  
  -- Use dynamic SQL to query objects
  -- (Simplified for repair purposes)
  RETURN QUERY
  SELECT 
    obj.name, 
    obj.id, 
    obj.updated_at, 
    obj.created_at, 
    obj.last_accessed_at, 
    obj.metadata
  FROM storage.objects obj
  WHERE obj.bucket_id = _bucket_id
  AND obj.name ILIKE prefix || '%'
  LIMIT limits OFFSET offsets;
END
$function$;


-- 3. Ensure Tables Exist (Idempotent)
CREATE TABLE IF NOT EXISTS storage.buckets (
    id text NOT NULL PRIMARY KEY,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text
);

CREATE TABLE IF NOT EXISTS storage.objects (
    id uuid NOT NULL DEFAULT uuid_generate_v4() PRIMARY KEY,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/')) STORED,
    version text,
    owner_id text,
    CONSTRAINT objects_bucketId_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id)
);

-- 4. Create Indexes
CREATE INDEX IF NOT EXISTS bname ON storage.buckets USING btree (name);
CREATE INDEX IF NOT EXISTS bucketid_objname ON storage.objects USING btree (bucket_id, name);
CREATE INDEX IF NOT EXISTS name_prefix_search ON storage.objects USING btree (name text_pattern_ops);

-- 5. Enable RLS
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;
ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

-- 6. Insert Default Buckets (Upsert)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
    ('branding', 'branding', true, 5242880, ARRAY['image/png', 'image/jpeg', 'image/webp', 'image/svg+xml']),
    ('products', 'products', true, 10485760, ARRAY['image/png', 'image/jpeg', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET 
    public = EXCLUDED.public,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 7. Grant Permissions to authenticated/service_role
GRANT USAGE ON SCHEMA storage TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA storage TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA storage TO postgres, anon, authenticated, service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA storage TO postgres, anon, authenticated, service_role;

-- 8. Policies (Re-apply safely)
DO $$
BEGIN
    DROP POLICY IF EXISTS "Public Access Branding" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Upload Branding" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Update Branding" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Delete Branding" ON storage.objects;
    
    DROP POLICY IF EXISTS "Public Access Products" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Upload Products" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Update Products" ON storage.objects;
    DROP POLICY IF EXISTS "Auth Delete Products" ON storage.objects;
END
$$;

-- Branding Policies
CREATE POLICY "Public Access Branding" ON storage.objects FOR SELECT USING ( bucket_id = 'branding' );
CREATE POLICY "Auth Upload Branding" ON storage.objects FOR INSERT WITH CHECK ( bucket_id = 'branding' AND auth.role() = 'authenticated' );
CREATE POLICY "Auth Update Branding" ON storage.objects FOR UPDATE USING ( bucket_id = 'branding' AND auth.role() = 'authenticated' );
CREATE POLICY "Auth Delete Branding" ON storage.objects FOR DELETE USING ( bucket_id = 'branding' AND auth.role() = 'authenticated' );

-- Products Policies
CREATE POLICY "Public Access Products" ON storage.objects FOR SELECT USING ( bucket_id = 'products' );
CREATE POLICY "Auth Upload Products" ON storage.objects FOR INSERT WITH CHECK ( bucket_id = 'products' AND auth.role() = 'authenticated' );
CREATE POLICY "Auth Update Products" ON storage.objects FOR UPDATE USING ( bucket_id = 'products' AND auth.role() = 'authenticated' );
CREATE POLICY "Auth Delete Products" ON storage.objects FOR DELETE USING ( bucket_id = 'products' AND auth.role() = 'authenticated' );
