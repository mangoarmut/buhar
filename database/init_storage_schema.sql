-- =========================================================================
-- INIT STORAGE SCHEMA
-- This script repairs a missing 'storage' schema on self-hosted Supabase.
-- Run this in the SQL Editor at https://api.buhar.co/project/default
-- =========================================================================

CREATE SCHEMA IF NOT EXISTS storage;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Create BUCKETS Table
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

-- 2. Create OBJECTS Table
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
    cardinality_id uuid DEFAULT uuid_generate_v4(),
    CONSTRAINT objects_bucketId_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id)
);

-- 3. Create Indexes
CREATE INDEX IF NOT EXISTS bname ON storage.buckets USING btree (name);
CREATE INDEX IF NOT EXISTS bucketid_objname ON storage.objects USING btree (bucket_id, name);
CREATE INDEX IF NOT EXISTS name_prefix_search ON storage.objects USING btree (name text_pattern_ops);

-- 4. Enable RLS
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;
ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

-- 5. Create Default Buckets (Branding & Products)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
    ('branding', 'branding', true, 5242880, ARRAY['image/png', 'image/jpeg', 'image/webp', 'image/svg+xml']),
    ('products', 'products', true, 10485760, ARRAY['image/png', 'image/jpeg', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET 
    public = EXCLUDED.public,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 6. Storage Policies (Public Read, Authenticated Upload)

-- Branding: Public Read
CREATE POLICY "Public Access Branding" ON storage.objects FOR SELECT
USING ( bucket_id = 'branding' );

-- Branding: Auth Upload
CREATE POLICY "Auth Upload Branding" ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'branding' AND auth.role() = 'authenticated' );

-- Branding: Auth Update/Delete
CREATE POLICY "Auth Update Branding" ON storage.objects FOR UPDATE
USING ( bucket_id = 'branding' AND auth.role() = 'authenticated' );

CREATE POLICY "Auth Delete Branding" ON storage.objects FOR DELETE
USING ( bucket_id = 'branding' AND auth.role() = 'authenticated' );


-- Products: Public Read
CREATE POLICY "Public Access Products" ON storage.objects FOR SELECT
USING ( bucket_id = 'products' );

-- Products: Auth Upload
CREATE POLICY "Auth Upload Products" ON storage.objects FOR INSERT
WITH CHECK ( bucket_id = 'products' AND auth.role() = 'authenticated' );

-- Products: Auth Update/Delete
CREATE POLICY "Auth Update Products" ON storage.objects FOR UPDATE
USING ( bucket_id = 'products' AND auth.role() = 'authenticated' );

CREATE POLICY "Auth Delete Products" ON storage.objects FOR DELETE
USING ( bucket_id = 'products' AND auth.role() = 'authenticated' );

-- Verify
SELECT * FROM storage.buckets;
