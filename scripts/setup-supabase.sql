-- ============================================================
-- Sabarimala Slot Alert — Supabase Database Setup
-- Run this once in: Supabase Dashboard → SQL Editor → Run
-- ============================================================

-- 1. Monitored Dates
CREATE TABLE IF NOT EXISTS monitored_dates (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  darshan_date TEXT NOT NULL UNIQUE,
  monitoring_enabled BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Availability Snapshots (stores each API poll result)
CREATE TABLE IF NOT EXISTS availability_snapshots (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  available_dates TEXT[] DEFAULT '{}',
  booked_dates TEXT[] DEFAULT '{}',
  blocked_dates TEXT[] DEFAULT '{}',
  start_date TEXT,
  end_date TEXT,
  checked_at TIMESTAMPTZ DEFAULT NOW(),
  request_status TEXT DEFAULT 'CONNECTED'
);

-- 3. Availability History (slot status change log)
CREATE TABLE IF NOT EXISTS availability_history (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  darshan_date TEXT NOT NULL,
  previous_status TEXT,
  current_status TEXT,
  detected_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Notification Logs (email/telegram sent log)
CREATE TABLE IF NOT EXISTS notification_logs (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  darshan_date TEXT NOT NULL,
  notification_type TEXT DEFAULT 'EMAIL',
  delivery_status TEXT DEFAULT 'SENT',
  sent_at TIMESTAMPTZ DEFAULT NOW(),
  error_message TEXT
);

-- 5. Monitoring Settings (single row config)
CREATE TABLE IF NOT EXISTS monitoring_settings (
  id TEXT PRIMARY KEY DEFAULT 'default',
  monitoring_enabled BOOLEAN DEFAULT true,
  monitoring_interval INTEGER DEFAULT 300,
  notification_enabled BOOLEAN DEFAULT true,
  monitoring_mode TEXT DEFAULT 'ALL',
  data_mode TEXT DEFAULT 'LIVE',
  alert_recipient_email TEXT,
  recipient_name TEXT,
  email_notification_enabled BOOLEAN DEFAULT true,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Insert default settings row
INSERT INTO monitoring_settings (
  id, monitoring_enabled, monitoring_interval, notification_enabled,
  monitoring_mode, data_mode, alert_recipient_email, recipient_name, email_notification_enabled
) VALUES (
  'default', true, 300, true,
  'ALL', 'LIVE', 'nikhilbchandran@gmail.com, nithin@godlandinfotech.com', 'Devotee', true
)
ON CONFLICT (id) DO UPDATE SET
  monitoring_enabled = true,
  monitoring_mode = 'ALL',
  email_notification_enabled = true,
  alert_recipient_email = 'nikhilbchandran@gmail.com, nithin@godlandinfotech.com',
  recipient_name = 'Devotee',
  updated_at = NOW();

-- Disable RLS (service role key bypasses it, but disabling avoids permission issues)
ALTER TABLE monitored_dates DISABLE ROW LEVEL SECURITY;
ALTER TABLE availability_snapshots DISABLE ROW LEVEL SECURITY;
ALTER TABLE availability_history DISABLE ROW LEVEL SECURITY;
ALTER TABLE notification_logs DISABLE ROW LEVEL SECURITY;
ALTER TABLE monitoring_settings DISABLE ROW LEVEL SECURITY;

-- Done!
SELECT 'Sabarimala Slot Alert database setup complete ✅' AS status;
