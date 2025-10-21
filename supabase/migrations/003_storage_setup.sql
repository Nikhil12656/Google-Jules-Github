-- supabase/migrations/003_storage_setup.sql

-- This script sets up the Supabase Storage bucket for media assets.
-- It creates the 'assets' bucket and defines Row Level Security policies
-- to control file access, ensuring users can only manage their own files.

-- 1. Create the 'assets' bucket
-- This bucket will store all user-uploaded media like images and videos.
-- We are making the bucket public to allow players to easily access content URLs.
-- RLS policies will still protect unauthorized uploads and modifications.
INSERT INTO storage.buckets (id, name, public)
VALUES ('assets', 'assets', true)
ON CONFLICT (id) DO UPDATE SET public = true; -- Make idempotent by updating if it exists

-- 2. Define Storage Policies
-- These policies control who can do what within the 'assets' bucket.
-- The policies are based on the user's UID and the file path.
-- The expected file path structure is: {user_id}/{file_name}.

-- Policy: Allow public read access to all files in the 'assets' bucket.
DROP POLICY IF EXISTS "Public read access for assets" ON storage.objects;
CREATE POLICY "Public read access for assets"
  ON storage.objects FOR SELECT
  USING ( bucket_id = 'assets' );

-- Policy: Allow authenticated users to upload files into their own folder.
-- The folder name must match their user ID (UID).
DROP POLICY IF EXISTS "Users can upload to their own folder" ON storage.objects;
CREATE POLICY "Users can upload to their own folder"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- Policy: Allow users to update files within their own folder.
DROP POLICY IF EXISTS "Users can update their own assets" ON storage.objects;
CREATE POLICY "Users can update their own assets"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- Policy: Allow users to delete files from their own folder.
DROP POLICY IF EXISTS "Users can delete their own assets" ON storage.objects;
CREATE POLICY "Users can delete their own assets"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

COMMENT ON POLICY "Public read access for assets" ON storage.objects IS 'Allows public, unauthenticated read access to all media files.';
COMMENT ON POLICY "Users can upload to their own folder" ON storage.objects IS 'Ensures users can only upload files into a folder named with their own UID.';
COMMENT ON POLICY "Users can update their own assets" ON storage.objects IS 'Ensures users can only update files within their own UID-named folder.';
COMMENT ON POLICY "Users can delete their own assets" ON storage.objects IS 'Ensures users can only delete files from their own UID-named folder.';
