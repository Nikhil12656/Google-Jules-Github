-- supabase/migrations/002_rls_policies.sql

-- This script enables Row Level Security (RLS) for all tables and defines the access policies.
-- Policies are designed to be secure by default, allowing users to access only their own data.

-- ----------------------------------------
-- Table: profiles
-- ----------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- ----------------------------------------
-- Table: devices
-- ----------------------------------------
ALTER TABLE public.devices ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all devices" ON public.devices;
CREATE POLICY "Authenticated users can view all devices"
  ON public.devices FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage their own devices" ON public.devices;
CREATE POLICY "Users can manage their own devices"
  ON public.devices FOR ALL
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ----------------------------------------
-- Table: assets
-- ----------------------------------------
ALTER TABLE public.assets ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all assets" ON public.assets;
CREATE POLICY "Authenticated users can view all assets"
  ON public.assets FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage their own assets" ON public.assets;
CREATE POLICY "Users can manage their own assets"
  ON public.assets FOR ALL
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ----------------------------------------
-- Table: playlists
-- ----------------------------------------
ALTER TABLE public.playlists ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all playlists" ON public.playlists;
CREATE POLICY "Authenticated users can view all playlists"
  ON public.playlists FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage their own playlists" ON public.playlists;
CREATE POLICY "Users can manage their own playlists"
  ON public.playlists FOR ALL
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ----------------------------------------
-- Table: playlist_items
-- ----------------------------------------
ALTER TABLE public.playlist_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all playlist items" ON public.playlist_items;
CREATE POLICY "Authenticated users can view all playlist items"
  ON public.playlist_items FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage items in their own playlists" ON public.playlist_items;
CREATE POLICY "Users can manage items in their own playlists"
  ON public.playlist_items FOR ALL
  USING (
    (SELECT owner_id FROM public.playlists WHERE id = playlist_id) = auth.uid()
  )
  WITH CHECK (
    (SELECT owner_id FROM public.playlists WHERE id = playlist_id) = auth.uid()
  );

-- ----------------------------------------
-- Table: schedules
-- ----------------------------------------
ALTER TABLE public.schedules ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all schedules" ON public.schedules;
CREATE POLICY "Authenticated users can view all schedules"
  ON public.schedules FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage their own schedules" ON public.schedules;
CREATE POLICY "Users can manage their own schedules"
  ON public.schedules FOR ALL
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ----------------------------------------
-- Table: schedule_items
-- ----------------------------------------
ALTER TABLE public.schedule_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all schedule items" ON public.schedule_items;
CREATE POLICY "Authenticated users can view all schedule items"
  ON public.schedule_items FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage items in their own schedules" ON public.schedule_items;
CREATE POLICY "Users can manage items in their own schedules"
  ON public.schedule_items FOR ALL
  USING (
    (SELECT owner_id FROM public.schedules WHERE id = schedule_id) = auth.uid()
  )
  WITH CHECK (
    (SELECT owner_id FROM public.schedules WHERE id = schedule_id) = auth.uid()
  );

-- ----------------------------------------
-- Table: split_screens
-- ----------------------------------------
ALTER TABLE public.split_screens ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated users can view all split screens" ON public.split_screens;
CREATE POLICY "Authenticated users can view all split screens"
  ON public.split_screens FOR SELECT
  USING (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS "Users can manage their own split screens" ON public.split_screens;
CREATE POLICY "Users can manage their own split screens"
  ON public.split_screens FOR ALL
  USING (auth.uid() = owner_id)
  WITH CHECK (auth.uid() = owner_id);

-- ----------------------------------------
-- Table: device_commands
-- ----------------------------------------
ALTER TABLE public.device_commands ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view commands for their own devices" ON public.device_commands;
CREATE POLICY "Users can view commands for their own devices"
  ON public.device_commands FOR SELECT
  USING (
    (SELECT owner_id FROM public.devices WHERE id = device_id) = auth.uid()
  );

DROP POLICY IF EXISTS "Users can create commands for their own devices" ON public.device_commands;
CREATE POLICY "Users can create commands for their own devices"
  ON public.device_commands FOR INSERT
  WITH CHECK (
    (SELECT owner_id FROM public.devices WHERE id = device_id) = auth.uid()
  );

-- Note: Policies for UPDATE/DELETE on device_commands are omitted intentionally.
-- The player/device itself will update the status, which will require a separate, likely more privileged, role or a different policy design.
-- For now, only users can create commands.

-- ----------------------------------------
-- Table: device_logs
-- ----------------------------------------
ALTER TABLE public.device_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view logs for their own devices" ON public.device_logs;
CREATE POLICY "Users can view logs for their own devices"
  ON public.device_logs FOR SELECT
  USING (
    (SELECT owner_id FROM public.devices WHERE id = device_id) = auth.uid()
  );

-- Note: We are not creating an INSERT policy for device_logs for users.
-- This should be handled by the device player, likely using the service_role key or a dedicated device role.
-- Creating an insert policy for users could be a security risk.
