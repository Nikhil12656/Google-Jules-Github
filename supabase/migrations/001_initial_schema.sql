-- supabase/migrations/001_initial_schema.sql

-- Enable the pgcrypto extension to generate UUIDs
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Table: profiles
-- Stores user profile information, extending the auth.users table.
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  role TEXT DEFAULT 'admin' CHECK (role IN ('admin', 'editor', 'viewer')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.profiles IS 'User profile information supplementing Supabase auth.';

-- Table: assets
-- Stores all media content like images, videos, documents, and web apps.
CREATE TABLE IF NOT EXISTS public.assets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_name TEXT NOT NULL,
  asset_type TEXT NOT NULL CHECK (asset_type IN ('image', 'video', 'document', 'website', 'app')),

  -- File info (for uploaded files)
  file_url TEXT, -- Supabase Storage URL
  file_type TEXT, -- mime type
  file_size BIGINT,
  original_filename TEXT,

  -- App/Website info
  app_type TEXT, -- weather, clock, social, etc.
  web_url TEXT,
  app_config JSONB, -- Configuration for apps

  -- Playback settings
  duration INTEGER DEFAULT 10, -- seconds

  -- Metadata
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.assets IS 'Stores all media content for the digital signage system.';

-- Table: playlists
-- Defines playlists, which are ordered collections of assets.
CREATE TABLE IF NOT EXISTS public.playlists (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  playlist_name TEXT NOT NULL,
  description TEXT,

  -- Settings
  orientation TEXT DEFAULT 'LANDSCAPE' CHECK (orientation IN ('LANDSCAPE', 'PORTRAIT')),
  resume_on_next_play BOOLEAN DEFAULT FALSE,

  -- Metadata
  tags TEXT[],
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.playlists IS 'Defines playlists, which are ordered collections of assets.';

-- Table: playlist_items
-- Junction table to link assets to playlists and define their order and duration.
CREATE TABLE IF NOT EXISTS public.playlist_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  playlist_id UUID REFERENCES public.playlists(id) ON DELETE CASCADE,
  asset_id UUID REFERENCES public.assets(id) ON DELETE CASCADE,

  position INTEGER NOT NULL, -- Order in playlist
  duration INTEGER, -- Override asset duration

  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.playlist_items IS 'Links assets to playlists, defining their order and duration.';

-- Table: schedules
-- Defines schedules for time-based content playback.
CREATE TABLE IF NOT EXISTS public.schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  schedule_name TEXT NOT NULL,
  description TEXT,

  -- Default content when nothing scheduled
  default_content_type TEXT CHECK (default_content_type IN ('asset', 'playlist', 'none')),
  default_asset_id UUID REFERENCES public.assets(id) ON DELETE SET NULL,
  default_playlist_id UUID REFERENCES public.playlists(id) ON DELETE SET NULL,

  -- Metadata
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.schedules IS 'Defines schedules for time-based content playback.';

-- Table: schedule_items
-- Defines specific events within a schedule.
CREATE TABLE IF NOT EXISTS public.schedule_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  schedule_id UUID REFERENCES public.schedules(id) ON DELETE CASCADE,

  -- Content to play
  content_type TEXT NOT NULL CHECK (content_type IN ('asset', 'playlist')),
  asset_id UUID REFERENCES public.assets(id) ON DELETE CASCADE,
  playlist_id UUID REFERENCES public.playlists(id) ON DELETE CASCADE,

  -- Time settings
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,

  -- Recurrence
  recurrence_type TEXT DEFAULT 'once' CHECK (recurrence_type IN ('once', 'daily', 'weekly', 'monthly', 'custom')),
  recurrence_days INTEGER[], -- Days of week (0=Sunday, 6=Saturday)
  start_date DATE,
  end_date DATE,

  -- Event metadata
  event_name TEXT,
  event_color TEXT, -- Hex color for calendar display

  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.schedule_items IS 'Defines specific time-based events within a schedule.';

-- Table: split_screens
-- Defines multi-zone screen layouts.
CREATE TABLE IF NOT EXISTS public.split_screens (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  split_screen_name TEXT NOT NULL,
  orientation TEXT DEFAULT 'LANDSCAPE' CHECK (orientation IN ('LANDSCAPE', 'PORTRAIT')),

  -- Layout configuration
  zones JSONB NOT NULL, -- Array of zone definitions

  -- Metadata
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.split_screens IS 'Defines multi-zone screen layouts and their content.';

-- Table: devices
-- Manages all paired digital signage player devices.
CREATE TABLE IF NOT EXISTS public.devices (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  device_name TEXT NOT NULL,
  pairing_code TEXT UNIQUE NOT NULL, -- 6-digit alphanumeric
  uuid TEXT UNIQUE NOT NULL, -- Hardware UUID
  status TEXT DEFAULT 'offline' CHECK (status IN ('online', 'offline', 'pairing')),
  orientation TEXT DEFAULT 'LANDSCAPE' CHECK (orientation IN ('LANDSCAPE', 'PORTRAIT')),

  -- Currently playing content
  current_content_type TEXT CHECK (current_content_type IN ('asset', 'playlist', 'schedule', 'split_screen')),
  current_asset_id UUID REFERENCES public.assets(id) ON DELETE SET NULL,
  current_playlist_id UUID REFERENCES public.playlists(id) ON DELETE SET NULL,
  current_schedule_id UUID REFERENCES public.schedules(id) ON DELETE SET NULL,

  -- Device info
  player_version TEXT,
  platform TEXT, -- windows, macos, linux
  last_seen_at TIMESTAMPTZ,
  ip_address TEXT,

  -- Settings
  tags TEXT[],
  location TEXT,
  timezone TEXT DEFAULT 'UTC',

  -- Metadata
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.devices IS 'Manages all paired digital signage player devices.';

-- Table: device_commands
-- Queue for sending commands from the web portal to devices.
CREATE TABLE IF NOT EXISTS public.device_commands (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  device_id UUID REFERENCES public.devices(id) ON DELETE CASCADE,

  command_type TEXT NOT NULL CHECK (command_type IN ('push_content', 'reboot', 'update', 'sync', 'unpair')),
  command_payload JSONB,

  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'executed', 'failed')),
  executed_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.device_commands IS 'Queue for sending commands to devices.';

-- Table: device_logs
-- Stores logs from player devices for debugging and monitoring.
CREATE TABLE IF NOT EXISTS public.device_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  device_id UUID REFERENCES public.devices(id) ON DELETE CASCADE,

  log_level TEXT CHECK (log_level IN ('info', 'warning', 'error')),
  message TEXT NOT NULL,
  metadata JSONB,

  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.device_logs IS 'Stores logs from player devices for monitoring.';
