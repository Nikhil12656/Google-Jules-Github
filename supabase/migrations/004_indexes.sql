-- supabase/migrations/004_indexes.sql

-- This script creates indexes on various columns to improve query performance.
-- Indexes are crucial for speeding up read operations on large datasets.

-- Indexes for 'devices' table
CREATE INDEX IF NOT EXISTS idx_devices_pairing_code ON public.devices(pairing_code);
CREATE INDEX IF NOT EXISTS idx_devices_uuid ON public.devices(uuid);
CREATE INDEX IF NOT EXISTS idx_devices_status ON public.devices(status);
CREATE INDEX IF NOT EXISTS idx_devices_owner ON public.devices(owner_id);

-- Indexes for 'assets' table
CREATE INDEX IF NOT EXISTS idx_assets_type ON public.assets(asset_type);
CREATE INDEX IF NOT EXISTS idx_assets_owner ON public.assets(owner_id);

-- Indexes for 'playlist_items' table
CREATE INDEX IF NOT EXISTS idx_playlist_items_playlist ON public.playlist_items(playlist_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_playlist_items_position ON public.playlist_items(playlist_id, position);
CREATE INDEX IF NOT EXISTS idx_playlist_items_asset ON public.playlist_items(asset_id);


-- Indexes for 'schedule_items' table
CREATE INDEX IF NOT EXISTS idx_schedule_items_schedule ON public.schedule_items(schedule_id);
CREATE INDEX IF NOT EXISTS idx_schedule_items_start_date ON public.schedule_items(start_date);
CREATE INDEX IF NOT EXISTS idx_schedule_items_end_date ON public.schedule_items(end_date);


-- Indexes for 'device_commands' table
CREATE INDEX IF NOT EXISTS idx_device_commands_device ON public.device_commands(device_id);
CREATE INDEX IF NOT EXISTS idx_device_commands_status ON public.device_commands(status);

-- Indexes for 'device_logs' table
CREATE INDEX IF NOT EXISTS idx_device_logs_device ON public.device_logs(device_id);
CREATE INDEX IF NOT EXISTS idx_device_logs_created ON public.device_logs(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_device_logs_level ON public.device_logs(log_level);
