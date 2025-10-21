# Supabase Database Migrations

This folder contains the SQL migration files required to set up the database schema for the OptiSigns-inspired Digital Signage System.

## ⚠️ Important

- **Execute these files in sequential order.** The filenames are numbered to indicate the correct execution sequence.
- **You must have a Supabase project already created.** These scripts are designed to be run within the Supabase SQL Editor.
- **These scripts are idempotent.** They are safe to run multiple times, as they use `IF NOT EXISTS` and similar checks to avoid errors on subsequent runs.

---

## How to Run the Migrations

Follow these steps to set up your Supabase database schema:

1. **Navigate to the Supabase SQL Editor:**
   - Open your Supabase project dashboard.
   - In the left sidebar, click on the **SQL Editor** icon.
   - Click on **+ New query**.

2. **Execute the Migration Files:**
   - For each file in this directory, copy its entire content and paste it into the Supabase SQL Editor.
   - Run the files in the following order:

     1. `001_initial_schema.sql`
     2. `002_rls_policies.sql`
     3. `003_storage_setup.sql`
     4. `004_indexes.sql`

   - After pasting the content of a file, click the **RUN** button (or use the `Cmd+Enter` / `Ctrl+Enter` shortcut).

3. **Verify the Setup:**
   - After running all the migration files, you can verify that the setup was successful.

---

## Verification Checklist

Here is a checklist you can use to confirm that the database is set up correctly.

### ✅ 1. Schema Verification
- Navigate to the **Table Editor** in the Supabase dashboard.
- **Confirm that the following tables exist** in the `public` schema:
  - `profiles`
  - `devices`
  - `assets`
  - `playlists`
  - `playlist_items`
  - `schedules`
  - `schedule_items`
  - `split_screens`
  - `device_commands`
  - `device_logs`
- Click on each table and verify that the columns and their data types match the specifications in `001_initial_schema.sql`.

### ✅ 2. RLS Policy Verification
- Navigate to **Authentication** > **Policies** in the Supabase dashboard.
- For each table, verify that Row Level Security (RLS) is **enabled**.
- Check that the policies defined in `002_rls_policies.sql` are present for each table.

### ✅ 3. Storage Verification
- Navigate to the **Storage** section in the Supabase dashboard.
- Confirm that a bucket named **`assets`** exists.
- Click on the `assets` bucket and go to **Policies**.
- Verify that the four policies from `003_storage_setup.sql` (`Public read access...`, `Users can upload...`, `Users can update...`, `Users can delete...`) are listed.

### ✅ 4. Index Verification
- You can manually check for indexes by running the following SQL query in the SQL Editor for a specific table (e.g., `devices`):
  ```sql
  SELECT
      tablename,
      indexname,
      indexdef
  FROM
      pg_indexes
  WHERE
      schemaname = 'public' AND
      tablename = 'devices';
  ```
- Replace `'devices'` with other table names to check their indexes. Confirm that the indexes from `004_indexes.sql` are present.
